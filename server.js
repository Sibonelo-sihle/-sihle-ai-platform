import express from "express";
import cors from "cors";
import path from "path";
import { fileURLToPath } from "url";
import fs from "fs";
import dotenv from "dotenv";

import aiRoutes from "./routes/ai.js";
import memoryRoutes from "./routes/memory.js";
import toolsRoutes from "./routes/tools.js";

dotenv.config();
const __dirname = path.dirname(fileURLToPath(import.meta.url));
const app = express();
const PORT = process.env.PORT || 3000;
const uploadsDir = path.join(__dirname, "uploads");
const staticDir = path.join(uploadsDir, "public");

app.use(cors());
app.use(express.json());
app.use(express.static(staticDir));

if (!fs.existsSync(uploadsDir)) fs.mkdirSync(uploadsDir, { recursive: true });

app.use("/api/ai", aiRoutes);
app.use("/api/memory", memoryRoutes);
app.use("/api/tools", toolsRoutes);

app.get("/dashboard", (req, res) => res.sendFile(path.join(staticDir, "dashboard.html")));
app.get("/", (req, res) => res.sendFile(path.join(staticDir, "index.html")));

app.listen(PORT, () => {
    console.log(` Sihle AI Operating System active on http://localhost:${PORT}`);
});
