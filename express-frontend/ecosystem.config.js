// pm2 process definition for the Express frontend.
// Start with:  pm2 start ecosystem.config.js
module.exports = {
  apps: [
    {
      name: "express-frontend",
      script: "server.js",
      cwd: __dirname,
      env: {
        PORT: "3000",
        BACKEND_URL: "http://localhost:5000",
      },
      autorestart: true,
      max_restarts: 10,
    },
  ],
};
