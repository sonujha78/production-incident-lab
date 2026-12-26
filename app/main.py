"""Order API."""
import logging
import os
import time
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Request, Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest
from pydantic import BaseModel, Field

from app import services

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("api")

VERSION = os.getenv("APP_VERSION", "dev")
CHAOS = os.getenv("CHAOS", "")  # lab only
REQUESTS = Counter("http_requests_total", "HTTP requests", ["method", "path", "status"])
LATENCY = Histogram("http_request_duration_seconds", "Request latency", ["path"])


@asynccontextmanager
async def lifespan(_app):
    try:
        services.init_db()
    except Exception:
        log.exception("database not available at startup")
    yield


app = FastAPI(title="Order API", lifespan=lifespan)


class OrderIn(BaseModel):
    item: str = Field(min_length=1, max_length=100)
    amount: float = Field(gt=0, lt=1_000_000)


@app.middleware("http")
async def metrics_middleware(request: Request, call_next):
    start = time.perf_counter()
    status = 500
    try:
        response = await call_next(request)
        status = response.status_code
        return response
    finally:
        route = request.scope.get("route")
        path = route.path if route else "unmatched"
        REQUESTS.labels(request.method, path, status).inc()
        LATENCY.labels(path).observe(time.perf_counter() - start)


@app.get("/health")
def health():
    """Liveness: the process is running."""
    return {"status": "ok"}


@app.get("/ready")
def ready(response: Response):
    """Readiness: dependencies are reachable."""
    checks = services.check_dependencies()
    if CHAOS == "not-ready":
        checks["app"] = "down"
    if any(state != "ok" for state in checks.values()):
        response.status_code = 503
    return checks


@app.get("/version")
def version():
    return {"version": VERSION}


@app.get("/metrics")
def metrics():
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)


@app.post("/orders", status_code=201)
def create_order(order: OrderIn):
    if CHAOS == "errors":
        raise HTTPException(500, "injected failure")
    try:
        order_id = services.create_order(order.item, order.amount)
        services.publish_payment(order_id)
    except Exception:
        log.exception("order creation failed")
        raise HTTPException(503, "service temporarily unavailable")
    return {"id": order_id, "status": "pending"}


@app.get("/orders/{order_id}")
def read_order(order_id: int):
    order = services.get_order(order_id)
    if order is None:
        raise HTTPException(404, "order not found")
    return order
