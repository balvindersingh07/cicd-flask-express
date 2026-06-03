const express = require("express");
const path = require("path");
const axios = require("axios");

const app = express();
const PORT = process.env.PORT || 3000;
// Where the Flask backend lives. Override with BACKEND_URL in production.
const BACKEND_URL = process.env.BACKEND_URL || "http://localhost:5000";

app.use(express.static(path.join(__dirname, "public")));

// Health check used by Jenkins and pm2.
app.get("/health", (req, res) => {
  res.status(200).json({ status: "ok", service: "express-frontend" });
});

// Proxy endpoint: the browser calls this, and we fetch from Flask server-side.
app.get("/api/data", async (req, res) => {
  try {
    const response = await axios.get(`${BACKEND_URL}/api/data`, {
      timeout: 5000,
    });
    res.json(response.data);
  } catch (err) {
    res
      .status(502)
      .json({ error: "Failed to reach backend", details: err.message });
  }
});

// Only listen when run directly (so tests can import the app).
if (require.main === module) {
  app.listen(PORT, "0.0.0.0", () => {
    console.log(`express-frontend listening on port ${PORT}`);
    console.log(`Proxying backend at ${BACKEND_URL}`);
  });
}

module.exports = app;
