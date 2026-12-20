from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def hello_world():
    return "Hello Dosto, welcome to DevOps Zero To Hero (Junoon  Batch 9)"


@app.route("/health")
def health():
    return jsonify(status="ok"), 200
