"""Consumes payment jobs and marks orders as paid."""
import json
import logging
import time

from app import services

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("worker")


def handle(channel, method, _properties, body):
    try:
        order_id = json.loads(body)["order_id"]
        time.sleep(0.2)  # simulated payment gateway call
        services.mark_paid(order_id)
        channel.basic_ack(method.delivery_tag)
        log.info("order %s paid", order_id)
    except Exception:
        log.exception("payment failed, moving message to dead-letter queue")
        channel.basic_nack(method.delivery_tag, requeue=False)


def main():
    while True:
        try:
            services.init_db()
            channel = services.rabbit().channel()
            services.declare_queues(channel)
            channel.basic_qos(prefetch_count=10)
            channel.basic_consume(queue=services.QUEUE, on_message_callback=handle)
            log.info("worker started")
            channel.start_consuming()
        except Exception:
            log.exception("connection lost, retrying in 5 seconds")
            time.sleep(5)


if __name__ == "__main__":
    main()
