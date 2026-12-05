#!/bin/bash
# DevNexus Technologies — Local Environment Startup Script
# Run this every time you start a new session in WSL2
# Usage: bash /mnt/c/Users/mohan/GitHub/devops-lab/company-simulation/automation/startup.sh

set -e

REPO="/mnt/c/Users/mohan/GitHub/devops-lab"
JENKINSFILE="$REPO/company-simulation/cicd/worktrack/Jenkinsfile"

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║   DevNexus Technologies — Startup Script     ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

# ── Step 1: Start Minikube ────────────────────────────────────────────────────
echo "▶ Starting Minikube..."
minikube status &>/dev/null && echo "  ✅ Minikube already running" || {
    minikube start --driver=docker --cpus=2 --memory=4096
    echo "  ✅ Minikube started"
}

# ── Step 2: Fix Minikube context ──────────────────────────────────────────────
echo "▶ Updating Minikube kubectl context..."
minikube update-context &>/dev/null
echo "  ✅ Context updated"

# ── Step 3: Start SSH server ──────────────────────────────────────────────────
echo "▶ Starting SSH server..."
sudo service ssh start &>/dev/null || sudo service ssh restart &>/dev/null
echo "  ✅ SSH server running"

# ── Step 4: Start Jenkins ─────────────────────────────────────────────────────
echo "▶ Starting Jenkins container..."
docker start jenkins &>/dev/null && echo "  ✅ Jenkins started" || echo "  ⚠️  Jenkins container not found — run setup again"

# ── Step 5: Get current WSL2 IP ───────────────────────────────────────────────
echo "▶ Detecting WSL2 IP address..."
WSL2_IP=$(ip addr show eth0 | grep 'inet ' | awk '{print $2}' | cut -d/ -f1)
echo "  ✅ WSL2 IP: $WSL2_IP"

# ── Step 6: Update Jenkinsfile with new IP ────────────────────────────────────
echo "▶ Updating Jenkinsfile with current WSL2 IP..."
OLD_IP=$(grep 'WSL2_HOST' "$JENKINSFILE" | grep -oP '"\K[^"]+(?=")')
if [ "$OLD_IP" != "$WSL2_IP" ]; then
    sed -i "s|WSL2_HOST.*=.*\".*\"|WSL2_HOST    = \"$WSL2_IP\"|g" "$JENKINSFILE"
    cd "$REPO"
    git add company-simulation/cicd/worktrack/Jenkinsfile
    git commit -m "fix: update WSL2_HOST IP to $WSL2_IP for new session"
    git push origin main
    echo "  ✅ Jenkinsfile updated and pushed ($OLD_IP → $WSL2_IP)"
else
    echo "  ✅ IP unchanged ($WSL2_IP) — no update needed"
fi

# ── Step 7: Update authorized_keys with Jenkins SSH key ──────────────────────
echo "▶ Verifying SSH authorized_keys..."
JENKINS_PUBKEY=$(docker exec --user jenkins jenkins cat /var/jenkins_home/.ssh/id_rsa.pub 2>/dev/null)
if [ -n "$JENKINS_PUBKEY" ]; then
    echo "$JENKINS_PUBKEY" > ~/.ssh/authorized_keys
    chmod 600 ~/.ssh/authorized_keys
    echo "  ✅ authorized_keys updated"
else
    echo "  ⚠️  Could not read Jenkins SSH key — check Jenkins container"
fi

# ── Step 8: Verify cluster ────────────────────────────────────────────────────
echo "▶ Verifying Kubernetes cluster..."
kubectl get nodes --no-headers 2>/dev/null | grep -q Ready && echo "  ✅ Cluster healthy" || echo "  ❌ Cluster not ready — check minikube status"

# ── Step 9: Verify pods ───────────────────────────────────────────────────────
echo "▶ Checking DevNexus pods..."
echo ""
kubectl get pods -n devnexus-dev 2>/dev/null || echo "  ⚠️  No pods in devnexus-dev"
echo ""
kubectl get pods -n monitoring 2>/dev/null || echo "  ⚠️  No pods in monitoring"
echo ""

# ── Step 10: Open browser tunnels ─────────────────────────────────────────────
echo "╔══════════════════════════════════════════════════════════╗"
echo "║   Startup complete. Run these in separate terminals:     ║"
echo "║                                                          ║"
echo "║   WorkTrack Portal:                                      ║"
echo "║   minikube service worktrack -n devnexus-dev             ║"
echo "║                                                          ║"
echo "║   Prometheus:                                            ║"
echo "║   minikube service prometheus -n monitoring              ║"
echo "║                                                          ║"
echo "║   Grafana (admin / devnexus123):                         ║"
echo "║   minikube service grafana -n monitoring                 ║"
echo "║                                                          ║"
echo "║   Jenkins:                                               ║"
echo "║   http://localhost:8080                                  ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
