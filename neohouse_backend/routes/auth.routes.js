import express from "express";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import crypto from "crypto";

import User from "../models/user.js";
import auth from "../middleware/auth.middleware.js";
import { sendOtpEmail } from "../utils/mailer.js";

const router = express.Router();

/* ---------------- Token ---------------- */
const signToken = (user) =>
  jwt.sign({ id: user._id, email: user.email }, process.env.JWT_SECRET, {
    expiresIn: "1d",
  });

/* ---------------- OTP helpers ---------------- */
const generateOtp = () => String(Math.floor(100000 + Math.random() * 900000)); // 6 digits
const hashOtp = (otp) => crypto.createHash("sha256").update(otp).digest("hex");

const OTP_EXP_MINUTES = 10; // signup OTP validity
const RESET_OTP_EXP_MINUTES = 5; // reset OTP validity
const RESEND_COOLDOWN_MS = 60 * 1000; // 60 seconds
const MAX_OTP_ATTEMPTS = 5;

/* =========================================================
   ✅ REGISTER (Send OTP)  + ✅ SAVE PHONE
   POST /api/auth/register
   body: { name, email, phone, password }
========================================================= */
router.post("/register", async (req, res) => {
  try {
    const { name, email, phone, password } = req.body;

    if (!name || !email || !phone || !password) {
      return res.status(400).json({ message: "All fields required" });
    }

    const emailLc = String(email).toLowerCase().trim();
    const phoneStr = String(phone).trim();

    // ✅ Phone validation (server-side)
    if (!/^\d{10}$/.test(phoneStr)) {
      return res.status(400).json({ message: "Phone must be 10 digits" });
    }
    if (!phoneStr.startsWith("9")) {
      return res.status(400).json({ message: "Phone must start with 9" });
    }

    // ✅ Check email exists
    const existsEmail = await User.findOne({ email: emailLc });

    // If already verified, block
    if (existsEmail && existsEmail.isVerified) {
      return res.status(409).json({ message: "Email already exists" });
    }

    // ✅ Check phone exists (only block if verified)
    const existsPhone = await User.findOne({ phone: phoneStr });
    if (
      existsPhone &&
      existsPhone.isVerified &&
      (!existsEmail || String(existsPhone._id) !== String(existsEmail._id))
    ) {
      return res.status(409).json({ message: "Phone already exists" });
    }

    const hashed = await bcrypt.hash(password, 10);

    // Create OTP
    const otp = generateOtp();
    const otpHash = hashOtp(otp);
    const otpExpiresAt = new Date(Date.now() + OTP_EXP_MINUTES * 60 * 1000);

    let user;

    if (!existsEmail) {
      user = await User.create({
        name,
        email: emailLc,
        phone: phoneStr, // ✅ saved
        password: hashed,

        isVerified: false,
        otpHash,
        otpExpiresAt,
        otpLastSentAt: new Date(),
        otpAttempts: 0,
      });
    } else {
      // Exists but not verified → update details + resend OTP
      existsEmail.name = name;
      existsEmail.phone = phoneStr; // ✅ saved/updated
      existsEmail.password = hashed; // optional
      existsEmail.isVerified = false;

      existsEmail.otpHash = otpHash;
      existsEmail.otpExpiresAt = otpExpiresAt;
      existsEmail.otpLastSentAt = new Date();
      existsEmail.otpAttempts = 0;

      user = await existsEmail.save();
    }

    // Send OTP email
    await sendOtpEmail(user.email, otp);

    return res.status(201).json({
      message: "OTP sent to email",
      email: user.email,
    });
  } catch (err) {
    console.error("REGISTER ERROR:", err.message);
    return res.status(500).json({ message: "Server error" });
  }
});

/* =========================================================
   ✅ VERIFY OTP (Signup)
========================================================= */
router.post("/verify-otp", async (req, res) => {
  try {
    const { email, otp } = req.body;

    if (!email || !otp)
      return res.status(400).json({ message: "Email and OTP required" });

    const emailLc = String(email).toLowerCase().trim();
    const user = await User.findOne({ email: emailLc });

    if (!user) return res.status(404).json({ message: "User not found" });
    if (user.isVerified) return res.json({ message: "Already verified" });

    if (!user.otpHash || !user.otpExpiresAt) {
      return res
        .status(400)
        .json({ message: "OTP not generated. Please resend." });
    }

    if (user.otpExpiresAt.getTime() < Date.now()) {
      return res.status(400).json({ message: "OTP expired. Please resend." });
    }

    // Limit attempts
    user.otpAttempts = (user.otpAttempts || 0) + 1;
    if (user.otpAttempts > MAX_OTP_ATTEMPTS) {
      await user.save();
      return res.status(429).json({ message: "Too many attempts. Resend OTP." });
    }

    const incomingHash = hashOtp(String(otp).trim());
    if (incomingHash !== user.otpHash) {
      await user.save();
      return res.status(400).json({ message: "Invalid OTP" });
    }

    // Verified
    user.isVerified = true;
    user.otpHash = null;
    user.otpExpiresAt = null;
    user.otpAttempts = 0;

    await user.save();
    return res.json({ message: "Email verified successfully" });
  } catch (err) {
    console.error("VERIFY OTP ERROR:", err.message);
    return res.status(500).json({ message: "Server error" });
  }
});

/* =========================================================
   ✅ RESEND OTP (Signup)
========================================================= */
router.post("/resend-otp", async (req, res) => {
  try {
    const { email } = req.body;

    if (!email) return res.status(400).json({ message: "Email required" });

    const emailLc = String(email).toLowerCase().trim();
    const user = await User.findOne({ email: emailLc });

    if (!user) return res.status(404).json({ message: "User not found" });
    if (user.isVerified)
      return res.status(400).json({ message: "Already verified" });

    // 60 sec cooldown
    if (
      user.otpLastSentAt &&
      Date.now() - user.otpLastSentAt.getTime() < RESEND_COOLDOWN_MS
    ) {
      return res
        .status(429)
        .json({ message: "Please wait 60 seconds before resending." });
    }

    const otp = generateOtp();
    user.otpHash = hashOtp(otp);
    user.otpExpiresAt = new Date(Date.now() + OTP_EXP_MINUTES * 60 * 1000);
    user.otpLastSentAt = new Date();
    user.otpAttempts = 0;

    await user.save();
    await sendOtpEmail(user.email, otp);

    return res.json({ message: "OTP resent to email" });
  } catch (err) {
    console.error("RESEND OTP ERROR:", err.message);
    return res.status(500).json({ message: "Server error" });
  }
});

/* =========================================================
   ✅ LOGIN (Only if verified) + return phone
========================================================= */
router.post("/login", async (req, res) => {
  try {
    const { email, password } = req.body;

    const emailLc = String(email || "").toLowerCase().trim();
    const user = await User.findOne({ email: emailLc });

    if (!user) return res.status(401).json({ message: "Invalid credentials" });

    const ok = await bcrypt.compare(password, user.password);
    if (!ok) return res.status(401).json({ message: "Invalid credentials" });

    if (!user.isVerified) {
      return res.status(403).json({ message: "Email not verified" });
    }

    const token = signToken(user);

    return res.json({
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        phone: user.phone, // ✅ added
      },
    });
  } catch (err) {
    console.error("LOGIN ERROR:", err.message);
    return res.status(500).json({ message: "Server error" });
  }
});

/* =========================================================
   ✅ CHECK TOKEN
========================================================= */
router.get("/me", auth, async (req, res) => {
  const user = await User.findById(req.user.id).select("-password");
  res.json({ user });
});

/* =========================================================
   ✅ FORGOT PASSWORD (Send Reset OTP)
   POST /api/auth/forgot-password
   body: { email }
========================================================= */
router.post("/forgot-password", async (req, res) => {
  try {
    const { email } = req.body;
    if (!email) return res.status(400).json({ message: "Email required" });

    const emailLc = String(email).toLowerCase().trim();
    const user = await User.findOne({ email: emailLc });

    if (!user) return res.status(404).json({ message: "User not found" });

    // 60 sec cooldown
    if (
      user.resetOtpLastSentAt &&
      Date.now() - user.resetOtpLastSentAt.getTime() < RESEND_COOLDOWN_MS
    ) {
      return res
        .status(429)
        .json({ message: "Please wait 60 seconds before resending." });
    }

    const otp = generateOtp();

    user.resetOtpHash = hashOtp(otp);
    user.resetOtpExpiresAt = new Date(
      Date.now() + RESET_OTP_EXP_MINUTES * 60 * 1000
    );
    user.resetOtpLastSentAt = new Date();
    user.resetOtpAttempts = 0;

    // ✅ FIX: avoid phone-required validation on old users
    await user.save({ validateBeforeSave: false });

    await sendOtpEmail(user.email, otp);

    return res.json({ message: "OTP sent for password reset", email: user.email });
  } catch (err) {
    console.error("FORGOT PASSWORD ERROR:", err.message);
    return res.status(500).json({ message: "Server error" });
  }
});

/* =========================================================
   ✅ RESEND RESET OTP
   POST /api/auth/resend-reset-otp
   body: { email }
========================================================= */
router.post("/resend-reset-otp", async (req, res) => {
  try {
    const { email } = req.body;
    if (!email) return res.status(400).json({ message: "Email required" });

    const emailLc = String(email).toLowerCase().trim();
    const user = await User.findOne({ email: emailLc });

    if (!user) return res.status(404).json({ message: "User not found" });

    // 60 sec cooldown
    if (
      user.resetOtpLastSentAt &&
      Date.now() - user.resetOtpLastSentAt.getTime() < RESEND_COOLDOWN_MS
    ) {
      return res
        .status(429)
        .json({ message: "Please wait 60 seconds before resending." });
    }

    const otp = generateOtp();

    user.resetOtpHash = hashOtp(otp);
    user.resetOtpExpiresAt = new Date(
      Date.now() + RESET_OTP_EXP_MINUTES * 60 * 1000
    );
    user.resetOtpLastSentAt = new Date();
    user.resetOtpAttempts = 0;

    // ✅ FIX
    await user.save({ validateBeforeSave: false });
    await sendOtpEmail(user.email, otp);

    return res.json({ message: "Reset OTP resent to email" });
  } catch (err) {
    console.error("RESEND RESET OTP ERROR:", err.message);
    return res.status(500).json({ message: "Server error" });
  }
});

/* =========================================================
   ✅ VERIFY RESET OTP
   POST /api/auth/verify-reset-otp
   body: { email, otp }
========================================================= */
router.post("/verify-reset-otp", async (req, res) => {
  try {
    const { email, otp } = req.body;

    if (!email || !otp)
      return res.status(400).json({ message: "Email and OTP required" });

    const emailLc = String(email).toLowerCase().trim();
    const user = await User.findOne({ email: emailLc });

    if (!user) return res.status(404).json({ message: "User not found" });

    if (!user.resetOtpHash || !user.resetOtpExpiresAt) {
      return res.status(400).json({ message: "OTP not requested" });
    }

    if (user.resetOtpExpiresAt.getTime() < Date.now()) {
      return res.status(400).json({ message: "OTP expired. Please resend." });
    }

    // Attempts limit
    user.resetOtpAttempts = (user.resetOtpAttempts || 0) + 1;
    if (user.resetOtpAttempts > MAX_OTP_ATTEMPTS) {
      // ✅ FIX
      await user.save({ validateBeforeSave: false });
      return res.status(429).json({ message: "Too many attempts. Resend OTP." });
    }

    const incomingHash = hashOtp(String(otp).trim());
    if (incomingHash !== user.resetOtpHash) {
      // ✅ FIX
      await user.save({ validateBeforeSave: false });
      return res.status(400).json({ message: "Invalid OTP" });
    }

    user.resetOtpAttempts = 0;
    // ✅ FIX
    await user.save({ validateBeforeSave: false });

    return res.json({ message: "Reset OTP verified" });
  } catch (err) {
    console.error("VERIFY RESET OTP ERROR:", err.message);
    return res.status(500).json({ message: "Server error" });
  }
});

/* =========================================================
   ✅ RESET PASSWORD
   POST /api/auth/reset-password
   body: { email, otp, newPassword }
========================================================= */
router.post("/reset-password", async (req, res) => {
  try {
    const { email, otp, newPassword } = req.body;

    if (!email || !otp || !newPassword) {
      return res
        .status(400)
        .json({ message: "Email, OTP and new password required" });
    }

    if (String(newPassword).length < 6) {
      return res.status(400).json({ message: "Min 6 characters password" });
    }

    const emailLc = String(email).toLowerCase().trim();
    const user = await User.findOne({ email: emailLc });

    if (!user) return res.status(404).json({ message: "User not found" });

    if (!user.resetOtpHash || !user.resetOtpExpiresAt) {
      return res.status(400).json({ message: "OTP not requested" });
    }

    if (user.resetOtpExpiresAt.getTime() < Date.now()) {
      return res.status(400).json({ message: "OTP expired. Please resend." });
    }

    const incomingHash = hashOtp(String(otp).trim());
    if (incomingHash !== user.resetOtpHash) {
      return res.status(400).json({ message: "Invalid OTP" });
    }

    const hashed = await bcrypt.hash(String(newPassword), 10);
    user.password = hashed;

    user.resetOtpHash = null;
    user.resetOtpExpiresAt = null;
    user.resetOtpLastSentAt = null;
    user.resetOtpAttempts = 0;

    await user.save();

    return res.json({ message: "Password reset successful" });
  } catch (err) {
    console.error("RESET PASSWORD ERROR:", err.message);
    return res.status(500).json({ message: "Server error" });
  }
});

export default router;
