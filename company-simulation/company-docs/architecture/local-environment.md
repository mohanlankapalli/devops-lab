# DevNexus Technologies — Local Development Environment

**Author:** DevOps Engineer  
**Completed:** Milestone 1 — Environment Setup  
**Purpose:** Documents the local engineering environment used for Phase 1 of the DevNexus simulation.

---

## Machine

| Attribute        | Detail                        |
|------------------|-------------------------------|
| OS               | Windows 11                    |
| Shell            | PowerShell + WSL2 Ubuntu      |
| WSL Version      | WSL2 (default)                |
| WSL Distribution | Ubuntu                        |

---

## Installed Tools

| Tool             | Version   | Location         |
|------------------|-----------|------------------|
| Docker Desktop   | 29.6.1    | Windows          |
| Docker Engine    | 29.2.1    | WSL2 (Minikube)  |
| Minikube         | v1.38.1   | WSL2             |
| kubectl          | v1.36.1   | Windows          |
| kubectl (WSL2)   | v1.35.1   | WSL2             |
| Kustomize        | v5.8.1    | Windows          |

---

## Kubernetes Cluster

| Attribute          | Detail                                      |
|--------------------|---------------------------------------------|
| Cluster            | Minikube (single-node)                      |
| Driver             | Docker                                      |
| Node               | minikube (control-plane)                    |
| Node Status        | Ready                                       |
| Kubernetes Version | v1.35.1                                     |
| Node IP            | 192.168.49.2                                |
| Container Runtime  | docker://29.2.1                             |
| OS Image           | Debian GNU/Linux 12 (bookworm)              |
| Kernel             | 6.6.114.1-microsoft-standard-WSL2          |

---

## Namespaces

| Namespace        | Purpose                                      |
|------------------|----------------------------------------------|
| `devnexus-dev`   | DevNexus development workloads               |
| `kube-system`    | Kubernetes system components                 |
| `kube-public`    | Public cluster information                   |
| `kube-node-lease`| Node heartbeat leases                        |

---

## Verification Checks Completed

| Check                                         | Result |
|-----------------------------------------------|--------|
| WSL2 running with Ubuntu distribution         | ✅ Pass |
| Docker Desktop running                        | ✅ Pass |
| `docker run hello-world` succeeds             | ✅ Pass |
| Minikube cluster running                      | ✅ Pass |
| kubectl connected to Minikube                 | ✅ Pass |
| Node status: Ready                            | ✅ Pass |
| `devnexus-dev` namespace created              | ✅ Pass |

---

## Notes

- Minikube is started inside WSL2. Always use `wsl` or work directly in the WSL2 terminal for Kubernetes commands.
- If Minikube shows `kubeconfig: Misconfigured` after a machine restart, run `minikube update-context` inside WSL2 to fix it.
- All kubectl commands for DevNexus workloads target the `devnexus-dev` namespace. Use `-n devnexus-dev` on every command or set it as the default context namespace.
