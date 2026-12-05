"""Minimalist 3-tier Cloud Shop Flask application."""

import logging
import os
import socket
import threading
from typing import Any

from flask import Flask, jsonify, redirect, render_template, request, url_for

from aws_clients import publish_order_event, resolve_image_url, upload_product_image
from db import check_db_health, create_order, create_product, get_product, init_db, list_products, list_recent_orders

logging.basicConfig(
    level=os.environ.get("LOG_LEVEL", "INFO"),
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)
logger = logging.getLogger(__name__)

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 5 * 1024 * 1024  # 5 MB upload cap

_db_init_lock = threading.Lock()
_db_initialized = False


def ensure_db_initialized() -> None:
    """Lazily initialize database schema once per worker process."""
    global _db_initialized
    if _db_initialized:
        return
    with _db_init_lock:
        if not _db_initialized:
            init_db()
            _db_initialized = True


def _wants_json() -> bool:
    if request.is_json:
        return True
    best = request.accept_mimetypes.best_match(["application/json", "text/html"])
    return best == "application/json" and request.accept_mimetypes[best] > request.accept_mimetypes["text/html"]


def _format_product(product: dict[str, Any]) -> dict[str, Any]:
    formatted = dict(product)
    formatted["image_url"] = resolve_image_url(product["image_url"])
    return formatted


@app.route("/", methods=["GET"])
def index():
    """Render the storefront UI with products, checkout form, and recent orders."""
    ensure_db_initialized()
    products = [_format_product(p) for p in list_products()]
    orders = list_recent_orders()
    return render_template(
        "index.html",
        products=products,
        orders=orders,
        hostname=socket.gethostname(),
        s3_configured=bool(os.environ.get("S3_BUCKET_NAME", "").strip()),
        sqs_configured=bool(os.environ.get("SQS_QUEUE_URL", "").strip()),
        notice=request.args.get("notice"),
        error=request.args.get("error"),
    )


@app.route("/products", methods=["GET"])
def get_products():
    """Return all catalog products as JSON."""
    ensure_db_initialized()
    products = [_format_product(p) for p in list_products()]
    return jsonify({"products": products}), 200


@app.route("/orders", methods=["GET"])
def get_orders():
    """Return the most recent orders as JSON for live status polling."""
    ensure_db_initialized()
    return jsonify({"orders": list_recent_orders()}), 200


@app.route("/products", methods=["POST"])
def add_product():
    """Create a product and optionally upload its image to Amazon S3."""
    ensure_db_initialized()
    data = request.get_json(silent=True) if request.is_json else request.form

    name = (data.get("name") or "").strip()
    description = (data.get("description") or "").strip()
    raw_price = data.get("price")

    if not name or not description or raw_price is None:
        msg = "Product name, description, and price are required."
        return (jsonify({"error": msg}), 400) if _wants_json() else redirect(url_for("index", error=msg))

    try:
        price = round(float(raw_price), 2)
        if price <= 0:
            raise ValueError("Price must be positive.")
    except (TypeError, ValueError):
        msg = "Price must be a valid positive number."
        return (jsonify({"error": msg}), 400) if _wants_json() else redirect(url_for("index", error=msg))

    try:
        image_file = request.files.get("image")
        image_ref = upload_product_image(image_file, name)
        product = create_product(name=name, description=description, price=price, image_url=image_ref)
    except ValueError as exc:
        return (jsonify({"error": str(exc)}), 400) if _wants_json() else redirect(url_for("index", error=str(exc)))
    except Exception as exc:
        logger.exception("Failed to create product")
        msg = f"Failed to add product: {exc}"
        return (jsonify({"error": msg}), 500) if _wants_json() else redirect(url_for("index", error=msg))

    formatted = _format_product(product)
    if _wants_json():
        return jsonify({"product": formatted}), 201
    return redirect(url_for("index", notice=f"Product '{name}' added successfully."))


@app.route("/orders/checkout", methods=["POST"])
def checkout():
    """Record a PENDING order in PostgreSQL and publish an async event to SQS."""
    ensure_db_initialized()
    data = request.get_json(silent=True) if request.is_json else request.form

    raw_product_id = data.get("product_id")
    customer_name = (data.get("customer_name") or "").strip()
    customer_email = (data.get("customer_email") or "").strip()

    if not raw_product_id or not customer_name or not customer_email or "@" not in customer_email:
        msg = "Valid product, customer name, and email address are required."
        return (jsonify({"error": msg}), 400) if _wants_json() else redirect(url_for("index", error=msg))

    try:
        product_id = int(raw_product_id)
    except (TypeError, ValueError):
        msg = "Invalid product ID."
        return (jsonify({"error": msg}), 400) if _wants_json() else redirect(url_for("index", error=msg))

    product = get_product(product_id)
    if not product:
        msg = "Selected product was not found."
        return (jsonify({"error": msg}), 404) if _wants_json() else redirect(url_for("index", error=msg))

    try:
        order = create_order(product_id=product_id, customer_name=customer_name, customer_email=customer_email)
        sqs_message_id = publish_order_event(
            {
                "order_id": order["id"],
                "product_id": product["id"],
                "product_name": product["name"],
                "amount": product["price"],
                "customer_name": customer_name,
                "customer_email": customer_email,
                "status": order["status"],
            }
        )
    except Exception as exc:
        logger.exception("Checkout failed")
        msg = f"Checkout failed: {exc}"
        return (jsonify({"error": msg}), 500) if _wants_json() else redirect(url_for("index", error=msg))

    if _wants_json():
        return (
            jsonify(
                {
                    "message": f"Order #{order['id']} placed successfully!",
                    "order": order,
                    "sqs_message_id": sqs_message_id,
                }
            ),
            201,
        )
    return redirect(
        url_for(
            "index",
            notice=f"Order #{order['id']} placed successfully!",
        )
    )


@app.route("/health", methods=["GET"])
def health():
    """Lightweight liveness check for Application Load Balancer target groups."""
    return jsonify({"status": "ok", "host": socket.gethostname()}), 200


@app.route("/health/db", methods=["GET"])
def health_db():
    """Readiness check verifying PostgreSQL connectivity."""
    try:
        ensure_db_initialized()
        ok = check_db_health()
        return jsonify({"status": "ok" if ok else "degraded"}), 200 if ok else 503
    except Exception as exc:
        logger.exception("Database health check failed")
        return jsonify({"status": "error", "detail": str(exc)}), 503


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "5000")), debug=False)
