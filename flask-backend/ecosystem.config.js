// pm2 process definition for the Flask backend.
// pm2 launches gunicorn from inside the project virtualenv.
// Start with:  pm2 start ecosystem.config.js
module.exports = {
  apps: [
    {
      name: "flask-backend",
      script: "./venv/bin/gunicorn",
      args: "-w 2 -b 0.0.0.0:5000 app:app",
      interpreter: "none",
      cwd: __dirname,
      env: {
        PORT: "5000",
      },
      autorestart: true,
      max_restarts: 10,
    },
  ],
};
