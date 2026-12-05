# DevNexus Technologies — Phase 1 Roadmap

## Phase 1 Objective

Stand up the core engineering environment for the **WorkTrack** service (the first NexusFlow module) on a local Kubernetes cluster, with a basic CI/CD pipeline, container scanning, and monitoring.

By the end of Phase 1, you will have:
- A containerized application running on Minikube
- A working Jenkins CI/CD pipeline that builds, scans, and deploys it
- Prometheus and Grafana collecting and displaying metrics
- At least one real incident to troubleshoot and document

---

## Milestones

### Milestone 1 — Environment Setup
**Goal:** Confirm your local DevOps environment is fully operational.

Tasks:
- [ ] Verify WSL2 Ubuntu, Docker Desktop, and Minikube are running correctly
- [ ] Confirm kubectl connects to Minikube
- [ ] Confirm Docker builds and runs a simple container
- [ ] Create the Kubernetes namespaces for DevNexus (`devnexus-dev`)
- [ ] Document your environment in `company-docs/architecture/local-environment.md`

Estimated time: 1–2 sessions

---

### Milestone 2 — First Application
**Goal:** Build and run the WorkTrack service as a Docker container.

Context: The backend team has handed you the WorkTrack service. It is a simple Python Flask API. Your job is to containerize it and get it running.

Tasks:
- [ ] Review the application code in `applications/worktrack/`
- [ ] Write a `Dockerfile` in `containers/worktrack/`
- [ ] Build the Docker image locally
- [ ] Run the container and verify the API responds
- [ ] Push the image to a local registry (or Docker Hub for now)

Estimated time: 1–2 sessions

---

### Milestone 3 — Kubernetes Deployment
**Goal:** Deploy WorkTrack to Minikube using Kubernetes manifests.

Tasks:
- [ ] Write a `Deployment` manifest for WorkTrack
- [ ] Write a `Service` manifest (ClusterIP + NodePort for local access)
- [ ] Apply manifests to `devnexus-dev` namespace
- [ ] Verify pods are running and the service is reachable
- [ ] Introduce a deliberate failure and troubleshoot it (pod crash, wrong image tag)

Estimated time: 2 sessions

---

### Milestone 4 — CI/CD Pipeline
**Goal:** Set up Jenkins to automate build, scan, and deploy on every code push.

Tasks:
- [ ] Install and configure Jenkins locally (via Docker)
- [ ] Create a `Jenkinsfile` in `cicd/worktrack/`
- [ ] Pipeline stages: Checkout → Build → Trivy Scan → Docker Build → Deploy to Dev
- [ ] Test the pipeline by pushing a code change
- [ ] Simulate a pipeline failure and fix it

Estimated time: 2–3 sessions

---

### Milestone 5 — Monitoring and Alerting
**Goal:** Set up Prometheus and Grafana to monitor the WorkTrack service.

Tasks:
- [ ] Deploy Prometheus to Minikube
- [ ] Deploy Grafana to Minikube
- [ ] Configure Prometheus to scrape WorkTrack metrics
- [ ] Create a basic Grafana dashboard (request rate, error rate, pod restarts)
- [ ] Set up an alert rule for pod restarts > 3
- [ ] Trigger the alert deliberately and observe it firing

Estimated time: 2–3 sessions

---

### Milestone 6 — First Incident
**Goal:** Experience a realistic incident from alert to postmortem.

Scenario: At 2:14 AM, `#devops-alerts` fires: `WorkTrack API is returning 5xx errors`. Clients are affected. You are on call.

Tasks:
- [ ] Acknowledge the incident
- [ ] Follow the incident response runbook
- [ ] Identify the root cause
- [ ] Apply the fix
- [ ] Verify recovery
- [ ] Write an incident report and postmortem

Estimated time: 1–2 sessions

---

## Phase 1 Completion Criteria

You have completed Phase 1 when:

1. WorkTrack is running on Minikube and accessible
2. A Jenkins pipeline builds and deploys it automatically on code push
3. Prometheus is collecting metrics; Grafana has a working dashboard
4. You have resolved at least one simulated incident and written a postmortem
5. All relevant documentation is committed to `company-docs/`

After Phase 1 is complete, you will move to Phase 2: multi-environment promotion, staging/production environments, and GitOps.

---

## Progress Tracker

| Milestone                      | Status      | Completed  |
|-------------------------------|-------------|------------|
| 1 — Environment Setup          | ✅ Complete | 2025-12-05 |
| 2 — First Application          | Not started |            |
| 3 — Kubernetes Deployment      | Not started |            |
| 4 — CI/CD Pipeline             | Not started |            |
| 5 — Monitoring and Alerting    | Not started |            |
| 6 — First Incident             | Not started |            |
