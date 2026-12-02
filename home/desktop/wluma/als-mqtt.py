"""Serve a light sensor read from MQTT as wluma's external light sensor.

wluma reads one lux value per line from $XDG_RUNTIME_DIR/wluma/als.sock and
falls back to the laptop's own sensor whenever that socket is missing, so the
socket only exists while a fresh value is known.
"""

import argparse
import asyncio
import contextlib
import json
import os
import signal
import time
from pathlib import Path

import aiomqtt

PORT = 8883
SEND_INTERVAL = 1
MAX_AGE = 2 * 3600
EXPIRY_POLL_INTERVAL = 60
MAX_BACKOFF = 60


def now():
    # Counts through suspend, so a value from before a long sleep expires.
    return time.clock_gettime(time.CLOCK_BOOTTIME)


class LuxFeed:
    def __init__(self, path):
        self.path = path
        self.value = None
        self.updated = 0.0
        self.server = None

    async def set(self, value):
        self.value = value
        self.updated = now()
        if self.server is None:
            self.path.parent.mkdir(parents=True, exist_ok=True)
            self.server = await asyncio.start_unix_server(
                self.serve, path=self.path
            )
            print(f"serving {value} lx on {self.path}")

    def clear(self):
        if self.server is not None:
            self.server.close()
            self.server.close_clients()
            self.server = None
            print("socket removed")

    async def expire(self):
        while True:
            await asyncio.sleep(EXPIRY_POLL_INTERVAL)
            if self.server is not None and now() - self.updated > MAX_AGE:
                print("sensor value expired")
                self.clear()

    async def serve(self, _reader, writer):
        with contextlib.suppress(ConnectionError):
            while True:
                writer.write(f"{self.value}\n".encode())
                await writer.drain()
                await asyncio.sleep(SEND_INTERVAL)


async def follow_sensor(args, password, feed):
    backoff = 1
    while True:
        try:
            async with aiomqtt.Client(
                args.host,
                port=PORT,
                username=args.username,
                password=password,
                tls_params=aiomqtt.TLSParameters(),
            ) as client:
                await client.subscribe(args.topic)
                print(f"subscribed to {args.topic}")
                backoff = 1
                async for message in client.messages:
                    lux = json.loads(message.payload).get("illuminance")
                    if lux is not None:
                        await feed.set(lux)
        except aiomqtt.MqttError as error:
            # A value nobody can refresh is worse than wluma's own sensor.
            feed.clear()
            print(f"mqtt: {error}; retrying in {backoff}s")
            await asyncio.sleep(backoff)
            backoff = min(backoff * 2, MAX_BACKOFF)


async def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--host", required=True)
    parser.add_argument("--username", required=True)
    parser.add_argument("--password-file", type=Path, required=True)
    parser.add_argument("--topic", required=True)
    args = parser.parse_args()

    password = args.password_file.read_text().strip()
    runtime = Path(os.environ["XDG_RUNTIME_DIR"])
    feed = LuxFeed(runtime / "wluma" / "als.sock")
    main_task = asyncio.current_task()
    loop = asyncio.get_running_loop()
    loop.add_signal_handler(signal.SIGTERM, main_task.cancel)

    try:
        async with asyncio.TaskGroup() as tasks:
            tasks.create_task(follow_sensor(args, password, feed))
            tasks.create_task(feed.expire())
    finally:
        feed.clear()


if __name__ == "__main__":
    with contextlib.suppress(asyncio.CancelledError):
        asyncio.run(main())
