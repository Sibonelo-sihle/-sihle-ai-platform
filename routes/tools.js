import express from 'express';
import multer from 'multer';
import fs from 'fs';
import db from '../database/database.js';

const router = express.Router();
const upload = multer({ dest: 'uploads/' });

// Document Parsing Engine
router.post('/upload', upload.single('file'), (req, res) => {
    if (!req.file) return res.status(400).json({ error: 'No file uploaded.' });

    try {
        const filePath = req.file.path;
        const fileContent = fs.readFileSync(filePath, 'utf-8');
        
        // Clean up scratch file
        fs.unlinkSync(filePath);

        // Package structural contextual parsing format
        res.json({ 
            filename: req.file.originalname,
            extractedText: fileContent.slice(0, 4000)
        });
    } catch (err) {
        res.status(500).json({ error: 'Failed to process plain text ingestion.' });
    }
});

// Trading Metrics Ingestion
router.post('/trades', (req, res) => {
    const { asset, type, risk_reward, notes } = req.body;
    db.run("INSERT INTO trades (asset, type, risk_reward, notes) VALUES (?, ?, ?, ?)", 
        [asset, type, risk_reward, notes], function(err) {
            if (err) return res.status(500).json({ error: err.message });
            res.json({ id: this.lastID, status: 'logged' });
    });
});

router.get('/trades', (req, res) => {
    db.all("SELECT * FROM trades ORDER BY timestamp DESC", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

// Logistics Analytics Engine
router.post('/logistics', (req, res) => {
    const { route, fuel_cost, efficiency, notes } = req.body;
    db.run("INSERT INTO logistics (route, fuel_cost, efficiency, notes) VALUES (?, ?, ?, ?)", 
        [route, fuel_cost, efficiency, notes], function(err) {
            if (err) return res.status(500).json({ error: err.message });
            res.json({ id: this.lastID, status: 'logged' });
    });
});

router.get('/logistics', (req, res) => {
    db.all("SELECT * FROM logistics ORDER BY timestamp DESC", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

export default router;
