# Flask + Express on EC2 with Jenkins CI/CD

Deploy a **Flask backend** and an **Express frontend** on a single Amazon EC2
instance and automate deployments with a **Jenkins CI/CD pipeline** triggered by
GitHub webhooks.

This repository contains everything you need:

```
.
├── flask-backend/        # Python/Flask API (port 5000) + Jenkinsfile
├── express-frontend/     # Node/Express UI (port 3000) + Jenkinsfile
├── scripts/
│   ├── setup-ec2.sh      # one-shot EC2 bootstrap (Python, Node, Git, pm2, Jenkins)
│   └── deploy-apps.sh    # manual first-deploy helper
└── README.md             # this file
```

> Everything lives in **one GitHub repository (a monorepo)**. Each app keeps its
> own `Jenkinsfile`, `ecosystem.config.js`, and `README.md`, and Jenkins runs a
> separate job per app by pointing at that app's `Jenkinsfile` path.

---

## Architecture

```
                       ┌──────────────────────────────────────────────┐
                       │            GitHub (single mono-repo)           │
                       │   flask-backend/        express-frontend/      │
                       └───────────────────┬──────────────────────────-┘
                                           │  push (one webhook)
                                           ▼
        ┌──────────────────────────────────────────────────────────────────┐
        │                        Amazon EC2 (Ubuntu)                         │
        │                                                                    │
        │   ┌────────────────────────┐   triggers   ┌──────────────────┐     │
        │   │   Jenkins  :8080        │◀─────────────│  GitHub webhook  │     │
        │   │  - flask-backend job    │              └──────────────────┘     │
        │   │  - express-frontend job │                                       │
        │   └───────────┬─────────────┘                                       │
        │               │ pull → install → test → pm2 restart                 │
        │               ▼                                                      │
        │   ┌────────────────────┐        HTTP        ┌────────────────────┐  │
        │   │  Express  :3000     │ ─────────────────▶ │  Flask  :5000       │  │
        │   │  (frontend + proxy) │   /api/data        │  (backend API)      │  │
        │   └─────────┬───────────┘                    └────────────────────┘  │
        │             │ managed by pm2          managed by pm2                  │
        └─────────────┼──────────────────────────────────────────────────────┘
                      │
                      ▼
              Browser → http://<EC2_PUBLIC_IP>:3000
```

**Flow:** A user opens the Express UI on port 3000. The browser asks Express for
`/api/data`; Express calls the Flask backend on port 5000 server-side and returns
the JSON. Both processes are kept alive by **pm2**. On every `git push`, GitHub
fires a webhook to **Jenkins**, which pulls the latest code, installs
dependencies, runs tests, and restarts the app via pm2.

---

## Part 1 — Deploy Flask + Express on one EC2 instance

### 1. Provision the instance
- Launch an EC2 instance: **Ubuntu 22.04/24.04**, **t2.micro / t3.micro** (free tier).
- Create/download a key pair (`.pem`).
- **Security Group inbound rules:**

  | Port | Source      | Purpose            |
  | ---- | ----------- | ------------------ |
  | 22   | My IP       | SSH                |
  | 3000 | 0.0.0.0/0   | Express frontend   |
  | 5000 | 0.0.0.0/0   | Flask backend      |
  | 8080 | My IP       | Jenkins UI         |

### 2. SSH in and install dependencies
```bash
ssh -i your-key.pem ubuntu@<EC2_PUBLIC_IP>
# copy setup-ec2.sh up, or paste its contents, then:
bash setup-ec2.sh
```
This installs Python3, Node.js 20, Git, pm2, Java, and Jenkins.

### 3. Deploy the apps
```bash
REPO=https://github.com/<you>/<repo>.git bash deploy-apps.sh
```
Verify:
```bash
curl http://localhost:5000/health     # {"status":"ok",...}
curl http://localhost:3000/health     # {"status":"ok",...}
```
Open `http://<EC2_PUBLIC_IP>:3000` in a browser.

---

## Part 2 — Jenkins CI/CD pipeline

### 1. Finish Jenkins setup
- Browse to `http://<EC2_PUBLIC_IP>:8080`.
- Unlock with: `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`
- Install suggested plugins, then add: **Git**, **NodeJS**, **Pipeline**, **GitHub**.
- (NodeJS plugin) Manage Jenkins → Tools → add a NodeJS install if needed.

### 2. Create two Pipeline jobs (both point at the same repo)
For **each** app create one job:
1. New Item → **Pipeline** → name it (`flask-backend` / `express-frontend`).
2. Build Triggers → check **GitHub hook trigger for GITScm polling**.
3. Pipeline → Definition: **Pipeline script from SCM** → SCM **Git** →
   the **same** repo URL + credentials → **Script Path**:
   - `flask-backend/Jenkinsfile` for the Flask job
   - `express-frontend/Jenkinsfile` for the Express job
4. Save → **Build Now** to confirm the first run is green.

Each `Jenkinsfile` runs: **Checkout → Install Dependencies → Test → Deploy
(pm2 restart) → Health Check**.

### 3. GitHub webhook (auto-trigger on push)
In the GitHub repo: Settings → Webhooks → Add webhook:
- Payload URL: `http://<EC2_PUBLIC_IP>:8080/github-webhook/`
- Content type: `application/json`
- Event: **Just the push event**

One webhook is enough — both jobs watch the same repo, so a push triggers the
relevant pipeline(s) automatically.

### Optional enhancements (already wired or easy to add)
- **Testing stages**: included (`pytest` for Flask, `jest`/`supertest` for Express).
- **Environment variables / secrets**: store in Jenkins → *Manage Credentials*,
  then reference with `withCredentials([...])` or the `environment {}` block.

---

## Permissions note (Jenkins + pm2)
Jenkins runs as the `jenkins` user, while the apps are usually started under
`ubuntu`. To let the pipeline restart them, either:
- run the apps under the `jenkins` user (start them once via a Jenkins job), or
- give Jenkins a sudo rule for the pm2 restart command.
The provided Jenkinsfiles use `pm2 restart <app> || pm2 start ecosystem.config.js`
so the first run starts the app and later runs restart it.

---

## Submission checklist
- [ ] GitHub repo link (single repo with both apps)
- [ ] Screenshot: EC2 running + app reachable at `http://<IP>:3000`
- [ ] Screenshot: Jenkins successful builds for both pipelines
- [ ] Screenshot: GitHub webhook deliveries (200 OK)
- [ ] This README
