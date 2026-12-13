import os
from flask import Flask, jsonify

app = Flask(__name__)

@app.get("/api/health")
def health():
    return jsonify({"status": "ok", "service": "backend"}), 200

@app.get("/api/db-check")
def db_check():
    import psycopg
    try:
        with psycopg.connect(
            host=os.environ["DB_HOST"],
            port=int(os.getenv("DB_PORT", "5432")),
            dbname=os.environ["DB_NAME"],
            user=os.environ["DB_USERNAME"],
            password=os.environ["DB_PASSWORD"],
            connect_timeout=3,
        ) as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
                cur.fetchone()
        return jsonify({"status": "ok", "database": "connected"}), 200
    except Exception:
        app.logger.exception("Database connection failed")
        return jsonify({"status": "error", "database": "unavailable"}), 503
