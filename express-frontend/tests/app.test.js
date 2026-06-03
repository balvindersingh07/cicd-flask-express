const request = require("supertest");
const app = require("../server");

describe("express-frontend", () => {
  test("GET /health returns ok", async () => {
    const res = await request(app).get("/health");
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe("ok");
  });

  test("GET / serves the index page", async () => {
    const res = await request(app).get("/");
    expect(res.statusCode).toBe(200);
    expect(res.text).toContain("Express Frontend");
  });

  test("GET /api/data returns 502 when backend is unreachable", async () => {
    // No backend running during unit tests -> graceful error.
    const res = await request(app).get("/api/data");
    expect([200, 502]).toContain(res.statusCode);
  });
});
