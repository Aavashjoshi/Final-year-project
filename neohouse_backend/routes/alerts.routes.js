import express from "express";
import nodemailer from "nodemailer";

const router = express.Router();

router.post("/smoke", async (req, res) => {
  try {
    const { to, userName, statusText } = req.body;

    if (!to) {
      return res.status(400).json({ status: "error", message: "Missing email (to)" });
    }

    const transporter = nodemailer.createTransport({
      service: "gmail",
      auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_APP_PASS,
      },
    });

    const subject = "🚨 NeoHouse Alert: Smoke Detected!";
    const text =
      `Hello ${userName || "User"},\n\n` +
      `🚨 Smoke is detected in your house.\n` +
      `Status: ${statusText || "Smoke Detected"}\n\n` +
      `Please check immediately.\n\n` +
      `— NeoHouse IoT`;

    await transporter.sendMail({
      from: `"NeoHouse IoT" <${process.env.EMAIL_USER}>`,
      to,
      subject,
      text,
    });

    return res.json({ status: "ok", message: "Email sent" });
  } catch (err) {
    console.log("❌ Smoke email error:", err.message);
    return res.status(500).json({ status: "error", message: err.message });
  }
});

export default router;
