const express = require("express");
const axios = require("axios");

const router = express.Router();

// Change this to your PC IP if ML is on another PC
const ML_BASE_URL = process.env.ML_BASE_URL || "http://127.0.0.1:9000";

// POST /api/ml/predict/energy
router.post("/predict/energy", async (req, res) => {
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
    console.error("ML error:", err?.response?.data || err.message);
    return res.status(500).json({
      status: "error",
      message: "ML prediction failed",
      details: err?.response?.data || err.message,
    });
  }
});

module.exports = router;
