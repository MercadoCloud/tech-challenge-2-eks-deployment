from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return """
    <html>
        <head>
            <title>Tech Challenge 2</title>
        </head>
        <body>
            <h1>Hello, World!</h1>
            <p>Welcome to my Tech Challenge 2 application.</p>
            <p>Deployed using Docker, AWS EKS, Kubernetes and CI/CD.</p>
        </body>
    </html>
    """

@app.route("/health")
def health():
    return {"status": "healthy"}, 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
