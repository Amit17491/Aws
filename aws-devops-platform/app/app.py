import os
import time
from flask import Flask, jsonify
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)
REQS = Counter("demo_requests_total", "Total requests", ["path", "status"])
LAT = Histogram("demo_request_seconds", "Request latency", ["path"])
DATA_FILE = os.environ.get("DATA_FILE", "/data/visits.txt")


@app.route("/")
def index():
    start = time.time()
    visits = 0
    try:
        os.makedirs(os.path.dirname(DATA_FILE), exist_ok=True)
        if os.path.exists(DATA_FILE):
            visits = int(open(DATA_FILE).read() or 0)
        visits += 1
        open(DATA_FILE, "w").write(str(visits))
    except OSError:
        pass
    LAT.labels("/").observe(time.time() - start)
    REQS.labels("/", "200").inc()
    return jsonify(message="hello from aws-devops-platform", visits=visits)


@app.route("/health")
def health():
    return jsonify(status="ok")


@app.route("/metrics")
def metrics():
    return generate_latest(), 200, {"Content-Type": CONTENT_TYPE_LATEST}


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
