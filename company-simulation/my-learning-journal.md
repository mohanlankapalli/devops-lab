# My DevNexus Learning Journal

**Name:** Mohan Lankapalli  
**Role:** Application Packager & System Administrator (learning DevOps)  
**Started:** 2025-12-05  

This is my personal record of everything I have done, learned, and troubleshot in the DevNexus Technologies simulation. I write in this after every session so I never lose progress.

---

## My Experience Before This Simulation

| Tool | Experience Level | Notes |
|---|---|---|
| Git | Used before | Commits, push, pull, branches |
| GitHub | Used before | Repositories, pushing code |
| Jenkins | Used before | Familiar with pipelines |
| Docker | Used before | Building and running containers |
| Kubernetes | Used before | Basic usage |
| Prometheus | Never used | Learned in Session 1 |
| Grafana | Never used | Learned in Session 1 |
| Terraform | Never used | Coming in Phase 2 |
| Ansible | Never used | Coming in Phase 2 |
| Helm | Never used | Attempted in Session 1, used raw manifests due to network issues |

---

## How to Use This Journal

After every session:
1. Add a new session block
2. Write every command you ran and what it does
3. Write every error you hit, why it happened, and how you fixed it
4. Write down concepts that made sense to you
5. Write questions for the next session

This becomes your personal DevOps reference — better than any tutorial because it is based on what you actually did.

---

## Session 1 — 2025-12-05

### What I Completed
Phase 1 of the DevNexus simulation — all 6 milestones complete in one session.

---

### Milestone 1 — Environment Setup

**What I did:**
- Checked that WSL2 Ubuntu was running
- Verified Docker Desktop was running (version 29.6.1)
- Started Minikube inside WSL2 using Docker as the driver
- Fixed a stale Minikube kubeconfig using `minikube update-context`
- Verified kubectl could connect to the cluster
- Created the `devnexus-dev` namespace
- Ran `docker run --rm hello-world` to confirm Docker was working

**Commands I ran:**
```bash
# Check WSL2 status (ran in PowerShell)
wsl --status
wsl -l -v

# Check Docker version
docker version

# Check Minikube version and status
minikube version
minikube status

# Start Minikube with Docker driver
minikube start --driver=docker --cpus=2 --memory=4096

# Fix stale kubeconfig after restart
minikube update-context

# Check the cluster node
kubectl get nodes -o wide

# Check existing namespaces
kubectl get namespaces

# Create the DevNexus dev namespace
kubectl create namespace devnexus-dev

# Verify namespace was created
kubectl get namespaces

# Test Docker is working
docker run --rm hello-world
```

**What each flag means:**
- `--driver=docker` — use Docker Desktop as the backend for Minikube (no separate VM needed)
- `--cpus=2` — give the cluster 2 CPU cores
- `--memory=4096` — give the cluster 4GB RAM
- `-o wide` — show extra columns like IP address and node version
- `--rm` — automatically remove the container after it exits

---

### Milestone 2 — First Application

**What I did:**
- Built a Python Flask web application called WorkTrack
- WorkTrack is the DevNexus Engineering Portal — shows milestones, incidents, team, tech stack
- Wrote a multi-stage Dockerfile to containerize the app
- Built the Docker image tagged as `worktrack:1.0.0`
- Ran it locally with Docker and opened it in the browser at `http://localhost:5000`
- Verified the `/health` endpoint returned JSON

**What multi-stage Dockerfile means:**
A Dockerfile with two FROM statements. Stage 1 (builder) installs dependencies. Stage 2 (final) copies only what is needed from Stage 1. This keeps the final image small and clean — no build tools included.

**Commands I ran:**
```bash
# Build the Docker image
# -f points to the Dockerfile location
# -t names and tags the image
# the last argument is the build context (where the app code is)
docker build \
  -f containers/worktrack/Dockerfile \
  -t worktrack:1.0.0 \
  applications/worktrack/

# Run the container
# -d runs it in the background (detached)
# --name gives it a name
# -p maps host port 5000 to container port 5000
docker run -d --name worktrack-test -p 5000:5000 worktrack:1.0.0

# Check the container is running
docker ps --filter name=worktrack-test

# Test the health endpoint
curl -s http://localhost:5000/health

# Stop and remove the test container when done
docker stop worktrack-test
docker rm worktrack-test
```

**Application endpoints:**
| Endpoint | Purpose |
|---|---|
| `/` | The engineering portal dashboard |
| `/health` | Returns `{"status":"healthy"}` — used by Kubernetes probes |
| `/metrics` | Returns Prometheus-format metrics |

---

### Milestone 3 — Kubernetes Deployment

**What I did:**
- Loaded the Docker image into Minikube's internal image store
- Wrote a Kubernetes Deployment manifest (2 replicas, resource limits, health probes)
- Wrote a Kubernetes Service manifest (NodePort 30080)
- Applied both manifests to the `devnexus-dev` namespace
- Opened the portal in the browser using `minikube service`
- Deliberately deployed a bad image tag to simulate an incident
- Diagnosed the problem using kubectl commands
- Fixed it with `kubectl rollout undo`

**Why load into Minikube separately:**
Minikube runs its own internal Docker daemon separate from Docker Desktop. When you build an image with `docker build`, it goes into Docker Desktop's storage. Minikube cannot see it directly. You have to explicitly load it.

**What imagePullPolicy: Never means:**
Kubernetes normally tries to pull images from a registry (like Docker Hub). `imagePullPolicy: Never` tells Kubernetes to only use images already present locally. If the image is not found locally, it fails immediately with `ErrImageNeverPull` instead of trying to download it.

**What liveness and readiness probes do:**
- **Readiness probe** — Kubernetes checks this before sending traffic to a pod. Pod is not added to the load balancer until this passes.
- **Liveness probe** — Kubernetes checks this continuously. If it fails 3 times, Kubernetes kills and restarts the pod automatically.

**What a rolling update is:**
When you update a deployment, Kubernetes does not kill all pods at once. It creates one new pod, waits for it to become healthy, then kills one old pod. This means the service stays available during deployments. If the new pod fails, the old pods keep running and the rollout stops.

**Commands I ran:**
```bash
# Load the image into Minikube
minikube image load worktrack:1.0.0

# Check the image is in Minikube
minikube image ls | grep worktrack

# Apply the Deployment manifest
kubectl apply -f kubernetes/worktrack/deployment.yaml

# Apply the Service manifest
kubectl apply -f kubernetes/worktrack/service.yaml

# Check pods are running
kubectl get pods -n devnexus-dev

# Check the service
kubectl get svc -n devnexus-dev

# Open the portal in browser (keep terminal open — this is the tunnel)
minikube service worktrack -n devnexus-dev

# --- Simulated incident ---

# Deploy a bad image tag (image does not exist)
kubectl set image deployment/worktrack worktrack=worktrack:broken -n devnexus-dev

# Watch pods in real time — see the new pod fail
kubectl get pods -n devnexus-dev -w

# Press Ctrl+C to stop watching

# Roll back to the previous working version
kubectl rollout undo deployment/worktrack -n devnexus-dev

# Verify pods recovered
kubectl get pods -n devnexus-dev
```

**Troubleshooting I did:**
| Problem | What I saw | Root cause | Fix |
|---|---|---|---|
| Portal not opening in browser | Terminal seemed stuck after `minikube service` | The terminal must stay open — it is the tunnel | Opened a second terminal for kubectl commands |
| `kubeconfig: Misconfigured` | Minikube showed stale ports | Minikube ports shift after machine restart | `minikube update-context` |
| `ErrImageNeverPull` on bad deploy | New pod stuck, old pods still running | Image tag `worktrack:broken` does not exist in Minikube | `kubectl rollout undo` |

---

### Milestone 4 — CI/CD Pipeline

**What I did:**
- Set up Jenkins running as a Docker container
- Installed Docker CLI, kubectl, and configured kubeconfig inside Jenkins
- Set up SSH key authentication from Jenkins container to WSL2
- Created a 6-stage Jenkinsfile pipeline
- Connected Jenkins to the GitHub repository
- Ran the pipeline successfully end to end

**What each Jenkins pipeline stage does:**
| Stage | What it does |
|---|---|
| Checkout | Pulls the latest code from GitHub. Sets the image tag to the Git commit SHA |
| Build | Runs `docker build` to create the WorkTrack image |
| Security Scan | Runs Trivy to scan the image for HIGH and CRITICAL vulnerabilities |
| Load into Minikube | SSHs to WSL2 and runs `docker load` then `minikube image load` |
| Deploy | Runs `kubectl set image` to update the deployment, then waits for rollout |
| Smoke Test | Runs `kubectl exec` to call `/health` inside a running pod and confirms it returns healthy |

**Why image is tagged with Git commit SHA:**
Every build produces a unique image tag like `worktrack:a3f9c12`. This means you always know exactly which code version is running. Using `latest` is dangerous in production — you can never tell what version is actually deployed.

**What SSH from Jenkins to WSL2 does:**
Jenkins runs inside a Docker container. It cannot directly access Minikube because Minikube runs in WSL2. The solution is Jenkins SSHs into WSL2 and runs the Minikube commands there, as if a human was typing them.

**Commands I ran:**
```bash
# Start Jenkins container
docker run -d \
  --name jenkins \
  --restart=on-failure \
  -p 8080:8080 \
  -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  jenkins/jenkins:lts

# Install Docker CLI inside Jenkins
docker exec -it --user root jenkins bash -c "apt-get update -q && apt-get install -y docker.io"

# Add Jenkins user to docker group
docker exec -it --user root jenkins bash -c "usermod -aG docker jenkins"

# Restart Jenkins to apply group change
docker restart jenkins

# Install kubectl inside Jenkins
docker exec -it --user root jenkins bash -c "
  curl -LO https://dl.k8s.io/release/v1.35.1/bin/linux/amd64/kubectl &&
  install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl"

# Generate SSH key inside Jenkins
docker exec -it --user jenkins jenkins bash -c "
  mkdir -p /var/jenkins_home/.ssh &&
  ssh-keygen -t rsa -b 2048 -f /var/jenkins_home/.ssh/id_rsa -N ''"

# Copy Minikube certs into Jenkins for kubectl
docker cp ~/.minikube/ca.crt jenkins:/var/jenkins_home/.minikube/ca.crt
docker cp ~/.minikube/profiles/minikube/client.crt jenkins:/var/jenkins_home/.minikube/client.crt
docker cp ~/.minikube/profiles/minikube/client.key jenkins:/var/jenkins_home/.minikube/client.key

# Configure kubectl kubeconfig inside Jenkins
docker exec -it --user root jenkins bash -c "
  mkdir -p /var/jenkins_home/.kube &&
  kubectl config set-cluster minikube \
    --server=https://192.168.49.2:8443 \
    --certificate-authority=/var/jenkins_home/.minikube/ca.crt \
    --kubeconfig=/var/jenkins_home/.kube/config"

# Install SSH server in WSL2
sudo apt-get install openssh-server -y

# Start SSH server
sudo service ssh start

# Test SSH connection from Jenkins to WSL2
docker exec -it --user jenkins jenkins bash -c "
  ssh -i /var/jenkins_home/.ssh/id_rsa \
    -o StrictHostKeyChecking=no \
    mohan@172.26.58.51 \
    'whoami'"
```

**Troubleshooting I did:**
| Problem | What I saw | Root cause | Fix |
|---|---|---|---|
| `exit code 127` — docker not found | Jenkins pipeline failed at Build stage | Docker CLI not installed inside Jenkins container | `apt-get install docker.io` inside Jenkins |
| `minikube: not found` | Jenkins pipeline failed at Load stage | minikube not installed inside Jenkins container | Switched to SSH approach — run minikube on WSL2 host |
| `cluster "minikube" does not exist` | minikube commands failed inside Jenkins | Minikube profile lives in WSL2, not in Jenkins | Used SSH to run minikube commands from WSL2 |
| `Permission denied (publickey)` | SSH from Jenkins asked for password | authorized_keys had key broken across 5 lines | Rewrote file as single line |
| Smoke test `wget: not found` | Pipeline failed at Stage 6 | python:3.11-slim image has no wget | Used `python3 -c "import urllib.request..."` |
| Smoke test curl timed out | Pipeline failed at Stage 6 | ClusterIP is not reachable from outside the cluster | Used `kubectl exec` to run check inside the pod |

---

### Milestone 5 — Monitoring and Alerting

**What I did:**
- Created a `monitoring` namespace
- Tried to install Prometheus and Grafana using Helm — failed due to network timeouts
- Wrote raw Kubernetes manifests for Prometheus and Grafana instead
- Deployed both successfully
- Connected Grafana to Prometheus as a data source
- Created a dashboard showing WorkTrack metrics
- Set up two alert rules: `WorkTrackDown` and `WorkTrackPodRestarting`
- Scaled WorkTrack to 0 to simulate a service outage
- Watched the alert go from green → yellow (Pending) → red (Firing)
- Scaled WorkTrack back to 2 and watched the alert resolve to green

**What Prometheus does:**
Prometheus is a monitoring tool that regularly visits your application's `/metrics` endpoint and stores the numbers it finds. This is called scraping. It runs on a schedule (every 15 seconds in our setup).

**What Grafana does:**
Grafana connects to Prometheus and turns the stored numbers into visual dashboards and graphs. It does not collect metrics itself — it only displays what Prometheus has collected.

**What an alert rule does:**
You write a condition in PromQL (Prometheus query language). When that condition is true for a set period of time, Prometheus changes the alert state from green (Inactive) → yellow (Pending) → red (Firing).

**What `for: 1m` means in an alert rule:**
The condition must be continuously true for 1 minute before the alert fires. This prevents false alarms from brief blips.

**Why `absent()` did not work for the alert:**
`absent()` fires when a metric completely disappears. When WorkTrack goes down, the target still exists in Prometheus — it just shows `up=0`. So `absent()` never triggered. The fix was to use `up{job="worktrack"} == 0` which checks the value directly.

**Commands I ran:**
```bash
# Create monitoring namespace
kubectl create namespace monitoring

# Add Helm repos (Helm itself worked, only downloads timed out)
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

# Apply Prometheus manifests
kubectl apply -f monitoring/prometheus/

# Apply Grafana manifests
kubectl apply -f monitoring/grafana/

# Check monitoring pods
kubectl get pods -n monitoring

# Open Prometheus in browser
minikube service prometheus -n monitoring

# Open Grafana in browser
minikube service grafana -n monitoring

# Reload Prometheus config without restarting
kubectl exec -n monitoring deployment/prometheus -- \
  wget -qO- --post-data='' http://localhost:9090/-/reload

# Scale WorkTrack to 0 to simulate outage
kubectl scale deployment worktrack --replicas=0 -n devnexus-dev

# Scale back to 2 to restore service
kubectl scale deployment worktrack --replicas=2 -n devnexus-dev
```

**Grafana setup steps:**
1. Login: `admin` / `devnexus123`
2. Connections → Data sources → Add data source → Prometheus
3. URL: `http://prometheus.monitoring.svc.cluster.local:9090`
4. Save & test → "Successfully queried the Prometheus API"
5. Dashboards → New → Add visualization → select Prometheus
6. Switch to Code mode, type query, change visualization type on right panel
7. Save dashboard as "DevNexus — WorkTrack Overview"

**Troubleshooting I did:**
| Problem | What I saw | Root cause | Fix |
|---|---|---|---|
| Helm install timed out | `context deadline exceeded` | WSL2 cannot reach GitHub release asset downloads | Wrote raw Kubernetes manifests instead |
| `WorkTrackDown` alert never fired | Alert stayed green even with 0 pods | `absent()` only fires when metric disappears, not when value is 0 | Changed to `up{job="worktrack"} == 0` |

---

### Milestone 6 — First Incident

**What I did:**
- Acknowledged a P1 incident — WorkTrack portal down
- Followed the incident response runbook step by step
- Ran kubectl commands to find the failing pod
- Read the Events section to find the root cause
- Rolled back the deployment
- Verified recovery
- Wrote a postmortem

**The incident response runbook steps:**
1. Acknowledge — post in #incidents with time, service, symptom, your name, severity
2. Assess — answer: is it fully down or degraded? when did it start? what changed recently?
3. Diagnose — run kubectl commands to find the broken pod and read its events
4. Remediate — apply the fix
5. Verify — confirm pods are running, service is healthy, alert resolved
6. Document — write incident log entry and postmortem

**Commands I ran (in order during the incident):**
```bash
# Step 1 — See what is broken
kubectl get pods -n devnexus-dev
# Saw: one pod in ErrImageNeverPull state

# Step 2 — Get details on the failing pod
kubectl describe pod <pod-name> -n devnexus-dev
# Saw: Reason: ErrImageNeverPull

# Step 3 — Read the events to find root cause
kubectl get events -n devnexus-dev --sort-by='.lastTimestamp'
# Saw: Container image "worktrack:bad-config" is not present

# Step 4 — Roll back to last working version
kubectl rollout undo deployment/worktrack -n devnexus-dev

# Step 5 — Verify recovery
kubectl get pods -n devnexus-dev
# Saw: 2/2 Running, 0 restarts
```

**What I learned about reading kubectl describe output:**
The most useful section is at the bottom — `Events`. It shows a timeline of what Kubernetes tried to do and what failed. Always scroll to the bottom of `kubectl describe` output first.

**Troubleshooting I did:**
| Problem | What I saw | Root cause | Fix |
|---|---|---|---|
| `WorkTrackDown` alert did not fire | Alert stayed green during incident | Recovery happened faster than the `for: 1m` threshold | No fix needed — alert would fire in a longer real outage. Consider reducing to 30s in Phase 2 |

---

### Key Concepts From Session 1

**Namespace** — A way to group and isolate Kubernetes resources. Like a folder inside the cluster. We use `devnexus-dev` for the app and `monitoring` for Prometheus and Grafana.

**Pod** — The smallest unit in Kubernetes. One or more containers running together. Pods are temporary — they get created and destroyed regularly.

**Deployment** — Tells Kubernetes how many pods to run, what image to use, and what to do if a pod crashes. It is the controller that keeps your app running.

**Service** — Gives pods a stable network address. Without a service, you cannot reach pods because their IPs change every time they restart.

**ClusterIP** — A service type only reachable inside the cluster. Other pods can use it but you cannot access it from your browser.

**NodePort** — A service type that exposes a port on the Minikube node. You can access it from outside the cluster using `minikube service`.

**Rolling update** — Kubernetes updates pods one at a time. New pods must be healthy before old ones are removed. If new pods fail, the rollout stops and old pods keep serving traffic.

**`docker exec`** — Run a command inside a running Docker container without getting a full shell. Used to read files, install packages, or run one-off commands.

**`kubectl exec`** — Same concept but for Kubernetes pods. Used to run commands inside a running pod for debugging or testing.

---

### Questions I Had During Session 1 (and answers)

**Q: Why does the terminal get stuck after `minikube service`?**  
A: It is not stuck. The terminal is running a tunnel that connects your Windows browser to the Minikube cluster inside WSL2. It must stay open. Open a second terminal for all other commands.

**Q: If we have many deployments, how do we find which one is broken?**  
A: `kubectl get pods -n <namespace>` shows all pods. The pod name starts with the deployment name. Find the pod with a bad status, read its name to identify the deployment, then run `kubectl describe pod` on it.

**Q: Why do we tag images with the Git commit SHA?**  
A: So you always know exactly what code is running. If you use `latest` and something breaks, you cannot tell which version caused it. With a commit SHA tag you can trace exactly what changed.

---

## Session 2 — 2026-12-06

### What I completed
- Created three namespaces: `devnexus-dev`, `devnexus-staging`, `devnexus-prod`
- Built a Helm chart for WorkTrack with one set of templates and three separate values files
- Deployed WorkTrack to all three environments from the same chart
- Verified replica counts: dev=2, staging=4, prod=8

**Values that vary per environment:**
| Value | Why it changes |
|---|---|
| `replicas` | Dev needs fewer pods, prod needs more for availability |
| `image.tag` | Each environment runs a different version of the app |
| `resources.cpu` and `resources.memory` | Dev gets less, prod gets more |
| `service.nodePort` | All three run in the same cluster — ports cannot conflict |

**Values shared across all environments (in values.yaml):**
- `containerPort` — the app always runs on port 5000
- Probe paths and timings — same app, same health endpoint everywhere

### Commands I learned
```bash
# Render the final manifest without deploying — useful to verify before applying
helm template <release-name> <chart-path> -f <values-file> -n <namespace>

# Deploy a Helm chart for the first time
helm install <release-name> <chart-path> -f <values-file> -n <namespace>

# Update an existing Helm release with new values or template changes
helm upgrade <release-name> <chart-path> -f <values-file> -n <namespace>

# List all Helm releases across all namespaces
helm list -A
```

### Troubleshooting I did
| Problem | What I saw | Root cause | Fix |
|---|---|---|---|
| Helm install failed on devnexus-dev | `invalid ownership metadata` error | WorkTrack was deployed with `kubectl apply` in Phase 1 — Helm has no ownership of those resources | Deleted the existing deployment and service, let Helm create them fresh |
| Pods stuck in ErrImageNeverPull after Helm deploy | Pods not starting | `values.yaml` had `worktrack-dev` as image tag — that image was never built or loaded into Minikube | Changed image tag in values files to `worktrack:1.0.0` which already exists in Minikube |

### Key concepts I understood

**Helm ownership** — Helm tracks every resource it creates using labels and annotations. If a resource was created outside of Helm (e.g. with `kubectl apply`), Helm will refuse to manage it. You either delete and recreate it through Helm, or manually add the ownership labels.

**Configuration drift** — This is the real problem Helm solves, not just saving time. With raw manifests per environment, any change you make needs to be applied to every environment's files separately. Someone always misses one. Over time dev, staging, and prod end up with slightly different configs. Bugs appear only in prod because the environments are no longer identical. With Helm, the template is the single source of truth — environments can only differ in what you explicitly put in the values files.

**`{{ .Release.Namespace }}`** — A built-in Helm variable that picks up the namespace passed at deploy time via the `-n` flag. This is how the same template deploys to three different namespaces without changing any files.

### Questions for next session
- How do we wire Jenkins to deploy to dev automatically on every build?
- How does promotion from dev → staging → prod work in the pipeline?
- When do we introduce Terraform and what problem will it solve for us?
