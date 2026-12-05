# DevNexus Technologies — Architecture Overview

## Phase 1 Architecture (Current)

In Phase 1, DevNexus runs a single service — **WorkTrack** — in a local Kubernetes environment (Minikube). The setup mirrors what a small startup would have before moving to cloud infrastructure.

---

## Environment: Local (Minikube)

```
┌─────────────────────────────────────────────────────────┐
│  Developer Machine (Windows 11 + WSL2 Ubuntu)           │
│                                                         │
│  ┌─────────────────────────────────────────────────┐   │
│  │  Minikube Cluster                               │   │
│  │                                                 │   │
│  │  Namespace: devnexus-dev                        │   │
│  │  ┌────────────────────────────────────────┐     │   │
│  │  │  WorkTrack Deployment (2 replicas)     │     │   │
│  │  │  - Flask API                           │     │   │
│  │  │  - Liveness + Readiness Probes         │     │   │
│  │  │  - CPU/Memory limits defined           │     │   │
│  │  └────────────────────────────────────────┘     │   │
│  │                                                 │   │
│  │  Namespace: monitoring                          │   │
│  │  ┌───────────────┐  ┌───────────────────┐       │   │
│  │  │  Prometheus   │  │  Grafana          │       │   │
│  │  │  (metrics)    │  │  (dashboards)     │       │   │
│  │  └───────────────┘  └───────────────────┘       │   │
│  │                                                 │   │
│  └─────────────────────────────────────────────────┘   │
│                                                         │
│  Jenkins (Docker container, port 8080)                  │
│  Docker Desktop (builds and local registry)             │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## CI/CD Flow (Phase 1)

```
Developer pushes code to GitHub
        │
        ▼
Jenkins detects push (webhook or poll)
        │
        ▼
Stage 1: Checkout code from GitHub
        │
        ▼
Stage 2: Run unit tests
        │
        ▼
Stage 3: Build Docker image
        │
        ▼
Stage 4: Trivy vulnerability scan
        │
  ┌─────┴─────┐
  │           │
PASS        FAIL → Pipeline stops, alert sent
  │
  ▼
Stage 5: Push image to registry
        │
        ▼
Stage 6: Deploy to devnexus-dev namespace
        │
        ▼
Stage 7: Smoke test (curl health endpoint)
```

---

## Networking

| Component          | Port  | Access                          |
|--------------------|-------|---------------------------------|
| WorkTrack API      | 5000  | Inside cluster via ClusterIP    |
| WorkTrack (local)  | 30080 | NodePort for local browser access |
| Jenkins            | 8080  | Localhost (Docker port mapping) |
| Prometheus         | 9090  | NodePort / kubectl port-forward |
| Grafana            | 3000  | NodePort / kubectl port-forward |

---

## Phase 2 Target Architecture (Reference)

When DevNexus grows into Phase 2, the architecture will evolve to:

- Three separate namespaces: `devnexus-dev`, `devnexus-staging`, `devnexus-prod`
- Three additional services: ReleaseOps, PulseBoard, and an API Gateway
- Helm charts replacing raw manifests
- A PostgreSQL database (StatefulSet or managed RDS)
- ArgoCD for GitOps-based deployments
- Centralized logging (Loki or ELK)

---

## Architecture Decision Records (ADRs)

ADRs are stored here as the architecture evolves. Each major technical decision gets its own ADR.

| ADR   | Decision                                              | Status   |
|-------|-------------------------------------------------------|----------|
| ADR-001 | Use Minikube for local Kubernetes in Phase 1        | Accepted |
| ADR-002 | Use Flask (Python) for WorkTrack API in Phase 1     | Accepted |
| ADR-003 | Use Jenkins for CI/CD in Phase 1                    | Accepted |
| ADR-004 | Use NodePort for local service access in Phase 1    | Accepted |
