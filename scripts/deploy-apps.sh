#!/usr/bin/env bash
# =============================================================================
# Manual (non-Jenkins) deploy helper for the SINGLE (mono) repo that contains
# both flask-backend/ and express-frontend/. Clones/updates the repo, installs
# dependencies, and (re)starts both apps under pm2. Useful for the first deploy
# or for testing before wiring up Jenkins.
#
# Usage:
#   REPO=https://github.com/<you>/<repo>.git bash deploy-apps.sh
# =============================================================================
set -euo pipefail

REPO="${REPO:?Set REPO to your mono-repo git URL}"
HOME_DIR="${HOME}"
APP_ROOT="${HOME_DIR}/app"

# ---- Clone or update the mono-repo ----
if [ -d "${APP_ROOT}/.git" ]; then
  echo ">>> Updating ${APP_ROOT}..."
  git -C "${APP_ROOT}" pull
else
  echo ">>> Cloning ${REPO}..."
  git clone "${REPO}" "${APP_ROOT}"
fi

# ---- Flask backend ----
cd "${APP_ROOT}/flask-backend"
python3 -m venv venv
. venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
deactivate
pm2 restart flask-backend || pm2 start ecosystem.config.js

# ---- Express frontend ----
cd "${APP_ROOT}/express-frontend"
npm install
pm2 restart express-frontend || pm2 start ecosystem.config.js

# ---- Persist pm2 across reboots ----
pm2 save
pm2 startup systemd -u "$(whoami)" --hp "${HOME_DIR}" | tail -1 || true

echo ""
echo ">>> Deployed. Status:"
pm2 status
echo ""
echo "Flask  -> http://localhost:5000/health"
echo "Express-> http://localhost:3000/health"
