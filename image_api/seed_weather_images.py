import io
import json
import re
from pathlib import Path
from urllib.parse import quote

import requests
from PIL import Image, ImageDraw, ImageFilter

BASE_DIR = Path(__file__).resolve().parent
CACHE_PATH = BASE_DIR / "photo_cache.json"
MEDIA_DIR = BASE_DIR / "media"
PLACES_DIR = MEDIA_DIR / "places"
WEATHER_DIR = MEDIA_DIR / "weather"
USER_AGENT = "SmartTripIndiaImageAPI/1.0 (https://smarttrip.in; contact@smarttrip.in)"
WIKI_SUMMARY_BASE = "https://en.wikipedia.org/api/rest_v1/page/summary/"
COMMONS_API_URL = "https://commons.wikimedia.org/w/api.php"

PLACE_ALIASES = {
    "andaman": ["Havelock Island", "Radhanagar Beach", "Andaman Islands"],
}

SEASONAL_QUERIES = {
    "manali": {
        "snow": ["Manali winter snow", "Solang Valley snow", "Rohtang Pass snow"],
        "rain": ["Manali monsoon green valley", "Kullu valley green hills"],
    },
    "leh": {
        "snow": ["Leh winter snow Ladakh", "Khardung La snow"],
    },
    "darjeeling": {
        "snow": ["Darjeeling Kanchenjunga winter", "Darjeeling Himalayan Railway"],
        "fog": ["Darjeeling tea garden mist", "Darjeeling fog hills"],
    },
    "munnar": {
        "fog": ["Munnar tea plantation mist", "Munnar hills fog"],
        "rain": ["Munnar waterfalls monsoon Kerala", "Attukad Waterfalls Munnar"],
    },
    "coorg": {
        "fog": ["Coorg coffee plantation mist", "Tadiandamol mist"],
        "rain": ["Abbey Falls Coorg", "Coorg monsoon Western Ghats"],
    },
    "udaipur": {
        "rain": ["Lake Pichola Udaipur monsoon", "Sajjangarh Monsoon Palace Udaipur"],
    },
    "jaipur": {
        "rain": ["Jal Mahal Jaipur monsoon", "Amber Fort Jaipur clouds"],
    },
    "goa": {
        "rain": ["Goa monsoon green coastline", "Dudhsagar Falls Goa"],
    },
    "alleppey": {
        "rain": ["Alleppey backwaters monsoon", "Kerala backwaters rain"],
    },
    "rishikesh": {
        "rain": ["Rishikesh Ganga valley clouds", "Laxman Jhula Rishikesh"],
    },
    "andaman": {
        "rain": ["Andaman tropical rain island", "Havelock Island clouds"],
    },
}

WEATHER_SEARCHES = {
    "clear": ["Radhanagar Beach sunny India", "Pangong Tso clear sky"],
    "rain": ["Western Ghats monsoon clouds India", "Kerala monsoon rain"],
    "snow": ["Solang Valley snow Himachal", "Himalayas snow peak India"],
    "fog": ["Munnar tea gardens mist", "Nilgiri hills fog India"],
    "default": ["Taj Mahal Agra sunrise", "Hawa Mahal Jaipur"],
}

WEATHER_PALETTES = {
    "clear": ((23, 97, 116), (244, 162, 97), (255, 223, 155)),
    "rain": ((28, 59, 77), (76, 119, 133), (168, 198, 207)),
    "snow": ((32, 74, 96), (178, 213, 227), (242, 249, 252)),
    "fog": ((51, 86, 94), (166, 195, 192), (225, 237, 235)),
    "default": ((15, 76, 92), (95, 168, 165), (244, 162, 97)),
}


def slugify_place(place):
    cleaned = re.sub(r"[^a-z0-9]+", "_", place.strip().lower()).strip("_")
    return cleaned or "place"


def _download_bytes(url):
    headers = {"User-Agent": USER_AGENT}
    resp = requests.get(url, headers=headers, timeout=15)
    if resp.status_code != 200 or not resp.content:
        return None
    return resp.content


def _save_resized_jpeg(raw_bytes, dest_path, max_width=900):
    dest_path.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(io.BytesIO(raw_bytes)) as img:
        rgb = img.convert("RGB")
        if rgb.width > max_width:
            ratio = max_width / float(rgb.width)
            new_height = max(1, int(rgb.height * ratio))
            rgb = rgb.resize((max_width, new_height), Image.Resampling.LANCZOS)
        rgb.save(dest_path, format="JPEG", quality=85, optimize=True)


def _generate_fallback_weather_jpeg(bucket, dest_path, width=900, height=540):
    dest_path.parent.mkdir(parents=True, exist_ok=True)
    top_rgb, bottom_rgb, accent_rgb = WEATHER_PALETTES.get(
        bucket,
        WEATHER_PALETTES["default"],
    )
    img = Image.new("RGB", (width, height))
    draw = ImageDraw.Draw(img)
    for y in range(height):
        t = y / float(max(1, height - 1))
        r = int(top_rgb[0] * (1 - t) + bottom_rgb[0] * t)
        g = int(top_rgb[1] * (1 - t) + bottom_rgb[1] * t)
        b = int(top_rgb[2] * (1 - t) + bottom_rgb[2] * t)
        draw.line([(0, y), (width, y)], fill=(r, g, b))

    draw.ellipse(
        [width * 0.66, height * 0.14, width * 0.84, height * 0.44],
        fill=accent_rgb,
    )
    ridge_color = tuple(max(0, int(c * 0.55)) for c in top_rgb)
    draw.polygon(
        [
            (0, int(height * 0.72)),
            (int(width * 0.24), int(height * 0.48)),
            (int(width * 0.52), int(height * 0.66)),
            (int(width * 0.78), int(height * 0.42)),
            (width, int(height * 0.64)),
            (width, height),
            (0, height),
        ],
        fill=ridge_color,
    )
    img = img.filter(ImageFilter.GaussianBlur(radius=1.2))
    img.save(dest_path, format="JPEG", quality=85, optimize=True)


def _search_wikimedia_image(query_text):
    headers = {"User-Agent": USER_AGENT, "Accept": "application/json"}
    params = {
        "action": "query",
        "generator": "search",
        "gsrsearch": query_text,
        "gsrnamespace": 6,
        "gsrlimit": 6,
        "prop": "imageinfo",
        "iiprop": "url|size|mime",
        "iiurlwidth": 900,
        "format": "json",
    }
    try:
        resp = requests.get(
            COMMONS_API_URL,
            params=params,
            headers=headers,
            timeout=10,
        )
        if resp.status_code != 200:
            return None
        pages = resp.json().get("query", {}).get("pages", {})
        if not isinstance(pages, dict):
            return None
        for page in sorted(pages.values(), key=lambda p: p.get("index", 999)):
            info_list = page.get("imageinfo") or []
            if not info_list:
                continue
            info = info_list[0]
            mime = str(info.get("mime", "")).lower()
            if mime not in ("image/jpeg", "image/png", "image/webp"):
                continue
            url = info.get("thumburl") or info.get("url")
            width = info.get("thumbwidth") or info.get("width") or 0
            height = info.get("thumbheight") or info.get("height") or 0
            if url and width >= 320 and height >= 180 and width >= height * 0.85:
                return url
    except Exception:
        return None
    return None


def _search_wikipedia_summary(term):
    headers = {"User-Agent": USER_AGENT, "Accept": "application/json"}
    url = f"{WIKI_SUMMARY_BASE}{quote(term.replace(' ', '_'))}"
    try:
        resp = requests.get(url, headers=headers, timeout=8)
        if resp.status_code != 200:
            return None
        payload = resp.json()
        thumb = payload.get("thumbnail") or {}
        orig = payload.get("originalimage") or {}
        return thumb.get("source") or orig.get("source")
    except Exception:
        return None


def seed_all(download_remote=True):
    PLACES_DIR.mkdir(parents=True, exist_ok=True)
    WEATHER_DIR.mkdir(parents=True, exist_ok=True)

    cache_data = {}
    if CACHE_PATH.exists():
        with open(CACHE_PATH, "r", encoding="utf-8") as f:
            loaded = json.load(f)
            if isinstance(loaded, dict):
                cache_data = loaded

    seeded_places = []
    for raw_key, entry in cache_data.items():
        if not isinstance(entry, dict):
            continue
        place_part = raw_key.split("|", 1)[0].strip()
        slug = slugify_place(place_part)
        target_path = PLACES_DIR / f"{slug}.jpg"
        if target_path.exists() and target_path.stat().st_size > 1024:
            seeded_places.append(target_path.name)
            continue

        candidate_urls = []
        cached_url = entry.get("imageUrl")
        if cached_url:
            candidate_urls.append(cached_url)
        for alias in PLACE_ALIASES.get(place_part.lower(), []):
            if download_remote:
                wiki_url = _search_wikipedia_summary(alias)
                if wiki_url:
                    candidate_urls.append(wiki_url)

        saved = False
        if download_remote:
            for url in candidate_urls:
                try:
                    raw_bytes = _download_bytes(url)
                    if raw_bytes:
                        _save_resized_jpeg(raw_bytes, target_path)
                        seeded_places.append(target_path.name)
                        saved = True
                        break
                except Exception:
                    continue
        if not saved:
            _generate_fallback_weather_jpeg("default", target_path)
            seeded_places.append(target_path.name)

    for slug, buckets in SEASONAL_QUERIES.items():
        base_file = PLACES_DIR / f"{slug}.jpg"
        for bucket, queries in buckets.items():
            variant_path = PLACES_DIR / f"{slug}_{bucket}.jpg"
            if variant_path.exists() and variant_path.stat().st_size > 1024:
                continue
            saved = False
            if download_remote:
                for q in queries:
                    url = _search_wikimedia_image(q)
                    if not url:
                        continue
                    try:
                        raw_bytes = _download_bytes(url)
                        if raw_bytes:
                            _save_resized_jpeg(raw_bytes, variant_path)
                            saved = True
                            break
                    except Exception:
                        continue
            if not saved:
                if base_file.exists() and base_file.stat().st_size > 1024:
                    with open(base_file, "rb") as src:
                        _save_resized_jpeg(src.read(), variant_path)
                else:
                    _generate_fallback_weather_jpeg(bucket, variant_path)

    seeded_weather = []
    for bucket, queries in WEATHER_SEARCHES.items():
        target_path = WEATHER_DIR / f"{bucket}.jpg"
        if target_path.exists() and target_path.stat().st_size > 1024:
            seeded_weather.append(target_path.name)
            continue
        saved = False
        if download_remote:
            for q in queries:
                url = _search_wikimedia_image(q)
                if not url:
                    continue
                try:
                    raw_bytes = _download_bytes(url)
                    if raw_bytes:
                        _save_resized_jpeg(raw_bytes, target_path)
                        seeded_weather.append(target_path.name)
                        saved = True
                        break
                except Exception:
                    continue
        if not saved:
            _generate_fallback_weather_jpeg(bucket, target_path)
            seeded_weather.append(target_path.name)

    return {"places": seeded_places, "weather": seeded_weather}


if __name__ == "__main__":
    summary = seed_all(download_remote=True)
    print(json.dumps(summary, indent=2))
