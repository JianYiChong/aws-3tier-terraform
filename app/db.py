"""PostgreSQL database access layer for the 3-tier Cloud Shop app."""

from contextlib import contextmanager
import os
from typing import Any

import psycopg2
from psycopg2.extras import RealDictCursor

SEED_PRODUCTS = [
    (
        "Classic Heavyweight Hoodie",
        "Soft brushed cotton hoodie built for everyday comfort.",
        49.99,
        "https://placehold.co/600x400/0f172a/e2e8f0?text=Classic+Hoodie",
    ),
    (
        "PBT Mechanical Keycap Set",
        "Durable matte keycaps with clean, crisp legends.",
        34.50,
        "https://placehold.co/600x400/0f172a/e2e8f0?text=Keycap+Set",
    ),
    (
        "Insulated Travel Tumbler",
        "Double-wall stainless steel tumbler that keeps drinks hot or cold.",
        24.00,
        "https://placehold.co/600x400/0f172a/e2e8f0?text=Travel+Tumbler",
    ),
]


def _db_config() -> dict[str, Any]:
    return {
        "host": os.environ.get("DB_HOST", "localhost"),
        "port": int(os.environ.get("DB_PORT", "5432")),
        "dbname": os.environ.get("DB_NAME", "cloudshop"),
        "user": os.environ.get("DB_USER", "postgres"),
        "password": os.environ.get("DB_PASSWORD", "postgres"),
        "sslmode": os.environ.get("DB_SSLMODE", "prefer"),
        "connect_timeout": 5,
    }


@contextmanager
def get_connection():
    """Yield a PostgreSQL connection and close it cleanly after use."""
    conn = psycopg2.connect(**_db_config(), cursor_factory=RealDictCursor)
    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def init_db() -> None:
    """Create tables if missing and seed initial products for an empty database."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS products (
                    id SERIAL PRIMARY KEY,
                    name VARCHAR(120) NOT NULL,
                    description TEXT NOT NULL,
                    price NUMERIC(10, 2) NOT NULL,
                    image_url TEXT NOT NULL,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                );
                """
            )
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS orders (
                    id SERIAL PRIMARY KEY,
                    product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
                    customer_name VARCHAR(120) NOT NULL,
                    customer_email VARCHAR(180) NOT NULL,
                    status VARCHAR(32) NOT NULL DEFAULT 'PENDING',
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                );
                """
            )
            cur.execute("SELECT COUNT(*) AS count FROM products;")
            row = cur.fetchone()
            if row and row["count"] == 0:
                cur.executemany(
                    """
                    INSERT INTO products (name, description, price, image_url)
                    VALUES (%s, %s, %s, %s);
                    """,
                    SEED_PRODUCTS,
                )


def check_db_health() -> bool:
    """Verify PostgreSQL connectivity with a lightweight query."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT 1;")
            return cur.fetchone() is not None


def list_products() -> list[dict[str, Any]]:
    """Return all products ordered newest-first."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id, name, description, price::float AS price, image_url, created_at
                FROM products
                ORDER BY id DESC;
                """
            )
            return [dict(row) for row in cur.fetchall()]


def get_product(product_id: int) -> dict[str, Any] | None:
    """Fetch a single product by ID."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id, name, description, price::float AS price, image_url, created_at
                FROM products
                WHERE id = %s;
                """,
                (product_id,),
            )
            row = cur.fetchone()
            return dict(row) if row else None


def create_product(name: str, description: str, price: float, image_url: str) -> dict[str, Any]:
    """Insert a new product and return the created record."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO products (name, description, price, image_url)
                VALUES (%s, %s, %s, %s)
                RETURNING id, name, description, price::float AS price, image_url, created_at;
                """,
                (name, description, price, image_url),
            )
            return dict(cur.fetchone())


def create_order(product_id: int, customer_name: str, customer_email: str) -> dict[str, Any]:
    """Insert a new PENDING order and return the created record."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO orders (product_id, customer_name, customer_email, status)
                VALUES (%s, %s, %s, 'PENDING')
                RETURNING id, product_id, customer_name, customer_email, status, created_at;
                """,
                (product_id, customer_name, customer_email),
            )
            return dict(cur.fetchone())


def list_recent_orders(limit: int = 10) -> list[dict[str, Any]]:
    """Return the most recent orders joined with product name and price."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT
                    o.id,
                    o.product_id,
                    p.name AS product_name,
                    p.price::float AS product_price,
                    o.customer_name,
                    o.customer_email,
                    o.status,
                    o.created_at
                FROM orders o
                JOIN products p ON p.id = o.product_id
                ORDER BY o.id DESC
                LIMIT %s;
                """,
                (limit,),
            )
            return [dict(row) for row in cur.fetchall()]
