"""Link tomat to the task tracked in Super Productivity.

`bar` feeds ashell the timer and the task name. The other commands are tomat
hooks: a task that tomat paused continues with the timer, no other task is
ever started.
"""
import json
import os
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

API = "http://127.0.0.1:3876"
TOKEN = Path.home() / ".config/superProductivity/local-rest-api-token"
PAUSED = Path(os.environ["XDG_RUNTIME_DIR"]) / "tomat-paused-task"
TRUNCATE = 25


def call(method, path, body=None):
    request = urllib.request.Request(
        API + path,
        method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={
            "Authorization": f"Bearer {TOKEN.read_text().strip()}",
            "Content-Type": "application/json",
        },
    )
    with urllib.request.urlopen(request, timeout=1) as response:
        return json.load(response)["data"]


def current_task():
    return call("GET", "/task-control/current")


def pause():
    if task := current_task():
        PAUSED.write_text(task["id"])
        call("POST", "/task-control/stop")


def resume():
    if not PAUSED.exists():
        return
    task_id = PAUSED.read_text()
    if not current_task() and not call("GET", f"/tasks/{task_id}")["isDone"]:
        call("POST", "/task-control/current", {"taskId": task_id})
    PAUSED.unlink(missing_ok=True)


def stop():
    PAUSED.unlink(missing_ok=True)
    call("POST", "/task-control/stop")


def task_title(phase):
    try:
        task = current_task()
        if not task and phase == "work-paused" and PAUSED.exists():
            task = call("GET", f"/tasks/{PAUSED.read_text()}")
    except OSError:  # app closed
        return ""
    return task["title"] if task and not task["isDone"] else ""


def shorten(title):
    return title[: TRUNCATE - 1] + "…" if len(title) > TRUNCATE else title


def bar():
    while True:  # daemon restart → watch exits → reconnect
        watch = subprocess.Popen(
            ["tomat", "watch", "-i", "1"], stdout=subprocess.PIPE, text=True
        )
        for line in watch.stdout:
            state = json.loads(line)
            title = task_title(state["class"])
            text = " · ".join(filter(None, [shorten(title), state["text"]]))
            payload = {"text": text, "alt": state["class"], "tooltip": title}
            print(json.dumps(payload), flush=True)
        watch.wait()
        time.sleep(1)


command = sys.argv[1]
if command == "bar":
    bar()
elif command == "stop":
    stop()
elif os.environ["TOMAT_PHASE"] == "work":  # breaks leave tracking alone
    {"pause": pause, "resume": resume}[command]()
