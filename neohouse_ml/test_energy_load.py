import joblib
from pathlib import Path

BASE = Path(__file__).resolve().parent

model = joblib.load(BASE / "models" / "energy_model.pkl")
scaler = joblib.load(BASE / "models" / "energy_scaler.pkl")

print("✅ model loaded:", type(model))
print("✅ scaler loaded:", type(scaler))
