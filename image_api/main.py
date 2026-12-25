import json
import os
import re
import threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Optional
from urllib.parse import quote

import requests
from fastapi import FastAPI, Query, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

BASE_DIR = Path(__file__).resolve().parent
CACHE_PATH = BASE_DIR / "photo_cache.json"
MEDIA_DIR = BASE_DIR / "media"
PLACES_DIR = MEDIA_DIR / "places"
WEATHER_DIR = MEDIA_DIR / "weather"
USER_AGENT = "SmartTripIndiaImageAPI/1.0 (https://smarttrip.in; contact@smarttrip.in)"
WIKI_SUMMARY_BASE = "https://en.wikipedia.org/api/rest_v1/page/summary/"
COMMONS_API_URL = "https://commons.wikimedia.org/w/api.php"

PLACES_DIR.mkdir(parents=True, exist_ok=True)
WEATHER_DIR.mkdir(parents=True, exist_ok=True)

PLACE_ALIASES = {
    "andaman": ["Havelock Island", "Radhanagar Beach", "Andaman Islands"],
}

SNOW_PLACES = {"manali", "leh", "darjeeling", "shimla", "srinagar", "kargil"}
FOG_PLACES = {"munnar", "coorg", "darjeeling", "nainital"}
RAIN_SHADOW_PLACES = {"leh", "kargil"}

VALID_WEATHERS = {"clear", "rain", "snow", "fog", "default"}

SKIP_KEYWORDS = (
    ".svg",
    "icon",
    "logo",
    "flag",
    "map",
    "locator",
    "blank",
    "coat_of_arms",
    "emblem",
    "seal",
    "diagram",
    "chart",
    "symbol",
    "wikivoyage",
)


class CachedStaticFiles(StaticFiles):
    async def get_response(self, path: str, scope):
        response = await super().get_response(path, scope)
        if response.status_code == 200:
            response.headers["Cache-Control"] = "public, max-age=86400"
        return response


app = FastAPI(title="SmartTrip India Image API", version="2.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.mount("/media", CachedStaticFiles(directory=str(MEDIA_DIR)), name="media")

_cache_lock = threading.Lock()


def _load_cache():
    if not CACHE_PATH.exists():
        return {}
    try:
        with open(CACHE_PATH, "r", encoding="utf-8") as f:
            data = json.load(f)
            if isinstance(data, dict):
                return data
    except Exception:
        pass
    return {}


def _save_cache(cache_data):
    temp_path = CACHE_PATH.with_suffix(".tmp")
    with open(temp_path, "w", encoding="utf-8") as f:
        json.dump(cache_data, f, ensure_ascii=False, indent=2)
    os.replace(temp_path, CACHE_PATH)


_photo_cache = _load_cache()


def _slugify(value):
    cleaned = re.sub(r"[^a-z0-9]+", "_", value.strip().lower()).strip("_")
    return cleaned


def _cache_key(place, state):
    p = " ".join(place.strip().lower().split())
    s = " ".join((state or "").strip().lower().split())
    return f"{p}|{s}"


def derive_weather_bucket(
    place="",
    weather=None,
    month=None,
    rain_mm=None,
    temp_c=None,
):
    if weather:
        w = weather.strip().lower()
        if w in VALID_WEATHERS:
            return w
        if any(k in w for k in ("snow", "chill", "cold", "frost")):
            return "snow"
        if any(k in w for k in ("rain", "monsoon", "shower", "storm")):
            return "rain"
        if any(k in w for k in ("fog", "mist", "haze", "cloud")):
            return "fog"
        if any(k in w for k in ("sun", "clear", "dry", "warm", "bright")):
            return "clear"

    if temp_c is not None and temp_c <= 5.0:
        return "snow"
    if rain_mm is not None and rain_mm >= 140.0:
        return "rain"
    if rain_mm is not None and rain_mm >= 60.0 and temp_c is not None and temp_c <= 20.0:
        return "fog"

    if month:
        m = month.strip()[:3].lower()
        slug = _slugify(place)
        if m in ("dec", "jan", "feb") and slug in SNOW_PLACES:
            return "snow"
        if m in ("jun", "jul", "aug", "sep") and slug not in RAIN_SHADOW_PLACES:
            return "rain"
        if m in ("oct", "nov") and slug in FOG_PLACES:
            return "fog"
        if m in ("dec", "jan") and slug in FOG_PLACES:
            return "fog"
        return "clear"

    return "default"


def _build_media_url(request, relative_path):
    if request is None:
        return f"/media/{relative_path}"
    forwarded_proto = request.headers.get("x-forwarded-proto")
    forwarded_host = request.headers.get("x-forwarded-host") or request.headers.get("host")
    if forwarded_host:
        scheme = forwarded_proto or request.url.scheme
        return f"{scheme}://{forwarded_host}/media/{relative_path}"
    base = str(request.base_url).rstrip("/")
    return f"{base}/media/{relative_path}"


def _resolve_local_media(place, bucket, request, weather_requested):
    slug = _slugify(place)
    if slug:
        if weather_requested and bucket != "default":
            variant = PLACES_DIR / f"{slug}_{bucket}.jpg"
            if variant.exists() and variant.stat().st_size > 0:
                return _build_media_url(request, f"places/{variant.name}"), f"local-place-{bucket}"

        place_file = PLACES_DIR / f"{slug}.jpg"
        if place_file.exists() and place_file.stat().st_size > 0:
            if weather_requested and bucket in ("snow", "rain", "fog"):
                weather_file = WEATHER_DIR / f"{bucket}.jpg"
                if weather_file.exists() and weather_file.stat().st_size > 0:
                    return _build_media_url(request, f"places/{place_file.name}"), "local-place"
            return _build_media_url(request, f"places/{place_file.name}"), "local-place"

    if weather_requested and bucket in VALID_WEATHERS:
        weather_file = WEATHER_DIR / f"{bucket}.jpg"
        if weather_file.exists() and weather_file.stat().st_size > 0:
            return _build_media_url(request, f"weather/{weather_file.name}"), f"local-weather-{bucket}"

    default_file = WEATHER_DIR / "default.jpg"
    if default_file.exists() and default_file.stat().st_size > 0:
        return _build_media_url(request, "weather/default.jpg"), "local-default"

    return None, "none"


def _is_clean_photo_url(url, width=None, height=None):
    if not url or not isinstance(url, str):
        return False
    lower = url.lower()
    if not (lower.startswith("http://") or lower.startswith("https://")):
        return False
    for kw in SKIP_KEYWORDS:
        if kw in lower:
            return False
    if width is not None and height is not None:
        if width < 300 or height < 180:
            return False
        if width < height * 0.9:
            return False
    return True


def _pick_wikipedia_image(payload):
    if not isinstance(payload, dict):
        return None
    if payload.get("type") == "disambiguation":
        return None
    thumb = payload.get("thumbnail")
    orig = payload.get("originalimage")

    if isinstance(thumb, dict):
        t_src = thumb.get("source")
        t_w = thumb.get("width")
        t_h = thumb.get("height")
        if _is_clean_photo_url(t_src, t_w, t_h) and (t_w or 0) >= 320:
            return t_src

    if isinstance(orig, dict):
        o_src = orig.get("source")
        o_w = orig.get("width")
        o_h = orig.get("height")
        if _is_clean_photo_url(o_src, o_w, o_h):
            return o_src

    if isinstance(thumb, dict):
        t_src = thumb.get("source")
        t_w = thumb.get("width")
        t_h = thumb.get("height")
        if _is_clean_photo_url(t_src, t_w, t_h):
            return t_src

    return None


def _query_wikipedia(place, state):
    headers = {"User-Agent": USER_AGENT, "Accept": "application/json"}
    aliases = PLACE_ALIASES.get(place.strip().lower(), [])
    candidates = [place.strip()]
    candidates.extend(aliases)
    if state and state.strip():
        candidates.append(f"{place.strip()}, {state.strip()}")
    candidates.append(f"{place.strip()} tourism")

    seen = set()
    for term in candidates:
        normalized = term.lower()
        if not normalized or normalized in seen:
            continue
        seen.add(normalized)
        url = f"{WIKI_SUMMARY_BASE}{quote(term.replace(' ', '_'))}"
        try:
            resp = requests.get(url, headers=headers, timeout=8)
            if resp.status_code != 200:
                continue
            data = resp.json()
            chosen = _pick_wikipedia_image(data)
            if chosen:
                return chosen
        except Exception:
            continue
    return None


def _query_wikimedia(place, state):
    headers = {"User-Agent": USER_AGENT, "Accept": "application/json"}
    aliases = PLACE_ALIASES.get(place.strip().lower(), [])
    search_place = aliases[0] if aliases else place.strip()
    query_parts = [search_place]
    if state and state.strip() and state.strip().lower() != place.strip().lower():
        query_parts.append(state.strip())
    query_parts.append("India")
    params = {
        "action": "query",
        "generator": "search",
        "gsrsearch": " ".join(query_parts),
        "gsrnamespace": 6,
        "gsrlimit": 10,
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

        best_url = None
        best_score = -1.0
        sorted_pages = sorted(
            pages.values(),
            key=lambda p: p.get("index", 999),
        )
        for page in sorted_pages:
            info_list = page.get("imageinfo") or []
            if not info_list:
                continue
            info = info_list[0]
            mime = str(info.get("mime", "")).lower()
            if mime not in ("image/jpeg", "image/png", "image/webp"):
                continue
            thumb_url = info.get("thumburl") or info.get("url")
            width = info.get("thumbwidth") or info.get("width")
            height = info.get("thumbheight") or info.get("height")
            if not _is_clean_photo_url(thumb_url, width, height):
                continue
            ratio = (width or 1) / max(1, (height or 1))
            if ratio >= 1.15:
                score = 2.0 + min(ratio, 2.0)
            else:
                score = ratio
            if score > best_score:
                best_score = score
                best_url = thumb_url
        return best_url
    except Exception:
        return None


def resolve_place_photo(
    place,
    state="",
    weather=None,
    month=None,
    rain_mm=None,
    temp_c=None,
    request=None,
):
    clean_place = place.strip()
    clean_state = (state or "").strip()
    weather_requested = any(
        v is not None and str(v).strip() != ""
        for v in (weather, month, rain_mm, temp_c)
    )
    bucket = derive_weather_bucket(
        place=clean_place,
        weather=weather,
        month=month,
        rain_mm=rain_mm,
        temp_c=temp_c,
    )

    if not clean_place:
        return {
            "place": clean_place,
            "state": clean_state,
            "weather": bucket,
            "imageUrl": None,
            "source": "none",
        }

    local_url, local_source = _resolve_local_media(
        clean_place,
        bucket,
        request,
        weather_requested,
    )
    if local_url and local_source != "local-default":
        return {
            "place": clean_place,
            "state": clean_state,
            "weather": bucket,
            "imageUrl": local_url,
            "source": local_source,
        }

    key = _cache_key(clean_place, clean_state)
    with _cache_lock:
        cached = _photo_cache.get(key)
    if isinstance(cached, dict) and cached.get("imageUrl"):
        return {
            "place": clean_place,
            "state": clean_state,
            "weather": bucket,
            "imageUrl": cached["imageUrl"],
            "source": "cache",
        }

    wiki_url = _query_wikipedia(clean_place, clean_state)
    if wiki_url:
        with _cache_lock:
            _photo_cache[key] = {"imageUrl": wiki_url, "source": "wikipedia"}
            _save_cache(_photo_cache)
        return {
            "place": clean_place,
            "state": clean_state,
            "weather": bucket,
            "imageUrl": wiki_url,
            "source": "wikipedia",
        }

    commons_url = _query_wikimedia(clean_place, clean_state)
    if commons_url:
        with _cache_lock:
            _photo_cache[key] = {"imageUrl": commons_url, "source": "wikimedia"}
            _save_cache(_photo_cache)
        return {
            "place": clean_place,
            "state": clean_state,
            "weather": bucket,
            "imageUrl": commons_url,
            "source": "wikimedia",
        }

    if local_url:
        return {
            "place": clean_place,
            "state": clean_state,
            "weather": bucket,
            "imageUrl": local_url,
            "source": local_source,
        }

    return {
        "place": clean_place,
        "state": clean_state,
        "weather": bucket,
        "imageUrl": None,
        "source": "none",
    }


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/api/photo")
def get_photo(
    request: Request,
    place: str = Query(..., min_length=1),
    state: Optional[str] = Query(default=""),
    weather: Optional[str] = Query(default=None),
    month: Optional[str] = Query(default=None),
    rain_mm: Optional[float] = Query(default=None),
    temp_c: Optional[float] = Query(default=None),
):
    return resolve_place_photo(
        place,
        state or "",
        weather=weather,
        month=month,
        rain_mm=rain_mm,
        temp_c=temp_c,
        request=request,
    )


@app.get("/api/photos/batch")
def get_photos_batch(
    request: Request,
    items: str = Query(..., min_length=1),
    weather: Optional[str] = Query(default=None),
    month: Optional[str] = Query(default=None),
):
    parsed = []
    for raw_item in items.split(","):
        cleaned = raw_item.strip()
        if not cleaned:
            continue
        parts = [part.strip() for part in cleaned.split("|")]
        place = parts[0]
        state = parts[1] if len(parts) > 1 else ""
        item_weather = parts[2] if len(parts) > 2 and parts[2] else weather
        item_month = parts[3] if len(parts) > 3 and parts[3] else month
        parsed.append((place, state, item_weather, item_month))

    with ThreadPoolExecutor(max_workers=4) as executor:
        results = list(
            executor.map(
                lambda entry: resolve_place_photo(
                    entry[0],
                    entry[1],
                    weather=entry[2],
                    month=entry[3],
                    request=request,
                ),
                parsed,
            )
        )
    return {"results": results}
