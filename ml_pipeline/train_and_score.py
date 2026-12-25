import glob
import json
import os
import joblib
import numpy as np
import pandas as pd
from sklearn.preprocessing import MinMaxScaler

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
RAW_WEATHER_DIR = os.path.join(BASE_DIR, "data", "raw_weather")
OUTPUT_DIR = os.path.join(BASE_DIR, "output")

SCALER_PATH = os.path.join(OUTPUT_DIR, "weather_scaler.joblib")
SCORES_JSON_PATH = os.path.join(OUTPUT_DIR, "india_district_scores.json")
SCORES_CSV_PATH = os.path.join(OUTPUT_DIR, "india_district_scores.csv")
SUMMARY_JSON_PATH = os.path.join(OUTPUT_DIR, "model_summary.json")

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

TERRAIN_IDEAL_TEMP = {
    "mountain": (13.0, 22.0),
    "coastal": (23.0, 29.0),
    "desert": (17.0, 26.0),
    "plateau": (19.0, 27.0),
    "plains": (18.0, 27.0),
}


def compute_temp_discomfort(row):
    low, high = TERRAIN_IDEAL_TEMP.get(row["terrain_type"], (18.0, 27.0))
    avg_t = row["avg_temp_c"]
    max_t = row["max_temp_c"]
    min_t = row["min_temp_c"]

    if avg_t < low:
        base_diff = low - avg_t
    elif avg_t > high:
        base_diff = avg_t - high
    else:
        base_diff = 0.0

    heat_spike = max(0.0, max_t - 34.0) * 1.9
    cold_spike = max(0.0, 4.0 - min_t) * 1.4
    return base_diff + heat_spike + cold_spike


def assign_label(row):
    score = row["suitability_score"]
    if row["max_temp_c"] >= 38.0 or row["avg_temp_c"] >= 31.0:
        return "Extreme Heat"
    if row["min_temp_c"] <= 1.5 or row["avg_temp_c"] <= 7.5:
        return "Extreme Cold"
    if row["avg_rainfall_mm"] >= 220.0 or row["rainy_days_ratio"] >= 48.0:
        return "Monsoon / Wet"
    if score >= 84.0:
        return "Ideal"
    if score >= 74.0:
        return "Good"
    return "Moderate"


def load_monthly_climatology():
    files = sorted(glob.glob(os.path.join(RAW_WEATHER_DIR, "*.json")))
    if not files:
        raise FileNotFoundError(
            f"No cached weather files found in {RAW_WEATHER_DIR}. Run fetch_weather.py first."
        )

    monthly_rows = []
    for path in files:
        with open(path, "r", encoding="utf-8") as f:
            payload = json.load(f)

        daily = payload.get("daily", {})
        dates = daily.get("time", [])
        if not dates:
            continue

        df = pd.DataFrame(
            {
                "date": pd.to_datetime(dates),
                "tmax": pd.to_numeric(daily.get("temperature_2m_max", []), errors="coerce"),
                "tmin": pd.to_numeric(daily.get("temperature_2m_min", []), errors="coerce"),
                "precip": pd.to_numeric(daily.get("precipitation_sum", []), errors="coerce"),
                "wind": pd.to_numeric(daily.get("wind_speed_10m_max", []), errors="coerce"),
            }
        ).dropna(subset=["tmax", "tmin"])

        if df.empty:
            continue

        df["precip"] = df["precip"].fillna(0.0)
        df["wind"] = df["wind"].fillna(0.0)
        df["tavg"] = (df["tmax"] + df["tmin"]) / 2.0
        df["spread"] = (df["tmax"] - df["tmin"]).clip(lower=0.0)
        df["is_rainy"] = (df["precip"] > 1.0).astype(float)
        df["year"] = df["date"].dt.year
        df["month"] = df["date"].dt.month

        yearly_rain = (
            df.groupby(["month", "year"], as_index=False)["precip"]
            .sum()
            .groupby("month", as_index=False)["precip"]
            .mean()
            .rename(columns={"precip": "avg_rainfall_mm"})
        )

        grouped = df.groupby("month", as_index=False).agg(
            avg_temp_c=("tavg", "mean"),
            min_temp_c=("tmin", "mean"),
            max_temp_c=("tmax", "mean"),
            rainy_days_ratio=("is_rainy", "mean"),
            avg_wind_kmh=("wind", "mean"),
            temp_spread_c=("spread", "mean"),
        )
        grouped = grouped.merge(yearly_rain, on="month", how="left")
        grouped["rainy_days_ratio"] = grouped["rainy_days_ratio"] * 100.0

        for _, mrow in grouped.iterrows():
            month_num = int(mrow["month"])
            monthly_rows.append(
                {
                    "state": payload["state"],
                    "district": payload["district"],
                    "latitude": payload["latitude"],
                    "longitude": payload["longitude"],
                    "terrain_type": payload["terrain_type"],
                    "month": month_num,
                    "month_name": MONTH_NAMES[month_num - 1],
                    "avg_temp_c": round(float(mrow["avg_temp_c"]), 2),
                    "min_temp_c": round(float(mrow["min_temp_c"]), 2),
                    "max_temp_c": round(float(mrow["max_temp_c"]), 2),
                    "avg_rainfall_mm": round(float(mrow["avg_rainfall_mm"]), 2),
                    "rainy_days_ratio": round(float(mrow["rainy_days_ratio"]), 2),
                    "avg_wind_kmh": round(float(mrow["avg_wind_kmh"]), 2),
                    "temp_spread_c": round(float(mrow["temp_spread_c"]), 2),
                }
            )

    return pd.DataFrame(monthly_rows)


def score_districts(df):
    df = df.copy()
    df["temp_discomfort"] = df.apply(compute_temp_discomfort, axis=1)
    df["log_rainfall"] = np.log1p(df["avg_rainfall_mm"].clip(lower=0.0, upper=800.0))

    feature_cols = [
        "temp_discomfort",
        "log_rainfall",
        "rainy_days_ratio",
        "avg_wind_kmh",
        "temp_spread_c",
    ]
    scaler = MinMaxScaler(feature_range=(0.0, 1.0))
    scaled = scaler.fit_transform(df[feature_cols])

    temp_penalty = np.clip(scaled[:, 0] * 1.3, 0.0, 1.0)
    rain_penalty = 0.55 * scaled[:, 1] + 0.45 * scaled[:, 2]
    stability_penalty = 0.5 * scaled[:, 3] + 0.5 * scaled[:, 4]

    raw_score = 100.0 * (
        0.48 * (1.0 - temp_penalty)
        + 0.37 * (1.0 - rain_penalty)
        + 0.15 * (1.0 - stability_penalty)
    )

    avg_heat_sev = np.clip((df["avg_temp_c"] - 28.2) / 5.0, 0.0, 1.0)
    max_heat_sev = np.clip((df["max_temp_c"] - 34.8) / 5.2, 0.0, 1.0)
    heat_deduction = 25.0 * np.maximum(avg_heat_sev, max_heat_sev)

    rain_monsoon_sev = np.clip((df["avg_rainfall_mm"] - 155.0) / 165.0, 0.0, 1.0)
    days_monsoon_sev = np.clip((df["rainy_days_ratio"] - 45.0) / 40.0, 0.0, 1.0)
    monsoon_deduction = 21.5 * (0.68 * rain_monsoon_sev + 0.32 * days_monsoon_sev)

    final_score = raw_score - heat_deduction - monsoon_deduction
    df["suitability_score"] = np.clip(np.round(final_score, 1), 0.0, 100.0)
    df["label"] = df.apply(assign_label, axis=1)

    drop_cols = ["temp_discomfort", "log_rainfall"]
    df = df.drop(columns=drop_cols)
    return df, scaler, feature_cols


def build_nested_json(df):
    nested = []
    for (state, district), group in df.groupby(["state", "district"], sort=True):
        ordered = group.sort_values("month")
        first = ordered.iloc[0]
        months_list = []
        for _, row in ordered.iterrows():
            months_list.append(
                {
                    "month": int(row["month"]),
                    "month_name": row["month_name"],
                    "avg_temp_c": float(row["avg_temp_c"]),
                    "min_temp_c": float(row["min_temp_c"]),
                    "max_temp_c": float(row["max_temp_c"]),
                    "avg_rainfall_mm": float(row["avg_rainfall_mm"]),
                    "rainy_days_ratio": float(row["rainy_days_ratio"]),
                    "avg_wind_kmh": float(row["avg_wind_kmh"]),
                    "temp_spread_c": float(row["temp_spread_c"]),
                    "suitability_score": float(row["suitability_score"]),
                    "label": row["label"],
                }
            )
        nested.append(
            {
                "state": state,
                "district": district,
                "latitude": float(first["latitude"]),
                "longitude": float(first["longitude"]),
                "terrain_type": first["terrain_type"],
                "monthly_scores": months_list,
            }
        )
    return nested


def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    df = load_monthly_climatology()
    scored_df, scaler, feature_cols = score_districts(df)

    artifact = {
        "scaler": scaler,
        "feature_names": feature_cols,
        "terrain_ideal_temp": TERRAIN_IDEAL_TEMP,
    }
    joblib.dump(artifact, SCALER_PATH)

    scored_df = scored_df.sort_values(["state", "district", "month"]).reset_index(drop=True)
    scored_df.to_csv(SCORES_CSV_PATH, index=False)

    nested = build_nested_json(scored_df)
    with open(SCORES_JSON_PATH, "w", encoding="utf-8") as f:
        json.dump(nested, f, indent=2)

    peak_oct = scored_df[scored_df["month"] == 10].sort_values(
        "suitability_score", ascending=False
    )
    peak_jul = scored_df[scored_df["month"] == 7].sort_values(
        "suitability_score", ascending=False
    )

    summary = {
        "total_districts": int(scored_df[["state", "district"]].drop_duplicates().shape[0]),
        "total_states_and_uts": int(scored_df["state"].nunique()),
        "total_month_rows": int(len(scored_df)),
        "score_stats": {
            "min": round(float(scored_df["suitability_score"].min()), 2),
            "max": round(float(scored_df["suitability_score"].max()), 2),
            "mean": round(float(scored_df["suitability_score"].mean()), 2),
        },
        "label_distribution": scored_df["label"].value_counts().to_dict(),
        "top_10_october": peak_oct[
            ["state", "district", "terrain_type", "suitability_score", "label"]
        ]
        .head(10)
        .to_dict(orient="records"),
        "bottom_10_july": peak_jul[
            ["state", "district", "terrain_type", "suitability_score", "label"]
        ]
        .tail(10)
        .to_dict(orient="records"),
    }

    with open(SUMMARY_JSON_PATH, "w", encoding="utf-8") as f:
        json.dump(summary, f, indent=2)

    print(
        f"Scored {summary['total_districts']} districts across "
        f"{summary['total_states_and_uts']} states/UTs ({summary['total_month_rows']} rows)."
    )
    print(f"Score stats: {summary['score_stats']}")
    print(f"Saved scaler: {SCALER_PATH}")
    print(f"Saved JSON:   {SCORES_JSON_PATH}")
    print(f"Saved CSV:    {SCORES_CSV_PATH}")
    print(f"Saved report: {SUMMARY_JSON_PATH}")


if __name__ == "__main__":
    main()
