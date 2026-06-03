#!/usr/bin/env bash
# =============================================================================
# One-shot EC2 bootstrap for Ubuntu 22.04/24.04 (free-tier t2.micro/t3.micro).
# Installs: Python3 + venv, Node.js 20, Git, pm2, and Jenkins (+ Java).
# Run once on a fresh instance:  bash setup-ec2.sh
# =============================================================================
set -euo pipefail

echo ">>> Updating system packages..."
sudo apt-get update -y
sudo apt-get upgrade -y

echo ">>> Installing Python, Git, curl, and build tools..."
sudo apt-get install -y python3 python3-pip python3-venv git curl ca-certificates gnupg

echo ">>> Installing Node.js 20.x (NodeSource)..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

echo ">>> Installing pm2 globally..."
sudo npm install -g pm2

echo ">>> Installing Java (required by Jenkins)..."
sudo apt-get install -y fontconfig openjdk-17-jre

echo ">>> Installing Jenkins..."
sudo install -m 0755 -d /usr/share/keyrings
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key \
  | sudo tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
  | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt-get update -y
sudo apt-get install -y jenkins
sudo systemctl enable jenkins
sudo systemctl start jenkins

echo ">>> Allowing the 'jenkins' user to run pm2 (so the pipeline can deploy)..."
# Jenkins runs as its own user. Let it use pm2 from its own home.
sudo usermod -aG sudo jenkins || true

echo ""
echo "============================================================"
echo " Setup complete!"
echo " Versions:"
python3 --version
node --version
npm --version
pm2 --version || true
java -version 2>&1 | head -1
echo "------------------------------------------------------------"
echo " Jenkins initial admin password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword 2>/dev/null || \
  echo "  (not ready yet - wait ~30s then run: sudo cat /var/lib/jenkins/secrets/initialAdminPassword)"
echo "============================================================"
echo " Next: open http://<EC2_PUBLIC_IP>:8080 to finish Jenkins setup."
