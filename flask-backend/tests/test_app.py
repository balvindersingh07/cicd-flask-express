import os
import sys

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from app import app  # noqa: E402


def client():
    app.config["TESTING"] = True
    return app.test_client()


def test_health():
    res = client().get("/health")
    assert res.status_code == 200
    assert res.get_json()["status"] == "ok"


def test_index():
    res = client().get("/")
    assert res.status_code == 200
    assert res.get_json()["service"] == "flask-backend"


def test_data_endpoint():
    res = client().get("/api/data")
    assert res.status_code == 200
    body = res.get_json()
    assert "items" in body
    assert len(body["items"]) == 3
