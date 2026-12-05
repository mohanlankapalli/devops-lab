# My DevNexus Learning Journal

This is my personal record of everything I've done, learned, and troubleshot in the DevNexus simulation.

---

## Session 1 — 2025-12-05

### What I completed
- Phase 1 — All 6 milestones complete

### Milestones
| # | Milestone | What I did |
|---|---|---|
| 1 | Environment Setup | Verified WSL2, Docker Desktop, Minikube. Fixed stale kubeconfig with `minikube update-context`. Created `devnexus-dev` namespace |
| 2 | First Application | Built WorkTrack Flask app — Engineering Portal with dark UI. Containerized with multi-stage Dockerfile |
| 3 | Kubernetes Deployment | Deployed WorkTrack to Minikube with 2 replicas. Wrote Deployment and Service manifests. Simulated bad image tag and rolled back |
| 4 | CI/CD Pipeline | Set up Jenkins in Docker. Built 6-stage pipeline: Checkout → Build → Trivy Scan → Load into Minikube → Deploy → Smoke Test |
| 5 | Monitoring and Alerting | Deployed Prometheus and Grafana with raw manifests (Helm downloads timed out). Connected Grafana to Prometheus. Created dashboard. Triggered and resolved WorkTrackDown alert |
| 6 | First Incident | Responded to P1 incident — bad image tag deployed. Diagnosed with kubectl describe and get events. Fixed with rollout undo. Wrote postmortem |

---

### Commands I learned

#### Kubernetes
```bash
kubectl get pods -n <namespace>                          # list pods
kubectl get pods -n <namespace> -w                       # watch pods in real time
kubectl describe pod <pod-name> -n <namespace>           # detailed pod info + events
kubectl logs <pod-name> -n <namespace>                   # pod logs
kubectl logs <pod-name> -n <namespace> --previous        # logs from crashed pod
kubectl get events -n <namespace> --sort-by='.lastTimestamp'  # recent events
kubectl get svc -n <namespace>                           # list services
kubectl get deployments -n <namespace>                   # list deployments
kubectl set image deployment/<name> <container>=<image>  # update image
kubectl rollout undo deployment/<name> -n <namespace>    # rollback deployment
kubectl rollout status deployment/<name> -n <namespace>  # watch rollout progress
kubectl rollout restart deployment/<name> -n <namespace> # restart all pods
kubectl scale deployment <name> --replicas=0             # scale to zero (simulate outage)
kubectl exec <pod> -n <namespace> -- <command>           # run command inside pod
kubectl create namespace <name>                          # create namespace
kubectl apply -f <file>                                  # apply manifest
```

#### Docker
```bash
docker build -f <dockerfile> -t <image:tag> <context>   # build image
docker run -d --name <name> -p <host>:<container> <image> # run container
docker exec -it <container> bash                         # shell inside container
docker exec <container> <command>                        # run command in container
docker start <container>                                 # start stopped container
docker stop <container>                                  # stop container
docker ps                                                # list running containers
docker images                                            # list images
docker save <image> | docker load                        # save and load image
docker image prune -f                                    # remove dangling images
```

#### Minikube
```bash
minikube start --driver=docker --cpus=2 --memory=4096   # start cluster
minikube status                                          # check cluster status
minikube update-context                                  # fix stale kubeconfig
minikube image load <image:tag>                          # load image into Minikube
minikube image ls                                        # list images in Minikube
minikube service <name> -n <namespace>                   # open service in browser
minikube ip                                              # get Minikube node IP
```

---

### Troubleshooting I did

| Problem | Root Cause | Fix |
|---|---|---|
| `kubeconfig: Misconfigured` after restart | Minikube ports shifted | `minikube update-context` |
| `ErrImageNeverPull` | Image tag doesn't exist in Minikube | `minikube image load <image>` or `kubectl rollout undo` |
| Jenkins can't run Docker commands | Docker CLI not installed in Jenkins container | `docker exec --user root jenkins apt-get install docker.io` |
| Jenkins can't find minikube | Minikube profile lives in WSL2, not in Jenkins container | SSH from Jenkins to WSL2 host |
| Jenkins SSH asks for password | authorized_keys had broken multi-line key | Rewrote key as single line |
| Helm chart download timeout | WSL2 network can't reach GitHub release assets | Used raw Kubernetes manifests instead |
| Smoke test `wget: not found` | python:3.11-slim doesn't have wget | Used `python3 -c "import urllib.request..."` instead |
| Smoke test curl times out | ClusterIP not reachable from outside cluster | Used `kubectl exec` to run check inside pod |
| `WorkTrackDown` alert not firing | Used `absent()` — metric exists as 0, not absent | Changed to `up{job="worktrack"} == 0` |
| `&&` not working in PowerShell | PowerShell uses `;` not `&&` | Use `;` to chain commands |

---

### Key concepts I understood

**Rolling update** — Kubernetes creates new pods before killing old ones. If new pods fail, old pods keep running. Service stays up.

**ErrImageNeverPull** — Kubernetes tried to use an image that doesn't exist locally and `imagePullPolicy: Never` prevents pulling from registry.

**ClusterIP vs NodePort** — ClusterIP is only reachable inside the cluster. NodePort exposes a service on the node's IP for external access.

**Liveness vs Readiness probe** — Readiness controls traffic routing (is it ready?). Liveness controls pod restart (is it alive?).

**`for: 1m` in alert rules** — Alert must be true continuously for 1 minute before firing. Prevents flapping alerts.

**`kubectl exec`** — Runs a command inside a running container. Used for debugging and smoke tests.

**`docker exec`** — Same concept but for Docker containers directly.

---

### Errors I saw (with screenshots)

| Error | When | Resolution |
|---|---|---|
| `kubeconfig: Misconfigured` | Minikube restart | `minikube update-context` |
| `ErrImageNeverPull` | Bad image tag deployed | `kubectl rollout undo` |
| `exit code 127` in Jenkins | Missing tool in container | Install tool with `apt-get` |
| `Permission denied (publickey)` | SSH key broken across multiple lines | Rewrote authorized_keys as single line |
| `context deadline exceeded` | Helm download timeout | Used raw manifests |

---

## Session 2 — (next session)

### What I want to focus on
- Phase 2 kickoff
- Multi-environment setup (staging + prod namespaces)
- Helm charts for WorkTrack

### Questions I have
- 

### What I completed
- 

### Commands I learned
- 

### Troubleshooting I did
- 

---

## How to use this journal

After every session:
1. Add a new session block at the bottom
2. List every command you ran
3. List every error you hit and how you fixed it
4. Write down concepts that clicked
5. Write questions for next session

This becomes your personal DevOps reference — better than any tutorial because it's based on what you actually did.
