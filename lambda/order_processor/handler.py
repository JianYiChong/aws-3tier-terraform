"""AWS Lambda handler that consumes SQS order events and confirms orders in RDS."""

import json
import logging
import os
import ssl
from typing import Any

import boto3
import pg8000.dbapi

logger = logging.getLogger()
logger.setLevel(os.environ.get("LOG_LEVEL", "INFO"))

_ssm_client = boto3.client("ssm", region_name=os.environ.get("AWS_REGION", "ap-southeast-2"))
_cached_db_config: dict[str, Any] | None = None


def _get_db_config() -> dict[str, Any]:
    """Fetch and cache RDS connection parameters from SSM Parameter Store."""
    global _cached_db_config
    if _cached_db_config is not None:
        return _cached_db_config

    prefix = os.environ["SSM_DB_PREFIX"]
    names = [f"{prefix}/host", f"{prefix}/name", f"{prefix}/user", f"{prefix}/password"]
    response = _ssm_client.get_parameters(Names=names, WithDecryption=True)

    values = {param["Name"]: param["Value"] for param in response.get("Parameters", [])}
    missing = [name for name in names if name not in values]
    if missing:
        raise RuntimeError(f"Missing SSM DB parameters: {missing}")

    _cached_db_config = {
        "host": values[f"{prefix}/host"],
        "port": 5432,
        "database": values[f"{prefix}/name"],
        "user": values[f"{prefix}/user"],
        "password": values[f"{prefix}/password"],
    }
    return _cached_db_config


def _connect_db():
    """Open an encrypted TLS connection to RDS PostgreSQL."""
    cfg = _get_db_config()
    ssl_ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    ssl_ctx.check_hostname = False
    ssl_ctx.verify_mode = ssl.CERT_NONE

    return pg8000.dbapi.connect(
        host=cfg["host"],
        port=cfg["port"],
        database=cfg["database"],
        user=cfg["user"],
        password=cfg["password"],
        ssl_context=ssl_ctx,
        timeout=5,
    )


def _confirm_order(conn, order_id: int) -> None:
    """Update an order status from PENDING to CONFIRMED."""
    cur = conn.cursor()
    try:
        cur.execute(
            "UPDATE orders SET status = 'CONFIRMED' WHERE id = %s AND status = 'PENDING';",
            (order_id,),
        )
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()


def lambda_handler(event: dict[str, Any], _context: Any) -> dict[str, list[dict[str, str]]]:
    """Process an SQS batch of order events and report any per-item failures."""
    records = event.get("Records", [])
    batch_item_failures: list[dict[str, str]] = []
    if not records:
        return {"batchItemFailures": batch_item_failures}

    conn = _connect_db()
    try:
        for record in records:
            message_id = record["messageId"]
            try:
                payload = json.loads(record["body"])
                order_id = int(payload["order_id"])
                _confirm_order(conn, order_id)
                logger.info("Confirmed order #%s (SQS message %s)", order_id, message_id)
            except Exception:
                logger.exception("Failed to process SQS message %s", message_id)
                batch_item_failures.append({"itemIdentifier": message_id})
    finally:
        conn.close()

    return {"batchItemFailures": batch_item_failures}
