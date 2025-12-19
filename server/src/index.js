import express from "express";
import cors from "cors";
import pg from "pg";

const app = express();
app.use(cors());
app.use(express.json());

const { Pool } = pg;

const pool = new Pool({
  connectionString: process.env.DATABASE_URL
});

app.get("/health", async (req, res) => {
  try {
    await pool.query("SELECT 1");
    res.json({ status: "ok", db: "connected" });
  } catch (err) {
    res.status(500).json({ status: "error", error: err.message });
  }
});

app.get("/tracks", async (req, res) => {
  try {
    const { rows } = await pool.query(
      "SELECT id, slug, title, level, description FROM tracks ORDER BY id"
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get("/tracks/:id", async (req, res) => {
  const trackId = Number(req.params.id);
  if (!Number.isFinite(trackId)) return res.status(400).json({ error: "Invalid track id" });

  try {
    const trackRes = await pool.query(
      "SELECT id, slug, title, level, description FROM tracks WHERE id=$1",
      [trackId]
    );
    if (trackRes.rowCount === 0) return res.status(404).json({ error: "Track not found" });

    const blocksRes = await pool.query(
      `SELECT id, code, title, description, position
       FROM blocks
       WHERE track_id=$1
       ORDER BY position ASC`,
      [trackId]
    );

    const blockIds = blocksRes.rows.map(b => b.id);
    let skillsByBlock = {};
    if (blockIds.length > 0) {
      const skillsRes = await pool.query(
        `SELECT id, block_id, code, title, description, position
         FROM skills
         WHERE block_id = ANY($1::int[])
         ORDER BY block_id ASC, position ASC`,
        [blockIds]
      );

      for (const s of skillsRes.rows) {
        (skillsByBlock[s.block_id] ??= []).push(s);
      }
    }

    const blocks = blocksRes.rows.map(b => ({
      ...b,
      skills: skillsByBlock[b.id] ?? []
    }));

    res.json({ ...trackRes.rows[0], blocks });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => {
  console.log(`API running on port ${PORT}`);
});