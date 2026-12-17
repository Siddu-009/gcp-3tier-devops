import os
from flask import Flask, jsonify
import psycopg2
from psycopg2.extras import RealDictCursor

app = Flask(__name__)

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
        cur = conn.cursor()
        cur.execute("SELECT version();")
        version = cur.fetchone()[0]
        cur.close()
        conn.close()
        return jsonify({"database": "connected", "version": version})
    except Exception:
        app.logger.exception("Database connectivity check failed")
        return jsonify({"database": "unavailable"}), 503

@app.route("/items")
def items():
    try:
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute("""
            CREATE TABLE IF NOT EXISTS items (
                id SERIAL PRIMARY KEY,
                name VARCHAR(100) NOT NULL
            )
        """)
        conn.commit()
        cur.execute("SELECT id, name FROM items ORDER BY id;")
        rows = cur.fetchall()
        cur.close()
        conn.close()
        return jsonify(rows)
    except Exception:
        app.logger.exception("Items query failed")
        return jsonify({"error": "Unable to retrieve items"}), 500
