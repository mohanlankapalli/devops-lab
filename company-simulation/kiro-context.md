# Kiro Context File — DevNexus Technologies Simulation

> Read this file at the start of every session before doing anything.
> This is the persistent memory for the AI assistant across sessions.

---

## Current State

| Attribute        | Detail                                      |
|------------------|---------------------------------------------|
| Phase            | Phase 1 — COMPLETE                          |
| Current Milestone| All 6 milestones complete                   |
| Next Step        | Phase 2 planning and kickoff                |
| Last Session     | 2025-12-05                                  |

---

## What Has Been Built

### Application
- **WorkTrack** — Python Flask app serving the DevNexus Engineering Portal
- Endpoints: `/` (dashboard), `/health` (probe), `/metrics` (Prometheus)
- Located at: `company-simulation/applications/worktrack/`

### Container
- Multi-stage Dockerfile at `company-simulation/containers/worktrack/Dockerfile`
- Base image: `python:3.11-slim`
- Runs as non-root user `appuser`
- Current image versions in Minikube: `worktrack:1.0.0`, `worktrack:1.1.0`, plus commit SHA tags

### Kubernetes
- Namespace: `devnexus-dev`
- Deployment: 2 replicas, liveness + readiness probes, resource limits
- Service: NodePort 30080
- Manifests at: `company-simulation/kubernetes/worktrack/`

### CI/CD
- Jenkins running as Docker container on `localhost:8080`
- Jenkins credentials: `admin` / (user set during setup)
- Pipeline: `company-simulation/cicd/worktrack/Jenkinsfile`
- Stages: Checkout → Build → Trivy Scan → Load into Minikube (via SSH) → Deploy → Smoke Test
- Image tagged with Git commit SHA on every build
- SSH from Jenkins to WSL2 is configured — key is in `/var/jenkins_home/.ssh/id_rsa`

### Monitoring
- Prometheus at NodePort 30090 — scraping WorkTrack `/metrics`
- Grafana at NodePort 30030 — connected to Prometheus
- Grafana credentials: `admin` / `devnexus123`
- Alert rules: `WorkTrackDown` (up==0 for 1m), `WorkTrackPodRestarting` (restarts > 3)
- Manifests at: `company-simulation/monitoring/`

### Documentation
- Company profile: `company-docs/company-profile.md`
- Architecture: `company-docs/architecture/`
- Policies: `company-docs/policies/engineering-policies.md`
- Runbooks: `company-docs/runbooks/`
- Incident log: `company-docs/runbooks/incident-log.md`
- Postmortem: `company-docs/runbooks/postmortem-2025-12-05-worktrack-bad-image-tag.md`

---

## Incidents Logged

| ID      | Date       | Severity | Summary                            | Status   |
|---------|------------|----------|------------------------------------|----------|
| INC-001 | 2025-12-05 | P1       | Bad image tag — ErrImageNeverPull  | Resolved |

---

## Known Issues and Workarounds

| Issue | Workaround |
|---|---|
| WSL2 IP changes on every restart | Run `startup.sh` — it auto-updates Jenkinsfile and authorized_keys |
| `minikube image load` doesn't work from Jenkins container | Pipeline uses SSH to WSL2 host and runs `docker load && minikube image load` there |
| Helm chart downloads time out from WSL2 | Use raw Kubernetes manifests instead of Helm for local setup |
| ClusterIP not reachable from outside cluster | Smoke test uses `kubectl exec` + `python3 urllib` inside the pod |
| Minikube context goes stale after restart | Run `minikube update-context` in WSL2 |
| `&&` not valid in PowerShell | Use `;` to chain commands in PowerShell |

---

## Environment Details

| Component        | Detail                                      |
|------------------|---------------------------------------------|
| OS               | Windows 11 + WSL2 Ubuntu                   |
| Docker           | Docker Desktop 29.6.1                       |
| Minikube         | v1.38.1 (runs inside WSL2)                  |
| Kubernetes       | v1.35.1                                     |
| kubectl          | v1.36.1 (Windows), v1.35.1 (WSL2)          |
| Helm             | v4.2.3                                      |
| Jenkins          | LTS (Docker container)                      |
| Minikube Node IP | 192.168.49.2 (stable within session)        |
| WSL2 IP          | Changes on restart — check with `ip addr show eth0` |

---

## Startup Procedure (Every Session)

```bash
# In WSL2:
bash /mnt/c/Users/mohan/GitHub/devops-lab/company-simulation/automation/startup.sh
```

Then open tunnels in separate terminals:
```bash
minikube service worktrack -n devnexus-dev
minikube service prometheus -n monitoring
minikube service grafana -n monitoring
```

Jenkins is at `http://localhost:8080`

---

## Phase 2 — Planned Work

Phase 2 introduces:
- Multi-environment promotion: `devnexus-dev` → `devnexus-staging` → `devnexus-prod`
- Helm charts replacing raw Kubernetes manifests
- Second service: ReleaseOps
- Terraform for infrastructure management
- More complex incident scenarios
- GitOps with ArgoCD (if network allows Helm downloads)
- Centralized logging

---

## Repository Structure

```
devops-lab/
└── company-simulation/
    ├── applications/worktrack/     — Flask app source code
    ├── cicd/worktrack/             — Jenkinsfile
    ├── company-docs/               — All documentation
    │   ├── architecture/           — Architecture diagrams and ADRs
    │   ├── policies/               — Engineering policies
    │   └── runbooks/               — Incident runbooks, log, postmortems
    ├── containers/worktrack/       — Dockerfile
    ├── kubernetes/worktrack/       — K8s manifests
    ├── monitoring/                 — Prometheus and Grafana manifests
    │   ├── prometheus/
    │   └── grafana/
    ├── automation/                 — startup.sh and other scripts
    └── kiro-context.md             — This file
```
