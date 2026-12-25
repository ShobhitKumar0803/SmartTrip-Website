import argparse
import json
import os
import re
import sys
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DEFAULT_INPUT = BASE_DIR / "output" / "india_district_scores.json"
DEFAULT_PROJECT_ID = "smarttrip-india-2026"

CORE_DESTINATION_MAP = [
    ("manali", "Manali", "Himachal Pradesh", "Kullu"),
    ("udaipur", "Udaipur", "Rajasthan", "Udaipur"),
    ("goa", "Goa", "Goa", "North Goa"),
    ("munnar", "Munnar", "Kerala", "Idukki"),
    ("jaipur", "Jaipur", "Rajasthan", "Jaipur"),
    ("leh", "Leh", "Ladakh", "Leh"),
    ("rishikesh", "Rishikesh", "Uttarakhand", "Dehradun"),
    ("coorg", "Coorg", "Karnataka", "Kodagu"),
    ("darjeeling", "Darjeeling", "West Bengal", "Darjeeling"),
    ("andaman", "Andaman", "Andaman and Nicobar Islands", "South Andaman"),
    ("alleppey", "Alleppey", "Kerala", "Alappuzha"),
]


def slugify(text):
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def format_monthly_scores(raw_months):
    formatted = []
    for m in sorted(raw_months, key=lambda x: int(x["month"])):
        formatted.append(
            {
                "month": int(m["month"]),
                "monthName": str(m["month_name"]),
                "avgTempC": float(m["avg_temp_c"]),
                "minTempC": float(m["min_temp_c"]),
                "maxTempC": float(m["max_temp_c"]),
                "avgRainfallMm": float(m["avg_rainfall_mm"]),
                "rainyDaysRatio": float(m["rainy_days_ratio"]),
                "avgWindKmh": float(m["avg_wind_kmh"]),
                "tempSpreadC": float(m["temp_spread_c"]),
                "suitabilityScore": float(m["suitability_score"]),
                "label": str(m["label"]),
            }
        )
    return formatted


def derive_rain_risk(monthly_scores, best_month_entry):
    annual_rain = sum(m["avgRainfallMm"] for m in monthly_scores)
    max_month_rain = max(m["avgRainfallMm"] for m in monthly_scores)
    best_rain = best_month_entry["avgRainfallMm"]
    if annual_rain >= 2400.0 or best_rain >= 140.0:
        return "High"
    if max_month_rain >= 300.0 or best_rain >= 55.0:
        return "Moderate"
    return "Low"


def build_district_payload(record):
    state = str(record["state"])
    district = str(record["district"])
    district_id = slugify(f"{state}-{district}")
    monthly_scores = format_monthly_scores(record["monthly_scores"])
    best_entry = max(monthly_scores, key=lambda x: x["suitabilityScore"])
    return district_id, {
        "districtId": district_id,
        "state": state,
        "district": district,
        "stateLower": state.lower(),
        "districtLower": district.lower(),
        "terrainType": str(record.get("terrain_type", "plains")),
        "latitude": float(record["latitude"]),
        "longitude": float(record["longitude"]),
        "bestMonth": best_entry["monthName"],
        "bestScore": best_entry["suitabilityScore"],
        "avgTempC": best_entry["avgTempC"],
        "rainRisk": derive_rain_risk(monthly_scores, best_entry),
        "monthlyScores": monthly_scores,
    }


def build_core_destinations(records):
    lookup = {(r["state"], r["district"]): r for r in records}
    by_district = {r["district"]: r for r in records}
    docs = []
    missing = []
    for dest_id, display_name, state, district in CORE_DESTINATION_MAP:
        record = lookup.get((state, district)) or by_district.get(district)
        if record is None:
            missing.append(f"{display_name} ({state} / {district})")
            continue
        district_id, payload = build_district_payload(record)
        docs.append(
            (
                dest_id,
                {
                    "destinationId": dest_id,
                    "name": display_name,
                    "sourceState": state,
                    "sourceDistrict": district,
                    "districtId": district_id,
                    "state": payload["state"],
                    "district": payload["district"],
                    "terrainType": payload["terrainType"],
                    "latitude": payload["latitude"],
                    "longitude": payload["longitude"],
                    "bestMonth": payload["bestMonth"],
                    "bestScore": payload["bestScore"],
                    "avgTempC": payload["avgTempC"],
                    "rainRisk": payload["rainRisk"],
                    "monthlyScores": payload["monthlyScores"],
                },
            )
        )
    return docs, missing


def init_firestore_client(project_id, service_account_path):
    import firebase_admin
    from firebase_admin import credentials, firestore
    import google.auth
    from google.auth.exceptions import DefaultCredentialsError

    if not firebase_admin._apps:
        cred_path = service_account_path or os.environ.get("GOOGLE_APPLICATION_CREDENTIALS")
        if cred_path:
            key_file = Path(cred_path)
            if not key_file.exists():
                raise FileNotFoundError(f"Service account file not found: {key_file}")
            cred = credentials.Certificate(str(key_file))
        else:
            try:
                google.auth.default()
            except DefaultCredentialsError as exc:
                raise DefaultCredentialsError(
                    "No Google Application Default Credentials found."
                ) from exc
            cred = credentials.ApplicationDefault()
        firebase_admin.initialize_app(cred, {"projectId": project_id})

    return firestore.client(), firestore.SERVER_TIMESTAMP


def commit_in_batches(db, collection_name, items, server_timestamp, batch_size=350):
    total = 0
    for start in range(0, len(items), batch_size):
        chunk = items[start : start + batch_size]
        batch = db.batch()
        for doc_id, data in chunk:
            doc_data = dict(data)
            doc_data["updatedAt"] = server_timestamp
            ref = db.collection(collection_name).document(doc_id)
            batch.set(ref, doc_data, merge=True)
        batch.commit()
        total += len(chunk)
    return total


def print_missing_credentials_help(project_id, err):
    print(f"Firestore authentication failed for project '{project_id}': {err}")
    print(
        "Download a Firebase Admin service account JSON key from Firebase Console -> "
        "Project Settings -> Service Accounts -> Generate new private key, then run:"
    )
    print(
        "  python ml_pipeline/upload_to_firestore.py "
        "--service-account path\\to\\smarttrip-india-2026-firebase-adminsdk.json"
    )


def main():
    parser = argparse.ArgumentParser(
        description="Upload scored Indian district weather profiles to Cloud Firestore."
    )
    parser.add_argument(
        "--service-account",
        type=str,
        default=None,
        help="Path to Firebase Admin service account JSON file.",
    )
    parser.add_argument(
        "--input",
        type=str,
        default=str(DEFAULT_INPUT),
        help="Path to india_district_scores.json.",
    )
    parser.add_argument(
        "--project",
        type=str,
        default=DEFAULT_PROJECT_ID,
        help="Firebase project ID.",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Validate and print payload counts without uploading to Firestore.",
    )
    args = parser.parse_args()

    input_path = Path(args.input)
    if not input_path.exists():
        print(f"Scored weather JSON not found: {input_path}")
        sys.exit(1)

    with open(input_path, "r", encoding="utf-8") as f:
        records = json.load(f)

    district_docs = [build_district_payload(r) for r in records]
    destination_docs, missing_core = build_core_destinations(records)

    print(f"Prepared districts: {len(district_docs)}")
    print(f"Prepared core destinations: {len(destination_docs)}")
    if missing_core:
        print(f"Missing core mappings: {missing_core}")

    if args.dry_run:
        for dest_id, data in destination_docs:
            print(
                f"  destinations/{dest_id} <- {data['sourceDistrict']} ({data['sourceState']}) | "
                f"Best: {data['bestMonth']} ({data['bestScore']}) | RainRisk: {data['rainRisk']}"
            )
        return

    try:
        db, server_timestamp = init_firestore_client(args.project, args.service_account)
        uploaded_districts = commit_in_batches(
            db, "districts", district_docs, server_timestamp
        )
        uploaded_destinations = commit_in_batches(
            db, "destinations", destination_docs, server_timestamp
        )
        print(
            f"Uploaded {uploaded_districts} docs to 'districts' and "
            f"{uploaded_destinations} docs to 'destinations' in project '{args.project}'."
        )
    except Exception as exc:
        print_missing_credentials_help(args.project, exc)
        sys.exit(2)


if __name__ == "__main__":
    main()
