# DevNexus Technologies — Company Profile

## About the Company

**DevNexus Technologies** is a B2B SaaS company that builds a cloud-native project management and developer productivity platform called **NexusFlow**.

NexusFlow helps engineering teams track work, automate release workflows, and monitor application health from a single dashboard. It is sold to mid-size and enterprise technology companies on a subscription basis.

| Attribute          | Detail                                                   |
|--------------------|----------------------------------------------------------|
| Founded            | 2019                                                     |
| Headquarters       | Austin, Texas (remote-first)                             |
| Employees          | ~120 (40 in Engineering)                                 |
| Product            | NexusFlow — SaaS developer productivity platform         |
| Clients            | 80+ enterprise clients across North America and Europe   |
| Revenue Model      | Annual SaaS subscriptions + professional services        |
| Uptime Commitment  | 99.9% SLA for production environment                     |
| Cloud Provider     | AWS (primary), Azure (secondary for EU clients)          |

---

## Product: NexusFlow

NexusFlow is a web-based platform with three core modules:

| Module              | Description                                                              |
|---------------------|--------------------------------------------------------------------------|
| **WorkTrack**       | Sprint planning, ticket management, and backlog prioritization           |
| **ReleaseOps**      | Automated deployment tracking, change approvals, and release notes       |
| **PulseBoard**      | Real-time application health dashboard integrating with Prometheus/Grafana |

### Architecture Summary

NexusFlow is a microservices application. Each module runs as an independent service deployed on Kubernetes.

```
[ Browser / Client ]
        |
   [ API Gateway ]
        |
  ┌─────┴──────┬────────────┐
  |            |            |
[WorkTrack]  [ReleaseOps]  [PulseBoard]
  |            |            |
  └────────────┴────────────┘
              |
         [ PostgreSQL ]
         [ Redis Cache ]
```

In Phase 1, only the **WorkTrack** service is deployed. Additional services are introduced in later phases.

---

## Engineering Organization

### Reporting Structure

```
CTO — Priya Sharma
│
├── VP Engineering — James Okafor
│   ├── Platform Engineering Lead — Alex Chen
│   │   ├── Infrastructure Team (3 engineers)
│   │   └── Kubernetes / Containers Team (2 engineers)
│   │
│   ├── Application Engineering Lead — Sara Patel
│   │   ├── Backend Team (5 engineers)
│   │   └── Frontend Team (3 engineers)
│   │
│   ├── DevOps / CI/CD Lead — Ravi Nair
│   │   ├── Pipeline Engineering (2 engineers)      ← Your team
│   │   └── Release Management (1 engineer)
│   │
│   ├── DevSecOps Lead — Mei Zhang
│   │   ├── SAST / DAST (2 engineers)
│   │   └── Secrets & Policy (1 engineer)
│   │
│   └── Observability Lead — Tom Eriksson
│       ├── Monitoring (2 engineers)
│       └── Logging & Alerting (1 engineer)
│
└── Engineering Program Manager — Lena Brooks
```

### Your Role

**Your Title:** DevOps Engineer — Pipeline Engineering  
**Reports To:** Ravi Nair (DevOps / CI/CD Lead)  
**Team:** Pipeline Engineering  

You are responsible for:
- Maintaining and improving CI/CD pipelines
- Containerization and Kubernetes deployments
- Writing and updating runbooks
- Monitoring infrastructure and responding to alerts
- Coordinating with the Application and Platform teams on deployments

---

## Environments

| Environment | Purpose                              | Access              |
|-------------|--------------------------------------|---------------------|
| `dev`       | Active development and feature work  | All engineers       |
| `staging`   | Pre-production integration testing   | DevOps + QA + Leads |
| `prod`      | Live customer traffic                | DevOps + Leads only |

In Phase 1, only the `dev` environment is active. Staging and production are introduced in Phase 2.

---

## Communication and Incident Channels

| Channel                  | Purpose                                      |
|--------------------------|----------------------------------------------|
| `#devops-alerts`         | Automated monitoring alerts                  |
| `#incidents`             | Active incident coordination                 |
| `#deployments`           | Deployment notifications and approvals       |
| `#platform-engineering`  | Infrastructure and Kubernetes discussions    |
| `#engineering-general`   | Company-wide engineering announcements       |

---

## Key Contacts for Incidents

| Name         | Role                          | Responsibility                              |
|--------------|-------------------------------|---------------------------------------------|
| Ravi Nair    | DevOps Lead                   | Incident commander for infra/pipeline issues |
| Alex Chen    | Platform Engineering Lead     | Kubernetes and infrastructure escalations   |
| Sara Patel   | Application Engineering Lead  | Application-level bug escalations           |
| Mei Zhang    | DevSecOps Lead                | Security vulnerability escalations          |
| Tom Eriksson | Observability Lead            | Monitoring and alerting escalations         |
