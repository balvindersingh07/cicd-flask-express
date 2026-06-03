# Express Frontend

Express server that serves a small web UI and proxies data from the Flask backend. Runs on **port 3000**.

## Endpoints

| Method | Path        | Description                                   |
| ------ | ----------- | --------------------------------------------- |
| GET    | `/`         | Web UI (static page)                          |
| GET    | `/health`   | Health check (used by CI/pm2)                 |
| GET    | `/api/data` | Server-side proxy to Flask `GET /api/data`    |

## Run locally

```bash
npm install
npm start
# -> http://localhost:3000
```

Set `BACKEND_URL` to point at the Flask backend (defaults to `http://localhost:5000`).

## Run tests

```bash
npm test
```

## Run in production (pm2)

```bash
pm2 start ecosystem.config.js
pm2 save
```

CI/CD is handled by the `Jenkinsfile` in this repo (Checkout → Install → Test → Deploy → Health Check).
