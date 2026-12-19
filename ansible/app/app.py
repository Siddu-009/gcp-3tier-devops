import os
import re
import json
from urllib.request import Request, urlopen
from decimal import Decimal

import psycopg2
from flask import Flask, jsonify, request
from psycopg2.extras import RealDictCursor

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 16 * 1024


# Trusted server-side product catalogue.
# Prices received from the browser are never trusted.
PRODUCTS = {
    1: {"name": "Wireless Headphones", "price": Decimal("2499.00")},
    2: {"name": "Smart Watch", "price": Decimal("3299.00")},
    3: {"name": "Classic Sneakers", "price": Decimal("1899.00")},
    4: {"name": "Travel Backpack", "price": Decimal("1499.00")},
    5: {"name": "Premium Sunglasses", "price": Decimal("999.00")},
    6: {"name": "Modern Desk Lamp", "price": Decimal("1299.00")},
    7: {"name": "Bluetooth Speaker", "price": Decimal("1799.00")},
    8: {"name": "Casual Hoodie", "price": Decimal("1599.00")},
}


def get_db_connection():
    return psycopg2.connect(
        host=os.environ["DB_HOST"],
        port=os.environ.get("DB_PORT", "5432"),
        dbname=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        connect_timeout=5
    )


@app.route("/")
def home():
    return jsonify({
        "application": "GCP Three-Tier DevOps Application",
        "status": "running",
        "database": "PostgreSQL"
    })


@app.route("/health")
def health():
    return jsonify({"status": "healthy"})


@app.route("/db-check")
def db_check():
    try:
        conn = get_db_connection()
        with conn.cursor() as cur:
            cur.execute("SELECT version();")
            version = cur.fetchone()[0]
        conn.close()

        return jsonify({
            "database": "connected",
            "version": version
        })
    except Exception:
        app.logger.exception("Database connectivity check failed")
        return jsonify({"database": "unavailable"}), 503


@app.route("/items")
def items():
    try:
        conn = get_db_connection()

        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute("""
                CREATE TABLE IF NOT EXISTS items (
                    id SERIAL PRIMARY KEY,
                    name VARCHAR(100) NOT NULL
                )
            """)
            conn.commit()

            cur.execute("SELECT id, name FROM items ORDER BY id;")
            rows = cur.fetchall()

        conn.close()
        return jsonify(rows)

    except Exception:
        app.logger.exception("Items query failed")
        return jsonify({"error": "Unable to retrieve items"}), 500


@app.route("/api/checkout", methods=["POST"])
def checkout():
    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return jsonify({"error": "Invalid JSON request."}), 400

    customer = data.get("customer")
    cart_items = data.get("items")

    if not isinstance(customer, dict) or not isinstance(cart_items, list):
        return jsonify({"error": "Customer details and cart items are required."}), 400

    name = str(customer.get("name", "")).strip()
    email = str(customer.get("email", "")).strip().lower()
    phone = str(customer.get("phone", "")).strip()
    address = str(customer.get("address", "")).strip()

    if not name or len(name) > 100:
        return jsonify({"error": "Enter a valid name (maximum 100 characters)."}), 400

    if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email) or len(email) > 254:
        return jsonify({"error": "Enter a valid email address."}), 400

    if not re.fullmatch(r"[0-9+\-\s()]{7,20}", phone):
        return jsonify({"error": "Enter a valid phone number."}), 400

    if not address or len(address) > 500:
        return jsonify({"error": "Enter a valid delivery address (maximum 500 characters)."}), 400

    if not cart_items or len(cart_items) > 8:
        return jsonify({"error": "Your cart is empty or contains invalid items."}), 400

    validated_items = []
    total = Decimal("0.00")
    seen_ids = set()

    for item in cart_items:
        if not isinstance(item, dict):
            return jsonify({"error": "Invalid cart item."}), 400

        product_id = item.get("id")
        quantity = item.get("quantity")

        if (
            not isinstance(product_id, int)
            or isinstance(product_id, bool)
            or product_id not in PRODUCTS
        ):
            return jsonify({"error": "Unknown product in cart."}), 400

        if (
            not isinstance(quantity, int)
            or isinstance(quantity, bool)
            or quantity < 1
            or quantity > 20
        ):
            return jsonify({"error": "Product quantity must be between 1 and 20."}), 400

        if product_id in seen_ids:
            return jsonify({"error": "Duplicate product in cart."}), 400

        seen_ids.add(product_id)

        product = PRODUCTS[product_id]
        line_total = product["price"] * quantity
        total += line_total

        validated_items.append({
            "id": product_id,
            "name": product["name"],
            "price": product["price"],
            "quantity": quantity,
            "line_total": line_total
        })

    conn = None

    try:
        conn = get_db_connection()

        # Both order and item records are saved in one transaction.
        with conn:
            with conn.cursor() as cur:
                cur.execute("""
                    CREATE TABLE IF NOT EXISTS orders (
                        id BIGSERIAL PRIMARY KEY,
                        customer_name VARCHAR(100) NOT NULL,
                        customer_email VARCHAR(254) NOT NULL,
                        customer_phone VARCHAR(20) NOT NULL,
                        delivery_address VARCHAR(500) NOT NULL,
                        total_amount NUMERIC(12, 2) NOT NULL,
                        status VARCHAR(30) NOT NULL DEFAULT 'DEMO_ORDER',
                        created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
                    )
                """)

                cur.execute("""
                    CREATE TABLE IF NOT EXISTS order_items (
                        id BIGSERIAL PRIMARY KEY,
                        order_id BIGINT NOT NULL REFERENCES orders(id)
                            ON DELETE CASCADE,
                        product_id INTEGER NOT NULL,
                        product_name VARCHAR(100) NOT NULL,
                        unit_price NUMERIC(12, 2) NOT NULL,
                        quantity INTEGER NOT NULL CHECK (quantity > 0),
                        line_total NUMERIC(12, 2) NOT NULL
                    )
                """)

                cur.execute("""
                    INSERT INTO orders (
                        customer_name,
                        customer_email,
                        customer_phone,
                        delivery_address,
                        total_amount,
                        status
                    )
                    VALUES (%s, %s, %s, %s, %s, 'DEMO_ORDER')
                    RETURNING id
                """, (name, email, phone, address, total))

                order_id = cur.fetchone()[0]

                for item in validated_items:
                    cur.execute("""
                        INSERT INTO order_items (
                            order_id,
                            product_id,
                            product_name,
                            unit_price,
                            quantity,
                            line_total
                        )
                        VALUES (%s, %s, %s, %s, %s, %s)
                    """, (
                        order_id,
                        item["id"],
                        item["name"],
                        item["price"],
                        item["quantity"],
                        item["line_total"]
                    ))

        # Send Slack notification after the database transaction commits.
        try:
            webhook_url = os.environ.get("SLACK_WEBHOOK_URL", "").strip()
            if webhook_url:
                item_lines = "\\n".join(
                    f"- {item['name']} x {item['quantity']}"
                    for item in validated_items
                )
                message = {
                    "text": (
                        f":package: *New NovaStore order: NS-{order_id:06d}*\\n"
                        f"*Total:* Rs. {total:.2f}\\n"
                        f"*Items:*\\n{item_lines}\\n"
                        "*Status:* DEMO_ORDER"
                    )
                }
                req = Request(
                    webhook_url,
                    data=json.dumps(message).encode("utf-8"),
                    headers={"Content-Type": "application/json"},
                    method="POST"
                )
                with urlopen(req, timeout=5) as response:
                    if response.status != 200:
                        raise RuntimeError(
                            f"Slack returned HTTP {response.status}"
                        )
            else:
                app.logger.warning("Slack webhook is not configured.")

        except Exception:
            app.logger.exception(
                "Slack notification failed; order remains saved."
            )

        return jsonify({
            "message": "Your demo order was placed successfully.",
            "order_id": order_id,
            "order_number": f"NS-{order_id:06d}",
            "total": float(total),
            "status": "DEMO_ORDER"
        }), 201

    except Exception:
        app.logger.exception("Checkout failed")
        return jsonify({
            "error": "Unable to place your order. Please try again."
        }), 500

    finally:
        if conn is not None:
            conn.close()
