import os
from datetime import datetime, timezone

from flask import Flask, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # allow the Express frontend to call this API from the browser

APP_NAME = "flask-backend"
APP_VERSION = "1.0.0"


@app.route("/")
def index():
    return jsonify(
        {
            "service": APP_NAME,
            "version": APP_VERSION,
            "message": "Flask backend is running.",
        }
    )


@app.route("/health")
def health():
    """Lightweight health check used by Jenkins and pm2."""
    return jsonify({"status": "ok", "service": APP_NAME}), 200


@app.route("/api/data")
def data():
    """Sample API endpoint consumed by the Express frontend."""
    return jsonify(
        {
            "service": APP_NAME,
            "version": APP_VERSION,
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "items": [
                {"id": 1, "name": "Alpha"},
                {"id": 2, "name": "Bravo"},
                {"id": 3, "name": "Charlie"},
            ],
        }
    )


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=False)
