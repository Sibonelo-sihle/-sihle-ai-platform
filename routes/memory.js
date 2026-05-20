import express from "express";
import db from "../database/database.js";
const router = express.Router();

router.get("/", (req, res) => {
    db.all("SELECT * FROM memories ORDER BY created_at DESC", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

router.post("/", (req, res) => {
    const { type, content } = req.body;
    db.run("INSERT INTO memories (type, content) VALUES (?, ?)", [type, content], function(err) {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ id: this.lastID, type, content, status: "active" });
    });
});

router.delete("/:id", (req, res) => {
    db.run("DELETE FROM memories WHERE id = ?", [req.params.id], function(err) {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ deleted: this.changes });
    });
});

export default router;
