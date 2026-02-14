// server.js (UPDATED) - NeoHouse Backend + ML Proxy Route + Smoke Email Alert
import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import axios from "axios";
import nodemailer from "nodemailer";

import connectDB from "./config/db.js";
import authRoutes from "./routes/auth.routes.js";
import alertsRoutes from "./routes/alerts.routes.js";


dotenv.config();

// ✅ Connect MongoDB
connectDB();

const app = express();
app.use(cors());
app.use(express.json());
app.use("/api/alerts", alertsRoutes);


// ✅ Ports
const PORT = process.env.PORT || 8000;

// ✅ ML Service URL
const ML_BASE_URL = process.env.ML_BASE_URL || "http://127.0.0.1:9000";

// ------------------------------------------------------
// ✅ BASIC ROUTES
// ------------------------------------------------------
app.get("/", (req, res) => {
  res.json({ status: "ok", message: "NeoHouse backend running" });
});

app.get("/health", (req, res) => {
  res.json({ ok: true, service: "neohouse-backend", port: PORT });
});

// ✅ Auth routes
app.use("/api/auth", authRoutes);

// ------------------------------------------------------
// ✅ EMAIL CONFIG (Nodemailer) - uses your existing .env keys
// EMAIL_USER=...
// EMAIL_APP_PASS=... (Gmail App Password)
// ------------------------------------------------------
const EMAIL_USER = process.env.EMAIL_USER || "";
const EMAIL_APP_PASS = process.env.EMAIL_APP_PASS || "";
const EMAIL_FROM_NAME = process.env.EMAIL_FROM_NAME || "NeoHouse IoT";

const mailEnabled = Boolean(EMAIL_USER && EMAIL_APP_PASS);

const transporter = mailEnabled
  ? nodemailer.createTransport({
      service: "gmail",
      auth: {
        user: EMAIL_USER,
        pass: EMAIL_APP_PASS,
      },
    })
  : null;

if (mailEnabled) {
  transporter
    .verify()
    .then(() => console.log("✅ Email service ready (Nodemailer/Gmail)"))
    .catch((err) => console.log("❌ Email service error:", err?.message || err));
} else {
  console.log("⚠️ Email not configured. Set EMAIL_USER and EMAIL_APP_PASS in .env");
}

// ------------------------------------------------------
// ✅ SMOKE ALERT EMAIL ROUTE
// Flutter calls:
// POST http://<PC_IP>:8000/api/alerts/smoke
// body: { to: "user@gmail.com", userName: "Aavash", statusText: "SMOKE DETECTED" }
// ------------------------------------------------------
app.post("/api/alerts/smoke", async (req, res) => {
  try {
    if (!mailEnabled) {
      return res.status(500).json({
        ok: false,
        message: "Email not configured. Set EMAIL_USER and EMAIL_APP_PASS in .env",
      });
    }

    const { to, userName, statusText } = req.body;

    if (!to) {
      return res.status(400).json({ ok: false, message: "Missing 'to' email" });
    }

    const subject = "🚨 NeoHouse Alert: Smoke Detected";
    const text =
      `Hello ${userName || "User"},\n\n` +
      "Smoke is detected in your house. Please check immediately.\n\n" +
      (statusText ? `Status: ${statusText}\n\n` : "") +
      "- NeoHouse IoT";

    await transporter.sendMail({
      from: `${EMAIL_FROM_NAME} <${EMAIL_USER}>`,
      to,
      subject,
      text,
    });

    return res.json({ ok: true, message: "Smoke alert email sent" });
  } catch (err) {
    console.error("❌ Smoke email error:", err?.message || err);
    return res.status(500).json({
      ok: false,
      message: "Failed to send smoke alert email",
      error: err?.message || String(err),
    });
  }
});

// ------------------------------------------------------
// ✅ ML Proxy Route (Node -> FastAPI)
// Flutter will call Node endpoint:
// POST http://<PC_IP>:8000/api/ml/predict/energy
// Node forwards to:
// POST http://127.0.0.1:9000/predict/energy
// ------------------------------------------------------
app.post("/api/ml/predict/energy", async (req, res) => {
  try {
    const payload = req.body;

    const mlRes = await axios.post(`${ML_BASE_URL}/predict/energy`, payload, {
      headers: { "Content-Type": "application/json" },
      timeout: 10000,
    });

    return res.status(200).json({
      status: "ok",
      source: "ml-service",
      prediction: mlRes.data.prediction,
    });
  } catch (err) {
    console.error("❌ ML error:", err?.response?.data || err.message);
    return res.status(500).json({
      status: "error",
      message: "ML prediction failed",
      details: err?.response?.data || err.message,
    });
  }
});

// ✅ Start server
app.listen(PORT, "0.0.0.0", () => {
  console.log(`✅ Server running on port ${PORT}`);
  console.log(`✅ Using ML service: ${ML_BASE_URL}`);
  console.log(`✅ Smoke email endpoint: /api/alerts/smoke`);
});

