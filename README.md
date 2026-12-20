# flask-app-ecs

Simple Flask app to be run on AWS ECS, packaged as a production-ready Docker image.

## Endpoints

| Method | Path      | Response                                  |
|--------|-----------|-------------------------------------------|
| GET    | `/`       | `200` – welcome message (plain text)      |
| GET    | `/health` | `200` – `{"status": "ok"}` (JSON)         |

`/health` is intended for load balancer / ECS / Docker health checks.

## Project layout

```
.
├── app.py                 # Flask application (routes: /, /health)
├── run.py                 # Local development entrypoint (Flask dev server)
├── requirements.txt       # Runtime dependencies (Flask, Werkzeug, gunicorn)
├── requirements-dev.txt   # Dev/test dependencies (runtime + pytest)
├── pytest.ini             # pytest configuration
├── tests/
│   └── test_app.py        # Unit tests
├── Dockerfile             # Production image (multi-stage, non-root, gunicorn, HEALTHCHECK)
├── Dockerfile-multi       # Alternative distroless image (runs the dev server via run.py)
└── .dockerignore          # Files excluded from the Docker build context
```

## Prerequisites

- Python 3.10+
- Docker (optional, for container builds)

## Run locally

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt

python run.py            # serves on http://localhost:8000
```

Configuration via environment variables (all optional):

| Variable      | Default   | Description                              |
|---------------|-----------|------------------------------------------|
| `HOST`        | `0.0.0.0` | Bind address for `run.py`                 |
| `PORT`        | `8000`    | Listening port (`run.py` and Docker image) |
| `FLASK_DEBUG` | `0`       | Set to `1` to enable debug mode locally. Never enable in production. |
| `GUNICORN_WORKERS` | `2`  | Number of gunicorn workers (Docker image only) |

Check it:

```bash
curl http://localhost:8000/
curl -i http://localhost:8000/health
```

## Run the tests

```bash
source .venv/bin/activate
pytest -v
```

## Build and run with Docker

```bash
docker build -t flask-app-ecs .
docker run -d --name flask-app-ecs -p 8000:8000 flask-app-ecs

curl -i http://localhost:8000/health
docker inspect --format '{{.State.Health.Status}}' flask-app-ecs   # -> healthy
```

The image:

- uses a multi-stage build on `python:3.12-slim` (dependencies installed in a virtualenv in the builder stage),
- runs as an unprivileged `app` user,
- serves the app with **gunicorn** (not the Flask dev server),
- defines a Docker `HEALTHCHECK` against `/health`,
- listens on port `8000` (override with `-e PORT=...`).

## Deploying to ECS

- Container port: `8000`
- Health check path for the ALB target group: `/health` (expects HTTP `200`)
- Do not bake secrets into the image; pass them via ECS task definition secrets (AWS Secrets Manager / SSM Parameter Store).
