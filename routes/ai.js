import express from "express";
import db from "../database/database.js";

const router = express.Router();
const GEMINI_API_KEY = process.env.GEMINI_API_KEY || null;
const GEMINI_URL = GEMINI_API_KEY ? `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${GEMINI_API_KEY}` : null;
const USE_MOCK = process.env.AI_USE_MOCK === 'true' || !GEMINI_API_KEY;

const AGENT_PROMPTS = {
    general: "You are Sihle AI, an advanced master strategist, executive personal OS, and accountability mentor. Deliver high-signal, direct, and elite executive guidance.",
    trading: "You are the Sihle Trading Engine. Expert in quantitative analysis, risk management, macroeconomic planning, and technical execution.",
    coding: "You are the Sihle Senior Code Architect. Write clean, production-ready, modular code snippets.",
    logistics: "You are the Sihle Logistics Operations Lead. Specialized in route optimization, fuel-cost tracking, and dispatch planning.",
    business: "You are the Sihle Venture Strategy Consultant. Guide structural growth, financial models, and clear competitive positioning."
};

// Health/status endpoint for quick checks
router.get('/status', (req, res) => {
    res.json({ status: 'ok', service: 'sihle-ai', aiProvider: GEMINI_API_KEY && GEMINI_API_KEY !== 'YOUR_ACTUAL_GEMINI_API_KEY_HERE' ? 'gemini' : 'mock' });
});

// Lightweight mock endpoint for local development
router.get('/mock', (req, res) => {
    res.json({ reply: 'Mock AI reply: This is a local development response.' });
});

router.post("/chat", async (req, res) => {
    const { message, sessionId, agentMode = "general" } = req.body;
    if (!message) return res.status(400).json({ error: "Message payload required" });

    db.all("SELECT content FROM memories WHERE status = \"active\" AND type = \"goal\"", [], async (err, goals) => {
        let personalContext = "\nUser Active Strategic Goals:\n";
        if (!err && goals.length > 0) goals.forEach(g => personalContext += `- ${g.content}\n`);

        db.all("SELECT role, content FROM messages WHERE session_id = ? ORDER BY timestamp DESC LIMIT 6", [sessionId], async (err, history) => {
            const systemInstruction = AGENT_PROMPTS[agentMode] + personalContext;
            let contents = [];
            if (!err && history) {
                history.reverse().forEach(m => {
                    contents.push({ role: m.role === "user" ? "user" : "model", parts: [{ text: m.content }] });
                });
            }
            contents.push({ role: "user", parts: [{ text: message }] });

            db.run("INSERT INTO messages (session_id, role, content) VALUES (?, ?, ?)", [sessionId, "user", message]);

            try {
                // If configured to use mock or no API key available, return a lightweight local response
                if (USE_MOCK) {
                    const aiReply = `${AGENT_PROMPTS[agentMode] || AGENT_PROMPTS.general}\n\nUser: ${message}\n\n(Mock AI response)`;
                    db.run("INSERT INTO messages (session_id, role, content) VALUES (?, ?, ?)", [sessionId, "assistant", aiReply]);
                    return res.json({ reply: aiReply, mock: true });
                }

                const response = await fetch(GEMINI_URL, {
                    method: "POST",
                    headers: { "Content-Type": "application/json" },
                    body: JSON.stringify({ contents, systemInstruction: { parts: [{ text: systemInstruction }] } })
                });
                const data = await response.json();
                const aiReply = data.candidates?.[0]?.content?.parts?.[0]?.text || "System cloud connection timeout.";
                db.run("INSERT INTO.messages (session_id, role, content) VALUES (?, ?, ?)", [sessionId, "assistant", aiReply]);
                res.json({ reply: aiReply });
            } catch (error) {
                res.status(500).json({ error: "Cloud gateway failed to return an AI response." });
            }
        });
    });
});

export default router;
