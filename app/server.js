const express = require("express");
const mysql = require("mysql2/promise");
const os = require("os");

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 3000;

// Lazy connection pool — created once, reused across requests.
let pool;
function getPool() {
  if (!pool) {
    pool = mysql.createPool({
      host: process.env.DB_HOST,
      port: process.env.DB_PORT || 3306,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      database: process.env.DB_NAME,
      waitForConnections: true,
      connectionLimit: 10,
      connectTimeout: 5000,
    });
  }
  return pool;
}

// --- Liveness/health endpoint used by the ALB target group ---
// Returns 200 quickly without hitting the DB so a transient DB blip does not
// cause the ALB to drain every instance at once.
app.get("/health", (_req, res) => {
  res.status(200).json({ status: "ok", host: os.hostname() });
});

// --- Readiness endpoint that actually verifies the DB connection ---
app.get("/ready", async (_req, res) => {
  try {
    const conn = await getPool().getConnection();
    await conn.query("SELECT 1");
    conn.release();
    res.status(200).json({ status: "ready", db: "connected" });
  } catch (err) {
    res.status(503).json({ status: "not-ready", error: err.message });
  }
});

// --- Demo root: shows which instance served the request (proves load balancing) ---
app.get("/", async (_req, res) => {
  let dbTime = null;
  try {
    const [rows] = await getPool().query("SELECT NOW() AS now");
    dbTime = rows[0].now;
  } catch (err) {
    dbTime = `db error: ${err.message}`;
  }
  res.json({
    message: "Production app is running",
    servedBy: os.hostname(),
    dbTime,
    timestamp: new Date().toISOString(),
  });
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Listening on :${PORT}`);
});
