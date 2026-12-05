# Postmortem — WorkTrack Bad Image Tag Deployment

> Blameless postmortem. Focus is on systems and processes, not individuals.

---

## Incident Summary

| Field              | Detail                                              |
|--------------------|-----------------------------------------------------|
| **Date**           | 2025-12-05                                          |
| **Severity**       | P1                                                  |
| **Service**        | WorkTrack                                           |
| **Duration**       | 02:14 UTC — 02:21 UTC (approx. 7 minutes)           |
| **Reported By**    | Prometheus Alert — WorkTrackDown                    |
| **Resolved By**    | Mohan (DevOps Engineer)                             |
| **Customer Impact**| DevNexus Engineering Portal unreachable for clients |

---

## Timeline

| Time (UTC) | Event                                                              |
|------------|--------------------------------------------------------------------|
| 02:14      | Deployment updated with non-existent image tag `worktrack:bad-config` |
| 02:14      | New pod enters `ErrImageNeverPull` state                           |
| 02:14      | Prometheus detects WorkTrack target as DOWN                        |
| 02:14      | Incident acknowledged by Mohan                                     |
| 02:15      | `kubectl get pods` run — failing pod identified                    |
| 02:16      | `kubectl describe pod` run — ErrImageNeverPull confirmed           |
| 02:17      | `kubectl get events` run — bad image tag `worktrack:bad-config` identified |
| 02:18      | Root cause confirmed — non-existent image tag deployed             |
| 02:19      | `kubectl rollout undo deployment/worktrack` executed               |
| 02:20      | Pods recovered — 2/2 Running                                       |
| 02:21      | Prometheus target back to UP — incident closed                     |

---

## Root Cause

The WorkTrack deployment was updated to use image tag `worktrack:bad-config` which does not exist in the Minikube image store. Because the deployment uses `imagePullPolicy: Never`, Kubernetes could not fall back to pulling from a registry — it failed immediately with `ErrImageNeverPull`.

The old pods remained running during the rolling update (Kubernetes rolling update safety), so the service was partially degraded rather than completely down. One new pod was stuck, one old pod was still serving traffic.

---

## Contributing Factors

- No deployment gate to verify the image tag exists in the registry before deploying
- No automated rollback triggered — rollback was performed manually
- The `for: 1m` alert threshold meant the alert did not fire because recovery happened within 1 minute

---

## What Went Well

- Rolling update safety kept one old pod running — partial service availability maintained
- Engineer followed the runbook correctly: get pods → describe pod → get events → rollback
- Root cause identified within 4 minutes of incident start
- `kubectl rollout undo` immediately resolved the issue

---

## What Went Wrong

- A non-existent image tag was deployed — no pre-deploy validation caught this
- No automated rollback — required manual intervention
- Alert did not fire because recovery was faster than the `for: 1m` threshold

---

## Action Items

| Action                                                          | Owner  | Due Date   | Status |
|-----------------------------------------------------------------|--------|------------|--------|
| Add image existence check to Jenkins pipeline before deploy     | Mohan  | Phase 2    | Open   |
| Implement automated rollback on failed rollout in Jenkinsfile   | Mohan  | Phase 2    | Open   |
| Reduce `WorkTrackDown` alert `for` threshold from 1m to 30s    | Mohan  | Next sprint| Open   |

---

## Lessons Learned

Always validate that a Docker image tag exists in the target registry before updating a Kubernetes deployment. A one-line check in the pipeline would have caught this before it reached the cluster.
