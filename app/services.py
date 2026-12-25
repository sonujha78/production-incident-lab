"""Connections to PostgreSQL, Redis and RabbitMQ."""
import json
import os

import pika
import psycopg
import redis

QUEUE = "payments"
DLQ = "payments.dead"

SCHEMA = """
CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    item TEXT NOT NULL,
    amount NUMERIC(10,2) NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
)
"""


def db():
    return psycopg.connect(os.environ["DATABASE_URL"], connect_timeout=3)


def init_db():
    with db() as conn:
        conn.execute(SCHEMA)


def cache():
    return redis.Redis.from_url(
        os.environ["REDIS_URL"], socket_timeout=2, socket_connect_timeout=2
    )


def rabbit():
    params = pika.URLParameters(os.environ["RABBITMQ_URL"])
    params.socket_timeout = 3
    params.blocked_connection_timeout = 5
    return pika.BlockingConnection(params)


def declare_queues(channel):
    channel.queue_declare(queue=DLQ, durable=True)
    channel.queue_declare(
        queue=QUEUE,
        durable=True,
        arguments={"x-dead-letter-exchange": "", "x-dead-letter-routing-key": DLQ},
    )


def create_order(item, amount):
    with db() as conn:
        row = conn.execute(
            "INSERT INTO orders (item, amount) VALUES (%s, %s) RETURNING id",
            (item, amount),
        ).fetchone()
    return row[0]


def get_order(order_id):
    key = f"order:{order_id}"
    try:
        cached = cache().get(key)
        if cached:
            return json.loads(cached)
    except redis.RedisError:
        pass  # cache is optional, fall back to the database
    with db() as conn:
        row = conn.execute(
            "SELECT id, item, amount, status FROM orders WHERE id = %s", (order_id,)
        ).fetchone()
    if row is None:
        return None
    order = {"id": row[0], "item": row[1], "amount": float(row[2]), "status": row[3]}
    if order["status"] == "paid":  # only final states are safe to cache
        try:
            cache().setex(key, 60, json.dumps(order))
        except redis.RedisError:
            pass
    return order


def mark_paid(order_id):
    with db() as conn:
        conn.execute("UPDATE orders SET status = 'paid' WHERE id = %s", (order_id,))


def publish_payment(order_id):
    conn = rabbit()
    try:
        channel = conn.channel()
        declare_queues(channel)
        channel.confirm_delivery()
        channel.basic_publish(
            exchange="",
            routing_key=QUEUE,
            body=json.dumps({"order_id": order_id}),
            properties=pika.BasicProperties(delivery_mode=2),
        )
    finally:
        conn.close()


def check_dependencies():
    def check_db():
        with db() as conn:
            conn.execute("SELECT 1")

    def check_rabbit():
        rabbit().close()

    results = {}
    for name, check in (
        ("postgres", check_db),
        ("redis", lambda: cache().ping()),
        ("rabbitmq", check_rabbit),
    ):
        try:
            check()
            results[name] = "ok"
        except Exception:
            results[name] = "down"
    return results
