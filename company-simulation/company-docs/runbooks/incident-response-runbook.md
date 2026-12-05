# Runbook: Incident Response — General Procedure

**Owner:** DevOps / CI-CD Team  
**Last Reviewed:** Phase 1  
**Applies To:** All production and staging incidents  

---

## When to Use This Runbook

Use this runbook whenever a monitoring alert fires, a customer reports an outage, or a team member identifies a service degradation.

---

## Step 1 — Acknowledge

1. Confirm you have received the alert (Prometheus Alertmanager, Grafana, or `#devops-alerts` Slack channel).
2. Post in `#incidents`:
   ```
   🚨 INCIDENT ACKNOWLEDGED
   Time: <HH:MM UTC>
   Service: <service name>
   Symptom: <what the alert says>
   Investigating: <your name>
   ```
3. Assign a severity level based on the Engineering Policies severity table.

---

## Step 2 — Assess

Answer these questions before taking any action:

| Question                                      | Where to look                          |
|-----------------------------------------------|----------------------------------------|
| Is the service completely down or degraded?   | Grafana dashboard, `kubectl get pods`  |
| When did the issue start?                     | Grafana time range, pod events         |
| What changed recently?                        | Last deployment, recent commits        |
| How many customers are affected?              | Application logs, error rate metric    |
| Is this a known issue?                        | `company-docs/runbooks/`               |

---

## Step 3 — Diagnose

Run through these checks in order:

### Pod Health
```bash
kubectl get pods -n devnexus-dev
kubectl describe pod <pod-name> -n devnexus-dev
kubectl logs <pod-name> -n devnexus-dev --previous
```

### Service Health
```bash
kubectl get svc -n devnexus-dev
kubectl get endpoints -n devnexus-dev
```

### Recent Events
```bash
kubectl get events -n devnexus-dev --sort-by='.lastTimestamp'
```

### Resource Usage
```bash
kubectl top pods -n devnexus-dev
kubectl top nodes
```

### Application Logs
```bash
kubectl logs <pod-name> -n devnexus-dev --tail=100
```

---

## Step 4 — Remediate

Apply the appropriate fix. Common scenarios are covered in separate runbooks:

| Scenario                        | Runbook                                        |
|---------------------------------|------------------------------------------------|
| Pod CrashLoopBackOff            | `runbooks/pod-crashloopbackoff.md`             |
| OOMKilled (Out of Memory)       | `runbooks/pod-oomkilled.md`                    |
| Failed deployment               | `runbooks/failed-deployment.md`                |
| High CPU / memory usage         | `runbooks/high-resource-usage.md`              |
| Application returning 5xx errors| `runbooks/application-5xx-errors.md`           |
| Jenkins pipeline failure        | `runbooks/pipeline-failure.md`                 |

If no specific runbook exists, document your diagnosis and steps as you go — this becomes the new runbook.

---

## Step 5 — Verify Recovery

Before closing the incident:

1. Confirm the alert has resolved in Grafana / Alertmanager.
2. Confirm pods are in `Running` state with 0 restarts.
3. Confirm the service is responding correctly.
4. Run a manual smoke test against the API endpoint.

Post in `#incidents`:
```
✅ INCIDENT RESOLVED
Time: <HH:MM UTC>
Duration: <X minutes>
Root Cause: <one-line summary>
Fix Applied: <one-line summary>
Postmortem: <yes/no — link when written>
```

---

## Step 6 — Document

1. Add an entry to `company-docs/runbooks/incident-log.md`.
2. For P1 and P2 incidents, write a full postmortem using the template at `company-docs/runbooks/postmortem-template.md`.
3. If a new failure mode was discovered, create a new runbook for it.

---

## Escalation Path

| Situation                                          | Escalate To             |
|----------------------------------------------------|-------------------------|
| Cannot identify root cause within 30 minutes      | Ravi Nair (DevOps Lead) |
| Application code bug suspected                     | Sara Patel (App Lead)   |
| Infrastructure / Kubernetes issue                  | Alex Chen (Platform Lead)|
| Security incident suspected                        | Mei Zhang (DevSecOps)   |
| Monitoring gaps (alert not firing when it should)  | Tom Eriksson (Observability Lead) |
