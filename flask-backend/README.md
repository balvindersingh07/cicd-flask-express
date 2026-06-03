# Flask Backend

Simple REST API used as the backend service. Runs on **port 5000**.

## Endpoints

| Method | Path        | Description                       |
| ------ | ----------- | --------------------------------- |
| GET    | `/`         | Service info                      |
| GET    | `/health`   | Health check (used by CI/pm2)     |
| GET    | `/api/data` | Sample JSON consumed by frontend  |

## Run locally

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python app.py
# -> http://localhost:5000
```

## Run tests

```bash
source venv/bin/activate
pytest -v
```

## Run in production (pm2)

```bash
pm2 start ecosystem.config.js
pm2 save
```

CI/CD is handled by the `Jenkinsfile` in this repo (Checkout → Install → Test → Deploy → Health Check).
