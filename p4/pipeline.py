from __future__ import annotations

import argparse
import hashlib
import json
import re
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import joblib
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestRegressor
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
from sklearn.model_selection import train_test_split

BASE_DIR = Path(__file__).resolve().parent
RAW_DIR = BASE_DIR / "data" / "raw"
CURATED_DIR = BASE_DIR / "data" / "curated"
MODELS_DIR = BASE_DIR / "models"

CURATED_CSV = CURATED_DIR / "features.csv"
REGISTRY_PATH = CURATED_DIR / "model_registry.json"

FEATURE_COLS = ["age", "sex", "bmi", "children", "smoker", "region"]
CATEGORICAL_COLS = ["sex", "smoker", "region"]
TARGET_COL = "charges"

VALID_SEX = {"male", "female"}
VALID_SMOKER = {"yes", "no"}
VALID_REGIONS = {"northeast", "northwest", "southeast", "southwest"}

_MODEL_CACHE: dict[str, Any] = {"version": None, "bundle": None}


def _ensure_dirs() -> None:
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    CURATED_DIR.mkdir(parents=True, exist_ok=True)
    MODELS_DIR.mkdir(parents=True, exist_ok=True)


def compute_raw_fingerprint(raw_dir: Path = RAW_DIR) -> str:
    _ensure_dirs()
    hasher = hashlib.sha256()
    files = sorted(
        p for p in raw_dir.rglob("*") if p.is_file() and not p.name.startswith(".")
    )
    for path in files:
        rel_path = path.relative_to(raw_dir).as_posix()
        hasher.update(rel_path.encode("utf-8"))
        hasher.update(path.read_bytes())
    return hasher.hexdigest()


def _parse_text_intake(text: str) -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    patterns = {
        "age": r"\bage\s*[:=]\s*([0-9]+(?:\.[0-9]+)?)",
        "sex": r"\bsex\s*[:=]\s*(male|female)",
        "bmi": r"\bbmi\s*[:=]\s*([0-9]+(?:\.[0-9]+)?)",
        "children": r"\b(?:children|dependents)\s*[:=]\s*([0-9]+)",
        "smoker": r"\bsmoker\s*[:=]\s*(yes|no)",
        "region": r"\bregion\s*[:=]\s*(northeast|northwest|southeast|southwest)",
        "charges": r"\b(?:charges|annual_charges|claim_cost)\s*[:=]\s*\$?([0-9,]+(?:\.[0-9]+)?)",
    }
    for block in re.split(r"\n-{3,}\n", text):
        row: dict[str, Any] = {}
        for field, pattern in patterns.items():
            match = re.search(pattern, block, flags=re.IGNORECASE)
            if match:
                val = match.group(1).replace(",", "").strip().lower()
                row[field] = val
        if row:
            records.append(row)
    return records


def _parse_raw_file(path: Path) -> list[dict[str, Any]]:
    suffix = path.suffix.lower()
    if suffix == ".csv":
        return pd.read_csv(path).to_dict(orient="records")
    if suffix == ".json":
        payload = json.loads(path.read_text(encoding="utf-8"))
        return payload if isinstance(payload, list) else [payload]
    if suffix == ".jsonl":
        return [
            json.loads(line)
            for line in path.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]
    if suffix in {".txt", ".md"}:
        return _parse_text_intake(path.read_text(encoding="utf-8"))
    return []


def run_etl(raw_dir: Path = RAW_DIR) -> pd.DataFrame:
    _ensure_dirs()
    raw_records: list[dict[str, Any]] = []
    source_files = sorted(
        p for p in raw_dir.rglob("*") if p.is_file() and not p.name.startswith(".")
    )
    if not source_files:
        raise FileNotFoundError(
            f"No source files found in {raw_dir}. Drop insurance.csv or intake JSON/TXT files there."
        )

    for path in source_files:
        raw_records.extend(_parse_raw_file(path))

    df = pd.DataFrame(raw_records)
    df.columns = [str(c).strip().lower() for c in df.columns]

    required = FEATURE_COLS + [TARGET_COL]
    missing_cols = [c for c in required if c not in df.columns]
    if missing_cols:
        raise ValueError(f"Curated dataset is missing required columns: {missing_cols}")

    df = df[required].copy()

    for col in ["age", "bmi", "children", TARGET_COL]:
        df[col] = pd.to_numeric(df[col], errors="coerce")
    for col in CATEGORICAL_COLS:
        df[col] = df[col].astype(str).str.strip().str.lower()

    valid_mask = (
        df["age"].between(18, 120)
        & df["bmi"].between(10, 80)
        & (df["children"] >= 0)
        & (df[TARGET_COL] > 0)
        & df["sex"].isin(VALID_SEX)
        & df["smoker"].isin(VALID_SMOKER)
        & df["region"].isin(VALID_REGIONS)
    )
    df_clean = df.loc[valid_mask].dropna().reset_index(drop=True)
    df_clean["age"] = df_clean["age"].astype(int)
    df_clean["children"] = df_clean["children"].astype(int)

    df_clean.to_csv(CURATED_CSV, index=False)
    return df_clean


def evaluate(name: str, y_true: pd.Series, y_pred: np.ndarray) -> dict[str, Any]:
    r2 = r2_score(y_true, y_pred)
    rmse = float(np.sqrt(mean_squared_error(y_true, y_pred)))
    mae = float(mean_absolute_error(y_true, y_pred))
    return {
        "model": name,
        "r2": round(float(r2), 4),
        "rmse": round(rmse, 2),
        "mae": round(mae, 2),
    }


def get_registry() -> dict[str, Any]:
    _ensure_dirs()
    if not REGISTRY_PATH.exists():
        return {"latest_version": 0, "history": []}
    return json.loads(REGISTRY_PATH.read_text(encoding="utf-8"))


def _save_registry(registry: dict[str, Any]) -> None:
    REGISTRY_PATH.write_text(json.dumps(registry, indent=2), encoding="utf-8")


def train_and_register(fingerprint: str) -> dict[str, Any]:
    df = run_etl()
    df_encoded = pd.get_dummies(df, columns=CATEGORICAL_COLS, drop_first=True)

    X = df_encoded.drop(columns=[TARGET_COL]).astype(float)
    y = df_encoded[TARGET_COL].astype(float)

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42
    )

    lr_model = LinearRegression()
    lr_model.fit(X_train, y_train)
    lr_metrics = evaluate("Linear Regression (Baseline)", y_test, lr_model.predict(X_test))

    rf_model = RandomForestRegressor(n_estimators=200, max_depth=6, random_state=42)
    rf_model.fit(X_train, y_train)
    rf_metrics = evaluate("Random Forest Regressor", y_test, rf_model.predict(X_test))

    registry = get_registry()
    version = int(registry.get("latest_version", 0)) + 1
    model_path = MODELS_DIR / f"rf_model_v{version}.joblib"

    bundle = {
        "version": version,
        "model": rf_model,
        "feature_columns": list(X.columns),
    }
    joblib.dump(bundle, model_path)

    importances = {
        col: round(float(imp), 4)
        for col, imp in sorted(
            zip(X.columns, rf_model.feature_importances_),
            key=lambda kv: kv[1],
            reverse=True,
        )
    }

    entry = {
        "version": version,
        "trained_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "raw_fingerprint": fingerprint,
        "num_records": int(len(df)),
        "model_path": str(model_path.relative_to(BASE_DIR)),
        "metrics": rf_metrics,
        "baseline_metrics": lr_metrics,
        "feature_importances": importances,
    }
    registry["latest_version"] = version
    registry.setdefault("history", []).append(entry)
    _save_registry(registry)

    _MODEL_CACHE["version"] = version
    _MODEL_CACHE["bundle"] = bundle
    return entry


def sync_pipeline(force: bool = False) -> tuple[dict[str, Any], bool]:
    fingerprint = compute_raw_fingerprint()
    registry = get_registry()
    history = registry.get("history", [])

    if not force and history:
        latest = history[-1]
        model_file = BASE_DIR / latest["model_path"]
        if latest.get("raw_fingerprint") == fingerprint and model_file.exists():
            return latest, False

    entry = train_and_register(fingerprint)
    return entry, True


def ingest_raw_file(filename: str, content: str | bytes) -> tuple[Path, dict[str, Any], bool]:
    _ensure_dirs()
    safe_name = Path(filename).name
    dest = RAW_DIR / safe_name
    if isinstance(content, bytes):
        dest.write_bytes(content)
    else:
        dest.write_text(content, encoding="utf-8")
    meta, retrained = sync_pipeline()
    return dest, meta, retrained


def _load_latest_bundle(auto_sync: bool = True) -> tuple[dict[str, Any], dict[str, Any]]:
    meta, _ = sync_pipeline() if auto_sync else (get_registry()["history"][-1], False)
    version = meta["version"]
    if _MODEL_CACHE["version"] != version or _MODEL_CACHE["bundle"] is None:
        model_path = BASE_DIR / meta["model_path"]
        _MODEL_CACHE["bundle"] = joblib.load(model_path)
        _MODEL_CACHE["version"] = version
    return _MODEL_CACHE["bundle"], meta


def classify_risk(predicted_charges: float) -> tuple[str, float]:
    if predicted_charges < 15000:
        return "Standard", 1.00
    if predicted_charges < 30000:
        return "Substandard", 1.25
    return "High Risk (Substandard)", 1.50


def predict_charges(applicant: dict[str, Any], auto_sync: bool = True) -> dict[str, Any]:
    bundle, meta = _load_latest_bundle(auto_sync=auto_sync)
    model = bundle["model"]
    feature_columns: list[str] = bundle["feature_columns"]

    row = {
        "age": int(applicant["age"]),
        "sex": str(applicant["sex"]).strip().lower(),
        "bmi": float(applicant["bmi"]),
        "children": int(applicant["children"]),
        "smoker": str(applicant["smoker"]).strip().lower(),
        "region": str(applicant["region"]).strip().lower(),
    }

    df_row = pd.DataFrame([row])
    df_encoded = pd.get_dummies(df_row, columns=CATEGORICAL_COLS, drop_first=False)
    X_row = df_encoded.reindex(columns=feature_columns, fill_value=0).astype(float)

    predicted = float(model.predict(X_row)[0])
    risk_tier, substandard_rate = classify_risk(predicted)

    return {
        "predicted_charges": round(predicted, 2),
        "risk_tier": risk_tier,
        "suggested_substandard_rate": substandard_rate,
        "model_version": meta["version"],
        "model_r2": meta["metrics"]["r2"],
    }


def watch_raw_zone(interval_sec: float = 2.0) -> None:
    print(f"Watching {RAW_DIR} for changes (poll every {interval_sec}s). Ctrl+C to stop.")
    meta, retrained = sync_pipeline()
    status = "Retrained" if retrained else "Up to date"
    print(f"[{status}] v{meta['version']} | rows={meta['num_records']} | {meta['metrics']}")

    try:
        while True:
            time.sleep(interval_sec)
            meta, retrained = sync_pipeline()
            if retrained:
                print(
                    f"[Auto-Retrained] v{meta['version']} | rows={meta['num_records']} "
                    f"| R2={meta['metrics']['r2']} | RMSE=${meta['metrics']['rmse']} "
                    f"| MAE=${meta['metrics']['mae']}"
                )
    except KeyboardInterrupt:
        print("\nStopped watcher.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Insurance ML Pipeline")
    parser.add_argument(
        "--watch",
        action="store_true",
        help="Continuously poll data/raw/ and auto-retrain on changes.",
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Force a retrain even if data/raw/ has not changed.",
    )
    args = parser.parse_args()

    if args.watch:
        watch_raw_zone()
    else:
        meta, retrained = sync_pipeline(force=args.force)
        tag = "Trained" if retrained else "Cached"
        print(f"=== Pipeline {tag}: v{meta['version']} ({meta['num_records']} records) ===")
        print(f"Baseline LR:   {meta['baseline_metrics']}")
        print(f"Random Forest: {meta['metrics']}")

        sample = {
            "age": 42,
            "sex": "female",
            "bmi": 31.5,
            "children": 2,
            "smoker": "yes",
            "region": "northeast",
        }
        print("\nSample Inference:", predict_charges(sample, auto_sync=False))
