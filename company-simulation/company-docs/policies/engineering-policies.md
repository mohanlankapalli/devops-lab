# DevNexus Technologies — Engineering Policies

## 1. Branching and Source Control

| Rule                                                                                   | Enforcement       |
|----------------------------------------------------------------------------------------|-------------------|
| All work is done on a feature or fix branch — never commit directly to `main`          | GitHub branch protection |
| Branch names follow the pattern: `feature/<ticket-id>-<description>`                   | Convention        |
| All merges to `main` require a Pull Request with at least one approval                 | GitHub branch protection |
| Merges to `main` require all CI pipeline checks to pass                                | GitHub Actions / Jenkins |
| Delete branches after merge                                                            | Convention        |

---

## 2. CI/CD Pipeline

| Rule                                                                                   | Enforcement       |
|----------------------------------------------------------------------------------------|-------------------|
| Every pipeline must include a Trivy container scan stage                               | Jenkinsfile template |
| Builds that produce HIGH or CRITICAL vulnerabilities must not deploy to staging or prod | Pipeline gate     |
| All Docker images must be tagged with a Git commit SHA — never use `latest` in prod    | Pipeline policy   |
| Deployments to `staging` require the `dev` pipeline to have passed                     | Manual gate (Phase 1) |
| Deployments to `prod` require a Change Request ticket and lead approval               | Manual gate (Phase 2+) |

---

## 3. Kubernetes and Container Standards

| Rule                                                                                   | Enforcement       |
|----------------------------------------------------------------------------------------|-------------------|
| All workloads must specify CPU and memory `requests` and `limits`                      | Manual review (Phase 1), OPA (Phase 3) |
| All workloads must have `readinessProbe` and `livenessProbe` configured                | Manual review     |
| No containers run as root unless explicitly justified and approved                     | Manual review (Phase 1), PSA (Phase 2) |
| All workloads must have at least 2 replicas in staging and production                  | Helm values       |
| Namespace isolation: dev, staging, and prod are separate namespaces                    | Kubernetes RBAC   |

---

## 4. Secrets Management

| Rule                                                                                   | Enforcement       |
|----------------------------------------------------------------------------------------|-------------------|
| No secrets, passwords, tokens, or API keys are committed to Git — ever                 | Pre-commit hooks (Phase 2) |
| All secrets are injected via environment variables or a secrets manager               | Convention (Phase 1) |
| Rotate all secrets every 90 days                                                       | Manual (Phase 1), automated (Phase 3) |

---

## 5. Incident Management

| Rule                                                                                   | Enforcement       |
|----------------------------------------------------------------------------------------|-------------------|
| All P1 and P2 incidents must be acknowledged within 15 minutes of alert firing        | On-call policy    |
| All incidents must be tracked in the incident log at `company-docs/runbooks/incident-log.md` | Manual     |
| All P1 incidents require a written postmortem within 48 hours of resolution           | Manual            |
| Postmortems are blameless — focus on systems and processes, not individuals            | Culture policy    |
| All runbooks must be tested at least once before being marked as production-ready      | Manual review     |

---

## 6. Documentation Standards

| Rule                                                                                   | Enforcement       |
|----------------------------------------------------------------------------------------|-------------------|
| Every service must have a README in its application directory                          | PR review         |
| Every infrastructure change must include an Architecture Decision Record (ADR) for significant decisions | Manual review |
| Runbooks must include: trigger, diagnosis steps, remediation steps, and verification  | Runbook template  |
| Documentation is kept in Markdown and committed alongside the code it describes       | Convention        |

---

## 7. Severity Levels

| Severity | Definition                                                              | Response Time   |
|----------|-------------------------------------------------------------------------|-----------------|
| **P1**   | Production is down or degraded for all customers                        | 15 minutes      |
| **P2**   | A critical feature is broken for a significant subset of customers      | 30 minutes      |
| **P3**   | A non-critical feature is broken or degraded; workaround exists         | 4 hours         |
| **P4**   | Minor issue, cosmetic, or low-impact; no customer impact                | Next sprint     |
