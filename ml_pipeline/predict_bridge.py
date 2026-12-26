import argparse
import json
import os
import sys
import joblib
import numpy as np
import pandas as pd

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
OUTPUT_DIR = os.path.join(BASE_DIR, "output")
SCALER_PATH = os.path.join(OUTPUT_DIR, "weather_scaler.joblib")
SCORES_JSON_PATH = os.path.join(OUTPUT_DIR, "india_district_scores.json")

MONTH_NAMES = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
]


def slugify(value):
    import re
    return re.sub(r"[^a-z0-9]+", "-", value.lower()).strip("-")


def score_custom_features(payload):
    artifact = joblib.load(SCALER_PATH)
    scaler = artifact["scaler"]
    terrain_ideal = artifact["terrain_ideal_temp"]
    terrain = payload.get("terrainType", "plains")
    avg_t = float(payload.get("avgTempC", 22.0))
    min_t = float(payload.get("minTempC", avg_t - 5.0))
    max_t = float(payload.get("maxTempC", avg_t + 5.0))
    rain_mm = float(payload.get("avgRainfallMm", 20.0))
    rainy_ratio = float(payload.get("rainyDaysRatio", 12.0))
    wind_kmh = float(payload.get("avgWindKmh", 10.0))
    spread_c = max(0.0, max_t - min_t)

    low, high = terrain_ideal.get(terrain, (18.0, 27.0))
    if avg_t < low:
        base_diff = low - avg_t
    elif avg_t > high:
        base_diff = avg_t - high
    else:
        base_diff = 0.0

    heat_spike = max(0.0, max_t - 34.0) * 1.9
    cold_spike = max(0.0, 4.0 - min_t) * 1.4
    temp_discomfort = base_diff + heat_spike + cold_spike
    log_rain = float(np.log1p(np.clip(rain_mm, 0.0, 800.0)))

    df = pd.DataFrame(
        [
            {
                "temp_discomfort": temp_discomfort,
                "log_rainfall": log_rain,
                "rainy_days_ratio": rainy_ratio,
                "avg_wind_kmh": wind_kmh,
                "temp_spread_c": spread_c,
            }
        ]
    )
    scaled = scaler.transform(df[artifact["feature_names"]])
    temp_penalty = float(np.clip(scaled[0, 0] * 1.3, 0.0, 1.0))
    rain_penalty = float(0.55 * scaled[0, 1] + 0.45 * scaled[0, 2])
    stability_penalty = float(0.5 * scaled[0, 3] + 0.5 * scaled[0, 4])

    raw_score = 100.0 * (
        0.48 * (1.0 - temp_penalty)
        + 0.37 * (1.0 - rain_penalty)
        + 0.15 * (1.0 - stability_penalty)
    )
    avg_heat_sev = float(np.clip((avg_t - 28.2) / 5.0, 0.0, 1.0))
    max_heat_sev = float(np.clip((max_t - 34.8) / 5.2, 0.0, 1.0))
    heat_deduction = 25.0 * max(avg_heat_sev, max_heat_sev)
    rain_monsoon_sev = float(np.clip((rain_mm - 155.0) / 165.0, 0.0, 1.0))
    days_monsoon_sev = float(np.clip((rainy_ratio - 45.0) / 40.0, 0.0, 1.0))
    monsoon_deduction = 21.5 * (0.68 * rain_monsoon_sev + 0.32 * days_monsoon_sev)
    score = round(float(np.clip(raw_score - heat_deduction - monsoon_deduction, 0.0, 100.0)), 1)

    if max_t >= 38.0 or avg_t >= 31.0:
        label = "Extreme Heat"
    elif min_t <= 1.5 or avg_t <= 7.5:
        label = "Extreme Cold"
    elif rain_mm >= 220.0 or rainy_ratio >= 48.0:
        label = "Monsoon / Wet"
    elif score >= 84.0:
        label = "Ideal"
    elif score >= 74.0:
        label = "Good"
    else:
        label = "Moderate"

    return {
        "suitabilityScore": score,
        "label": label,
        "source": "python-sklearn",
    }


def lookup_district(query, month_str):
    with open(SCORES_JSON_PATH, "r", encoding="utf-8") as f:
        records = json.load(f)

    cleaned = query.strip().lower()
    if cleaned.startswith("district_"):
        cleaned = cleaned[len("district_"):]

    matched = None
    for rec in records:
        dist_slug = slugify(f"{rec['state']}-{rec['district']}")
        if (
            dist_slug == cleaned
            or rec["district"].lower() == cleaned
            or cleaned in rec["district"].lower()
        ):
            matched = rec
            break

    if matched is None:
        return None

    m_norm = month_str.strip()[:3].lower() if month_str else "oct"
    month_entry = None
    for m in matched["monthly_scores"]:
        if m["month_name"].lower() == m_norm:
            month_entry = m
            break
    if month_entry is None:
        month_entry = matched["monthly_scores"][0]

    return {
        "district": matched["district"],
        "state": matched["state"],
        "terrainType": matched["terrain_type"],
        "month": month_entry["month_name"],
        "avgTempC": round(float(month_entry["avg_temp_c"]), 1),
        "avgRainfallMm": round(float(month_entry["avg_rainfall_mm"]), 1),
        "suitabilityScore": round(float(month_entry["suitability_score"]), 1),
        "label": month_entry["label"],
        "source": "python-sklearn",
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--district", type=str, default=None)
    parser.add_argument("--month", type=str, default="Oct")
    parser.add_argument("--features-json", type=str, default=None)
    args = parser.parse_args()

    if args.features_json:
        payload = json.loads(args.features_json)
        print(json.dumps(score_custom_features(payload)))
        return

    if args.district:
        result = lookup_district(args.district, args.month)
        if result is None:
            print(json.dumps({"error": "District not found"}))
            sys.exit(1)
        print(json.dumps(result))
        return

    print(json.dumps({"status": "ok", "scalerExists": os.path.exists(SCALER_PATH)}))


if __name__ == "__main__":
    main()
