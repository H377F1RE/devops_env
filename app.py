from flask import Flask, request, jsonify, render_template
import psycopg2
import os
import time
from datetime import datetime

app = Flask(__name__)

def get_db_connection():
    for _ in range(10):
        try:
            conn = psycopg2.connect(
                host=os.environ.get("POSTGRES_HOST", "db"),
                database=os.environ.get("POSTGRES_DB", "messages_db"),
                user=os.environ.get("POSTGRES_USER", "postgres"),
                password=os.environ.get("POSTGRES_PASSWORD", "postgres")
            )
            return conn
        except psycopg2.OperationalError:
            print("Database not ready, retrying...")
            time.sleep(2)
    raise Exception("Could not connect to database")

@app.route('/add', methods=['POST'])
def add_message():
    data = request.get_json()
    text = data.get("text")
    if not text:
        return jsonify({"error": "text is required"}), 400

    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("INSERT INTO messages (text, created_at) VALUES (%s, %s)", (text, datetime.utcnow()))
    conn.commit()
    cur.close()
    conn.close()
    return jsonify({"status": "ok", "message": text})

@app.route('/list', methods=['GET'])
def list_messages():
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("SELECT id, text, created_at FROM messages ORDER BY created_at DESC;")
    messages = [{"id": r[0], "text": r[1], "created_at": r[2].isoformat()} for r in cur.fetchall()]
    cur.close()
    conn.close()
    return jsonify(messages)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
