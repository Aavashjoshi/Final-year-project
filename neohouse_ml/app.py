# app.py  (NeoHouse ML API - Energy Prediction)
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import joblib
import pandas as pd
from pathlib import Path

app = FastAPI(title="NeoHouse ML API", version="0.1.0")

# ✅ Allow requests from Flutter / Node (safe for dev)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],          # later restrict to your IP/domains
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

BASE_DIR = Path(__file__).resolve().parent

# ✅ Paths (your files are inside models/)
MODEL_PATH = BASE_DIR / "models" / "energy_model.pkl"
SCALER_PATH = BASE_DIR / "models" / "scaler.pkl"

# ✅ Load model + scaler
model = joblib.load(MODEL_PATH)
scaler = joblib.load(SCALER_PATH)

# ✅ EXACT 13 features your model was trained with (order matters!)
FEATURES = [
    "Temperature",
    "Humidity",
    "SquareFootage",
    "Occupancy",
    "HVACUsage",
    "LightingUsage",
    "DayOfWeek",
    "Holiday",
    "Hour",
    "Day",
    "Month",
    "WeekendLabel",
    "TimePeriodLabel",
]

# ✅ Pydantic input schema (ONLY these 13)
class EnergyInput(BaseModel):
    Temperature: float
    Humidity: float
    SquareFootage: float
    Occupancy: int
    HVACUsage: int
    LightingUsage: int
    DayOfWeek: int
    Holiday: int
    Hour: int
    Day: int
    Month: int
    WeekendLabel: int
    TimePeriodLabel: int


@app.get("/")
def root():
    return {"status": "ok", "message": "NeoHouse ML API running"}


@app.get("/info")
def info():
    # show what the API expects + what model/scaler expects
    model_expected = getattr(model, "n_features_in_", None)
    scaler_expected = getattr(scaler, "n_features_in_", None)

    return {
        "model_type": str(type(model)),
        "scaler_type": str(type(scaler)),
        "model_expected_features": model_expected,
        "scaler_expected_features": scaler_expected,
        "api_feature_count": len(FEATURES),
        "api_features": FEATURES,
        "model_path": str(MODEL_PATH),
        "scaler_path": str(SCALER_PATH),
    }


@app.post("/predict/energy")
def predict_energy(inp: EnergyInput):
    # Build row in same order as FEATURES
    row = {k: getattr(inp, k) for k in FEATURES}

    # DataFrame with fixed columns order
    X = pd.DataFrame([row], columns=FEATURES)

    # ✅ IMPORTANT: only scale if scaler was used during training
    X_scaled = scaler.transform(X)

    # Predict
    pred = model.predict(X_scaled)[0]
    return {"prediction": float(pred)}


# Optional: run directly -> python app.py
if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app:app", host="0.0.0.0", port=9000, reload=True)
