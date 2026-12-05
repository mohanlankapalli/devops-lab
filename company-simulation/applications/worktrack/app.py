from flask import Flask, render_template, jsonify
from datetime import datetime

app = Flask(__name__)

# Company data — in a real app this would come from a database
COMPANY = {
    "name": "DevNexus Technologies",
    "product": "NexusFlow",
    "your_role": "DevOps Engineer — Pipeline Engineering",
    "your_team": "Pipeline Engineering",
    "reports_to": "Ravi Nair (DevOps / CI/CD Lead)",
    "environment": "Phase 1 — Startup",
}

MILESTONES = [
    {"id": 1, "title": "Environment Setup",       "status": "complete"},
    {"id": 2, "title": "First Application",        "status": "complete"},
    {"id": 3, "title": "Kubernetes Deployment",    "status": "complete"},
    {"id": 4, "title": "CI/CD Pipeline",           "status": "complete"},
    {"id": 5, "title": "Monitoring and Alerting",  "status": "complete"},
    {"id": 6, "title": "First Incident",           "status": "complete"},
]

INCIDENTS = [
    # Format: id, date, severity, service, summary, status
    {"id": "INC-001", "date": "2025-12-05", "severity": "P1", "service": "worktrack",
     "summary": "Bad image tag deployed — ErrImageNeverPull", "status": "resolved"},
]

RUNBOOKS = [
    {"title": "Incident Response — General Procedure", "file": "incident-response-runbook.md"},
    {"title": "Postmortem Template",                   "file": "postmortem-template.md"},
]

TEAM = [
    {"name": "Priya Sharma",   "role": "CTO"},
    {"name": "James Okafor",   "role": "VP Engineering"},
    {"name": "Alex Chen",      "role": "Platform Engineering Lead"},
    {"name": "Sara Patel",     "role": "Application Engineering Lead"},
    {"name": "Ravi Nair",      "role": "DevOps / CI/CD Lead"},
    {"name": "Mei Zhang",      "role": "DevSecOps Lead"},
    {"name": "Tom Eriksson",   "role": "Observability Lead"},
    {"name": "Lena Brooks",    "role": "Engineering Program Manager"},
]


@app.route("/")
def dashboard():
    completed  = sum(1 for m in MILESTONES if m["status"] == "complete")
    in_progress = sum(1 for m in MILESTONES if m["status"] == "in-progress")
    total = len(MILESTONES)
    progress_pct = int((completed / total) * 100)
    return render_template(
        "dashboard.html",
        company=COMPANY,
        milestones=MILESTONES,
        incidents=INCIDENTS,
        runbooks=RUNBOOKS,
        team=TEAM,
        completed=completed,
        in_progress=in_progress,
        total=total,
        progress_pct=progress_pct,
        now=datetime.utcnow().strftime("%Y-%m-%d %H:%M UTC"),
    )


@app.route("/health")
def health():
    """Health check endpoint for Kubernetes liveness and readiness probes."""
    return jsonify({"status": "healthy", "service": "worktrack", "version": "1.0.0"}), 200


@app.route("/metrics")
def metrics():
    """Basic Prometheus-compatible metrics endpoint (Phase 5 will expand this)."""
    completed = sum(1 for m in MILESTONES if m["status"] == "complete")
    output = (
        "# HELP worktrack_milestones_completed Total completed milestones\n"
        "# TYPE worktrack_milestones_completed gauge\n"
        f"worktrack_milestones_completed {completed}\n"
        "# HELP worktrack_incidents_total Total incidents logged\n"
        "# TYPE worktrack_incidents_total gauge\n"
        f"worktrack_incidents_total {len(INCIDENTS)}\n"
    )
    return output, 200, {"Content-Type": "text/plain; charset=utf-8"}


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
