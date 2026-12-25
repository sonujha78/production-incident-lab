from fastapi.testclient import TestClient

from app import services
from app.main import app

client = TestClient(app)


def test_health():
    assert client.get("/health").json() == {"status": "ok"}


def test_ready_returns_503_when_a_dependency_is_down(monkeypatch):
    monkeypatch.setattr(services, "check_dependencies", lambda: {"postgres": "down"})
    assert client.get("/ready").status_code == 503


def test_create_order(monkeypatch):
    published = []
    monkeypatch.setattr(services, "create_order", lambda item, amount: 7)
    monkeypatch.setattr(services, "publish_payment", published.append)
    response = client.post("/orders", json={"item": "book", "amount": 499})
    assert response.status_code == 201
    assert published == [7]


def test_invalid_amount_is_rejected():
    response = client.post("/orders", json={"item": "book", "amount": -1})
    assert response.status_code == 422


def test_missing_order(monkeypatch):
    monkeypatch.setattr(services, "get_order", lambda order_id: None)
    assert client.get("/orders/99").status_code == 404
