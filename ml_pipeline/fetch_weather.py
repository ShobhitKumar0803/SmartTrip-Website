import argparse
import datetime
import json
import os
import re
import time
import requests

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DISTRICTS_PATH = os.path.join(BASE_DIR, "data", "india_districts.json")
RAW_WEATHER_DIR = os.path.join(BASE_DIR, "data", "raw_weather")
ARCHIVE_URL = "https://archive-api.open-meteo.com/v1/archive"
DAILY_VARS = "temperature_2m_max,temperature_2m_min,precipitation_sum,wind_speed_10m_max"

PRIORITY_DISTRICTS = [
    ("Goa", "North Goa"),
    ("Goa", "South Goa"),
    ("Rajasthan", "Jaipur"),
    ("Rajasthan", "Udaipur"),
    ("Rajasthan", "Jaisalmer"),
    ("Madhya Pradesh", "Bhopal"),
    ("Madhya Pradesh", "Indore"),
    ("Ladakh", "Leh"),
    ("Ladakh", "Kargil"),
    ("Himachal Pradesh", "Kullu"),
    ("Himachal Pradesh", "Lahaul & Spiti"),
    ("Himachal Pradesh", "Shimla"),
    ("Meghalaya", "East Khasi Hills"),
    ("Kerala", "Alappuzha"),
    ("Kerala", "Idukki"),
    ("Kerala", "Ernakulam"),
    ("Karnataka", "Kodagu"),
    ("Karnataka", "Bengaluru (Bangalore) Urban"),
    ("Uttarakhand", "Dehradun"),
    ("Uttarakhand", "Nainital"),
    ("West Bengal", "Darjeeling"),
    ("West Bengal", "Kolkata"),
    ("Delhi", "New Delhi"),
    ("Maharashtra", "Mumbai City"),
    ("Maharashtra", "Pune"),
    ("Tamil Nadu", "Chennai"),
    ("Tamil Nadu", "The Nilgiris"),
    ("Uttar Pradesh", "Varanasi"),
    ("Uttar Pradesh", "Agra"),
    ("Jammu and Kashmir", "Srinagar"),
    ("Odisha", "Puri"),
    ("Sikkim", "East Sikkim"),
]


def slugify(value):
    return re.sub(r"[^a-z0-9]+", "_", value.lower()).strip("_")


def cache_file_for(district_entry):
    state_slug = slugify(district_entry["state"])
    dist_slug = slugify(district_entry["district"])
    return os.path.join(RAW_WEATHER_DIR, f"{state_slug}__{dist_slug}.json")


def order_with_priority(pending):
    priority_rank = {pair: idx for idx, pair in enumerate(PRIORITY_DISTRICTS)}
    return sorted(
        pending,
        key=lambda item: (
            0 if (item["state"], item["district"]) in priority_rank else 1,
            priority_rank.get((item["state"], item["district"]), 999999),
            item["state"],
            item["district"],
        ),
    )


def wait_for_rate_window(headers, next_estimated_cost):
    remaining_raw = headers.get("X-RateLimit-Remaining")
    reset_raw = headers.get("X-RateLimit-Reset")
    if remaining_raw is None or reset_raw is None:
        return
    try:
        remaining = float(remaining_raw)
        reset_ts = float(reset_raw)
    except ValueError:
        return
    if remaining < next_estimated_cost:
        sleep_for = max(1.0, min(65.0, reset_ts - time.time() + 1.5))
        print(
            f"  Rate window near limit (remaining={remaining:.0f}), "
            f"pausing {sleep_for:.1f}s...",
            flush=True,
        )
        time.sleep(sleep_for)


def fetch_batch(batch, start_date, end_date):
    latitudes = ",".join(str(item["latitude"]) for item in batch)
    longitudes = ",".join(str(item["longitude"]) for item in batch)
    params = {
        "latitude": latitudes,
        "longitude": longitudes,
        "start_date": start_date,
        "end_date": end_date,
        "daily": DAILY_VARS,
        "timezone": "Asia/Kolkata",
    }

    for attempt in range(5):
        try:
            response = requests.get(ARCHIVE_URL, params=params, timeout=45)
            if response.status_code == 429:
                reason = ""
                try:
                    reason = response.json().get("reason", "")
                except Exception:
                    reason = response.text[:160]
                lower = reason.lower()
                if "daily" in lower or "day" in lower:
                    raise RuntimeError(f"Open-Meteo daily quota reached: {reason}")
                if "hour" in lower:
                    raise RuntimeError(f"Open-Meteo hourly quota reached: {reason}")
                reset_raw = response.headers.get("X-RateLimit-Reset")
                if reset_raw:
                    try:
                        wait_seconds = max(5.0, min(65.0, float(reset_raw) - time.time() + 2.0))
                    except ValueError:
                        wait_seconds = 15.0 * (attempt + 1)
                else:
                    wait_seconds = 15.0 * (attempt + 1)
                print(
                    f"  Rate limited (429: {reason}), waiting {wait_seconds:.1f}s...",
                    flush=True,
                )
                time.sleep(wait_seconds)
                continue
            if response.status_code >= 500:
                wait_seconds = 2.0 * (2 ** attempt)
                print(
                    f"  Server error ({response.status_code}), retrying in {wait_seconds:.0f}s...",
                    flush=True,
                )
                time.sleep(wait_seconds)
                continue
            response.raise_for_status()
            payload = response.json()
            items = payload if isinstance(payload, list) else [payload]
            return items, response.headers
        except requests.RequestException as exc:
            wait_seconds = 2.0 * (2 ** attempt)
            print(f"  Request error ({exc}), retrying in {wait_seconds:.0f}s...", flush=True)
            time.sleep(wait_seconds)

    raise RuntimeError("Batch fetch failed after retries")


def save_district_weather(district_entry, api_item):
    record = {
        "state": district_entry["state"],
        "district": district_entry["district"],
        "latitude": district_entry["latitude"],
        "longitude": district_entry["longitude"],
        "terrain_type": district_entry["terrain_type"],
        "elevation": api_item.get("elevation"),
        "daily": api_item.get("daily", {}),
    }
    path = cache_file_for(district_entry)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(record, f)


def main():
    parser = argparse.ArgumentParser(
        description="Fetch 5-year historical daily weather for Indian districts."
    )
    parser.add_argument(
        "--limit",
        type=int,
        default=0,
        help="Optional max number of uncached districts to fetch (0 = all).",
    )
    parser.add_argument(
        "--years",
        type=int,
        default=5,
        help="Number of historical years to fetch.",
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=5,
        help="Number of coordinates per batched Open-Meteo request.",
    )
    parser.add_argument(
        "--delay",
        type=float,
        default=0.5,
        help="Seconds to pause between API requests.",
    )
    parser.add_argument(
        "--refresh",
        action="store_true",
        help="Re-fetch districts even if cached locally.",
    )
    args = parser.parse_args()

    if not os.path.exists(DISTRICTS_PATH):
        raise FileNotFoundError(
            f"Missing {DISTRICTS_PATH}. Run build_india_districts.py first."
        )

    with open(DISTRICTS_PATH, "r", encoding="utf-8") as f:
        districts = json.load(f)

    os.makedirs(RAW_WEATHER_DIR, exist_ok=True)

    end_dt = datetime.date.today() - datetime.timedelta(days=5)
    start_dt = datetime.date(end_dt.year - args.years, end_dt.month, end_dt.day)
    start_date = start_dt.isoformat()
    end_date = end_dt.isoformat()

    pending = []
    cached_count = 0
    for item in districts:
        if not args.refresh and os.path.exists(cache_file_for(item)):
            cached_count += 1
        else:
            pending.append(item)

    pending = order_with_priority(pending)
    if args.limit > 0:
        pending = pending[: args.limit]

    print(
        f"Total districts: {len(districts)} | Already cached: {cached_count} | "
        f"To fetch now: {len(pending)} ({start_date} to {end_date})",
        flush=True,
    )

    fetched_now = 0
    failed = []
    quota_stopped = False
    batch_size = max(1, min(args.batch_size, 11))
    last_cost_per_item = 53.0

    for idx in range(0, len(pending), batch_size):
        batch = pending[idx : idx + batch_size]
        try:
            results, headers = fetch_batch(batch, start_date, end_date)
            if len(results) != len(batch):
                raise RuntimeError("Mismatched batch length in Open-Meteo response")
            for district_entry, api_item in zip(batch, results):
                save_district_weather(district_entry, api_item)
                fetched_now += 1
            cost_raw = headers.get("X-RateLimit-Cost")
            if cost_raw:
                try:
                    last_cost_per_item = float(cost_raw) / max(1, len(batch))
                except ValueError:
                    pass
            done_total = cached_count + fetched_now
            print(
                f"Progress: {min(idx + batch_size, len(pending))}/{len(pending)} "
                f"processed (total cached: {done_total}/{len(districts)})",
                flush=True,
            )
            remaining_batches = len(pending) - (idx + batch_size)
            if remaining_batches > 0:
                next_len = min(batch_size, remaining_batches)
                wait_for_rate_window(headers, last_cost_per_item * next_len + 10.0)
                time.sleep(args.delay)
        except Exception as exc:
            msg = str(exc)
            print(f"Stopped batch at index {idx}: {msg}", flush=True)
            if "quota reached" in msg.lower():
                quota_stopped = True
                break
            for district_entry in batch:
                try:
                    single, headers = fetch_batch([district_entry], start_date, end_date)
                    save_district_weather(district_entry, single[0])
                    fetched_now += 1
                    wait_for_rate_window(headers, last_cost_per_item + 5.0)
                except Exception as inner_exc:
                    inner_msg = str(inner_exc)
                    if "quota reached" in inner_msg.lower():
                        quota_stopped = True
                        break
                    failed.append(
                        {
                            "state": district_entry["state"],
                            "district": district_entry["district"],
                            "error": inner_msg,
                        }
                    )
                time.sleep(args.delay)
            if quota_stopped:
                break

    print(
        f"Completed weather fetch. Newly fetched: {fetched_now} | "
        f"Total cached: {cached_count + fetched_now}/{len(districts)} | Failed: {len(failed)}",
        flush=True,
    )
    if quota_stopped:
        print(
            "Quota pause: re-run python ml_pipeline/fetch_weather.py later to resume seamlessly from cache.",
            flush=True,
        )
    if failed:
        print("Failed districts:", flush=True)
        for item in failed:
            print(f"  - {item['state']} / {item['district']}: {item['error']}", flush=True)


if __name__ == "__main__":
    main()
