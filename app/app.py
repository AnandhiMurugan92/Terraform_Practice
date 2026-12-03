from flask import Flask, jsonify
import os
import socket

app = Flask(__name__)


@app.route("/")
def home():
    return """
    <!DOCTYPE html>
    <html>
        <head>
            <title>Python Docker Application</title>
        </head>
        <body>
            <h1>Python Application Deployment Successful</h1>
            <p>Flask application running inside Docker</p>
            <p>Deployed through GitHub Actions</p>
        </body>
    </html>
    """


@app.route("/health")
def health():
    return jsonify(
        status="UP",
        hostname=socket.gethostname(),
        environment=os.getenv("APP_ENV", "development")
    ), 200


if __name__ == "__main__":
    app.run(
        host="0.0.0.0",
        port=8000
    )