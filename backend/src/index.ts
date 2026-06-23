import express, { Request, Response } from "express";
import { Pool } from "pg";

const app = express();
app.use(express.json());

const port = process.env.PORT ? parseInt(process.env.PORT, 10) : 3000;

const pool = new Pool({
  host: process.env.PGHOST || "postgres",
  port: process.env.PGPORT ? parseInt(process.env.PGPORT, 10) : 5432,
  user: process.env.PGUSER || "demo_user",
  password: process.env.PGPASSWORD || "demo_pass",
  database: process.env.PGDATABASE || "demo_db",
  max: 5,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 5000,
});

async function ensureSchema() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS visits (
      id SERIAL PRIMARY KEY,
      visited_at TIMESTAMPTZ NOT NULL DEFAULT now(),
      source TEXT
    );
  `);
}

// Root - basic identity check, useful to confirm APISIX -> service routing works
app.get("/", (_req: Request, res: Response) => {
  res.json({
    service: "k8s-demo-api",
    message: "Hello from inside the cluster!",
    hostname: process.env.HOSTNAME || "unknown",
    timestamp: new Date().toISOString(),
  });
});

// Liveness probe target
app.get("/healthz", (_req: Request, res: Response) => {
  res.status(200).json({ status: "ok" });
});

// Readiness probe target - actually checks DB connectivity
app.get("/readyz", async (_req: Request, res: Response) => {
  try {
    await pool.query("SELECT 1");
    res.status(200).json({ status: "ready", db: "connected" });
  } catch (err) {
    res.status(503).json({ status: "not_ready", db: "unreachable", error: String(err) });
  }
});

// Demonstrates a real DB write/read round trip
app.post("/visits", async (req: Request, res: Response) => {
  try {
    const source = req.body?.source || "unknown";
    const result = await pool.query(
      "INSERT INTO visits (source) VALUES ($1) RETURNING id, visited_at, source",
      [source]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: String(err) });
  }
});

app.get("/visits", async (_req: Request, res: Response) => {
  try {
    const result = await pool.query(
      "SELECT id, visited_at, source FROM visits ORDER BY id DESC LIMIT 20"
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: String(err) });
  }
});

async function start() {
  // Retry schema setup since Postgres pod may still be starting when we boot
  let attempts = 0;
  while (attempts < 10) {
    try {
      await ensureSchema();
      console.log("Database schema ready.");
      break;
    } catch (err) {
      attempts++;
      console.log(`DB not ready yet (attempt ${attempts}/10), retrying in 3s...`);
      await new Promise((r) => setTimeout(r, 3000));
    }
  }

  app.listen(port, () => {
    console.log(`k8s-demo-api listening on port ${port}`);
  });
}

start();
