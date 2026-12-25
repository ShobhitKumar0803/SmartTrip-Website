import argparse
import json
import os

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
SCORES_JSON_PATH = os.path.join(BASE_DIR, "output", "india_district_scores.json")

POPULAR_ALIASES = {
    "manali": ("Himachal Pradesh", "Kullu"),
    "spiti": ("Himachal Pradesh", "Lahaul & Spiti"),
    "goa": ("Goa", "North Goa"),
    "cherrapunji": ("Meghalaya", "East Khasi Hills"),
    "mawsynram": ("Meghalaya", "East Khasi Hills"),
    "munnar": ("Kerala", "Idukki"),
    "coorg": ("Karnataka", "Kodagu"),
    "alleppey": ("Kerala", "Alappuzha"),
    "rishikesh": ("Uttarakhand", "Dehradun"),
    "andaman": ("Andaman and Nicobar Islands", "South Andaman"),
    "ooty": ("Tamil Nadu", "The Nilgiris"),
}


def load_scores():
    if not os.path.exists(SCORES_JSON_PATH):
        raise FileNotFoundError(
            f"Missing {SCORES_JSON_PATH}. Run train_and_score.py first."
        )
    with open(SCORES_JSON_PATH, "r", encoding="utf-8") as f:
        return json.load(f)


def find_district(records, query):
    cleaned = query.strip().lower()
    if cleaned in POPULAR_ALIASES:
        target_state, target_dist = POPULAR_ALIASES[cleaned]
        for rec in records:
            if (
                rec["state"].lower() == target_state.lower()
                and rec["district"].lower() == target_dist.lower()
            ):
                return rec

    for rec in records:
        if rec["district"].lower() == cleaned:
            return rec

    matches = [rec for rec in records if cleaned in rec["district"].lower()]
    if matches:
        return matches[0]

    state_matches = [rec for rec in records if cleaned in rec["state"].lower()]
    if state_matches:
        return state_matches[0]

    return None


def month_entry(record, month_num):
    for m in record["monthly_scores"]:
        if m["month"] == month_num:
            return m
    raise ValueError(f"Month {month_num} missing for {record['district']}")


def print_district_report(record, query_label=None):
    header = record["district"]
    if query_label and query_label.strip().lower() != record["district"].lower():
        header = f"{record['district']} (matched from '{query_label}')"

    print("=" * 76)
    print(f"District: {header}")
    print(
        f"State: {record['state']} | Terrain: {record['terrain_type']} | "
        f"Coords: ({record['latitude']}, {record['longitude']})"
    )
    print("-" * 76)
    print(
        f"{'Month':<7} {'Avg Temp':>10} {'Rainfall':>11} "
        f"{'Rainy Days':>12} {'Score':>8}  {'Label'}"
    )
    print("-" * 76)
    for m in record["monthly_scores"]:
        print(
            f"{m['month_name']:<7} "
            f"{m['avg_temp_c']:>8.1f}°C "
            f"{m['avg_rainfall_mm']:>8.1f} mm "
            f"{m['rainy_days_ratio']:>10.1f}% "
            f"{m['suitability_score']:>8.1f}  "
            f"{m['label']}"
        )

    ranked = sorted(
        record["monthly_scores"],
        key=lambda x: x["suitability_score"],
        reverse=True,
    )
    best_3 = ", ".join(f"{m['month_name']} ({m['suitability_score']})" for m in ranked[:3])
    worst_3 = ", ".join(f"{m['month_name']} ({m['suitability_score']})" for m in ranked[-3:])
    print("-" * 76)
    print(f"Top 3 Best Months:   {best_3}")
    print(f"Worst 3 Avoid Months:{worst_3}")
    print("=" * 76)


def run_benchmark_assertions(records):
    checks = []

    goa = find_district(records, "Goa")
    assert goa is not None, "Goa record not found"
    goa_winter = sum(month_entry(goa, m)["suitability_score"] for m in (12, 1, 2)) / 3.0
    goa_jul = month_entry(goa, 7)["suitability_score"]
    assert goa_winter > goa_jul + 15.0, (
        f"Goa Dec-Feb ({goa_winter:.1f}) should beat Jul ({goa_jul:.1f})"
    )
    checks.append(f"PASS: Goa Dec-Feb ({goa_winter:.1f}) >> Jul ({goa_jul:.1f})")

    for city in ("Jaipur", "Bhopal"):
        rec = find_district(records, city)
        assert rec is not None, f"{city} record not found"
        winter = sum(month_entry(rec, m)["suitability_score"] for m in (11, 12, 1, 2)) / 4.0
        may = month_entry(rec, 5)["suitability_score"]
        assert winter > may + 10.0, (
            f"{city} Nov-Feb ({winter:.1f}) should beat May ({may:.1f})"
        )
        checks.append(f"PASS: {city} Nov-Feb ({winter:.1f}) > May ({may:.1f})")

    for hill in ("Leh", "Spiti", "Manali"):
        rec = find_district(records, hill)
        assert rec is not None, f"{hill} record not found"
        warm = sum(month_entry(rec, m)["suitability_score"] for m in (6, 7, 8, 9)) / 4.0
        jan = month_entry(rec, 1)["suitability_score"]
        assert warm > jan + 10.0, (
            f"{hill} Jun-Sep ({warm:.1f}) should beat Jan ({jan:.1f})"
        )
        checks.append(f"PASS: {hill} Jun-Sep ({warm:.1f}) > Jan ({jan:.1f})")

    for wet_place in ("Cherrapunji", "Alleppey"):
        rec = find_district(records, wet_place)
        assert rec is not None, f"{wet_place} record not found"
        monsoon_rain = sum(month_entry(rec, m)["avg_rainfall_mm"] for m in (6, 7, 8)) / 3.0
        monsoon_score = sum(month_entry(rec, m)["suitability_score"] for m in (6, 7, 8)) / 3.0
        assert monsoon_rain >= 200.0 and monsoon_score < 70.0, (
            f"{wet_place} Jun-Aug rain ({monsoon_rain:.1f}mm) score ({monsoon_score:.1f}) mismatch"
        )
        checks.append(
            f"PASS: {wet_place} Jun-Aug rain {monsoon_rain:.1f} mm/mo, score {monsoon_score:.1f}"
        )

    print("\nBENCHMARK SANITY CHECKS:")
    for line in checks:
        print(f"  {line}")


def main():
    parser = argparse.ArgumentParser(
        description="Inspect SmartTrip India district weather suitability scores."
    )
    parser.add_argument(
        "--district",
        type=str,
        default=None,
        help="District or destination name to inspect.",
    )
    parser.add_argument(
        "--verify-only",
        action="store_true",
        help="Run benchmark assertions without interactive prompt.",
    )
    args = parser.parse_args()

    records = load_scores()

    if args.district:
        rec = find_district(records, args.district)
        if rec is None:
            print(f"No matching district found for '{args.district}'.")
        else:
            print_district_report(rec, args.district)
        run_benchmark_assertions(records)
        return

    run_benchmark_assertions(records)
    if args.verify_only:
        return

    print("\nInteractive District Search (type 'quit' to exit):")
    while True:
        query = input("Enter district name: ").strip()
        if not query or query.lower() in ("q", "quit", "exit"):
            break
        rec = find_district(records, query)
        if rec is None:
            print(f"No matching district found for '{query}'.")
        else:
            print_district_report(rec, query)


if __name__ == "__main__":
    main()
