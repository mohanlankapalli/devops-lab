# WorkTrack — DevNexus Engineering Portal

WorkTrack is the first service of the NexusFlow platform. It serves as the internal engineering portal for DevNexus Technologies, displaying the company overview, Phase 1 roadmap progress, incident log, runbooks, and team structure.

## Tech Stack

- Python 3.11
- Flask 3.0.3

## Endpoints

| Endpoint   | Purpose                                      |
|------------|----------------------------------------------|
| `/`        | Main engineering portal dashboard            |
| `/health`  | Kubernetes liveness and readiness probe      |
| `/metrics` | Prometheus-compatible metrics endpoint       |

## Local Development

```bash
pip install -r requirements.txt
python app.py
```

Access at: http://localhost:5000

## Running with Docker

```bash
docker build -t worktrack:latest .
docker run -p 5000:5000 worktrack:latest
```

## Deployment

Deployed to Minikube in the `devnexus-dev` namespace via Kubernetes manifests in `kubernetes/worktrack/`.
