import photoCacheRaw from "@/data/photo_cache.json";
import { weatherBucketForMonth } from "@/lib/catalog";
import { Destination, MonthCode } from "@/types/smarttrip";

const DEFAULT_IMAGE_API_URL = "https://smarttrip-india-image-api.onrender.com";
const LOCAL_STORAGE_KEY = "smarttrip_web_photo_cache_v2";

interface CachedSeedEntry {
  imageUrl?: string;
  source?: string;
}

const seedCache = photoCacheRaw as Record<string, CachedSeedEntry>;
const memoryCache = new Map<string, string>();
let storageHydrated = false;

function getImageApiBaseUrl(): string {
  const configured = (
    process.env.NEXT_PUBLIC_IMAGE_API_BASE_URL || DEFAULT_IMAGE_API_URL
  )
    .trim()
    .replace(/\/+$/, "");
  return configured;
}

function hydrateStorageCache(): void {
  if (storageHydrated || typeof window === "undefined") {
    return;
  }
  storageHydrated = true;
  try {
    const raw = window.localStorage.getItem(LOCAL_STORAGE_KEY);
    if (!raw) {
      return;
    }
    const parsed = JSON.parse(raw) as Record<string, unknown>;
    for (const [k, v] of Object.entries(parsed)) {
      if (typeof v === "string" && v.startsWith("http")) {
        memoryCache.set(k, v);
      }
    }
  } catch {
  }
}

function persistStorageCache(): void {
  if (typeof window === "undefined") {
    return;
  }
  try {
    const obj: Record<string, string> = {};
    memoryCache.forEach((v, k) => {
      obj[k] = v;
    });
    window.localStorage.setItem(LOCAL_STORAGE_KEY, JSON.stringify(obj));
  } catch {
  }
}

export function cacheKeyForPhoto(
  place: string,
  state?: string,
  weather?: string,
  month?: string
): string {
  return `${place.trim().toLowerCase()}|${(state || "").trim().toLowerCase()}|${(weather || "").trim().toLowerCase()}|${(month || "").trim().toLowerCase()}`;
}

export function getSeededFallbackPhotoUrl(
  place: string,
  state?: string
): string | null {
  const p = place.trim().toLowerCase();
  const s = (state || "").trim().toLowerCase();
  const exact = seedCache[`${p}|${s}`];
  if (exact?.imageUrl) {
    return exact.imageUrl;
  }
  for (const [k, val] of Object.entries(seedCache)) {
    if (k.startsWith(`${p}|`) && val?.imageUrl) {
      return val.imageUrl;
    }
  }
  return null;
}

function normalizeImageUrl(rawUrl: string, baseUrl: string): string {
  const trimmed = rawUrl.trim();
  if (trimmed.startsWith("/")) {
    return `${baseUrl}${trimmed}`;
  }
  return trimmed;
}

export interface BatchPhotoResponse {
  urls: Record<string, string>;
  source: "live" | "cache" | "fallback";
  error?: string;
}

export async function fetchBatchDestinationPhotos(
  destinations: Destination[],
  month?: MonthCode | null,
  timeoutMs = 7000
): Promise<BatchPhotoResponse> {
  if (destinations.length === 0) {
    return { urls: {}, source: "cache" };
  }
  hydrateStorageCache();

  const resolved: Record<string, string> = {};
  const missing: {
    id: string;
    place: string;
    state: string;
    weather: string;
    month: string;
    key: string;
  }[] = [];

  for (const dest of destinations) {
    const bucket = month ? weatherBucketForMonth(dest, month) : "";
    const m = month || "";
    const key = cacheKeyForPhoto(dest.name, dest.state, bucket, m);
    const cached = memoryCache.get(key);
    if (cached) {
      resolved[dest.id] = cached;
      continue;
    }
    missing.push({
      id: dest.id,
      place: dest.name,
      state: dest.state,
      weather: bucket,
      month: m,
      key,
    });
  }

  if (missing.length === 0) {
    return { urls: resolved, source: "cache" };
  }

  const baseUrl = getImageApiBaseUrl();
  const itemsParam = missing
    .map((t) =>
      !t.weather && !t.month
        ? `${t.place}|${t.state}`
        : `${t.place}|${t.state}|${t.weather}|${t.month}`
    )
    .join(",");

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);

  try {
    const apiBase = (process.env.NEXT_PUBLIC_API_BASE_URL || "")
      .trim()
      .replace(/\/+$/, "");
    const targetUrl = apiBase
      ? `${apiBase}/api/photos/batch?items=${encodeURIComponent(itemsParam)}`
      : `${baseUrl}/api/photos/batch?items=${encodeURIComponent(itemsParam)}`;

    const res = await fetch(targetUrl, {
      signal: controller.signal,
      headers: { Accept: "application/json" },
    });
    clearTimeout(timer);

    if (!res.ok) {
      throw new Error(`Image API returned HTTP ${res.status}`);
    }
    const payload = (await res.json()) as {
      results?: Array<{ imageUrl?: string }>;
    };
    const results = payload.results || [];
    let updated = false;
    for (let i = 0; i < results.length && i < missing.length; i += 1) {
      const rawUrl = results[i]?.imageUrl || "";
      const url = normalizeImageUrl(rawUrl, baseUrl);
      if (url.startsWith("http")) {
        memoryCache.set(missing[i].key, url);
        resolved[missing[i].id] = url;
        updated = true;
      }
    }
    if (updated) {
      persistStorageCache();
      return { urls: resolved, source: "live" };
    }
  } catch (err) {
    clearTimeout(timer);
    for (const item of missing) {
      const seeded = getSeededFallbackPhotoUrl(item.place, item.state);
      if (seeded) {
        resolved[item.id] = seeded;
      }
    }
    const reason =
      err instanceof Error && err.name === "AbortError"
        ? "Image API timed out (Render cold start); showing cached & illustrated scenes."
        : "Image API unavailable; showing cached & illustrated scenes.";
    return { urls: resolved, source: "fallback", error: reason };
  }

  for (const item of missing) {
    const seeded = getSeededFallbackPhotoUrl(item.place, item.state);
    if (seeded) {
      resolved[item.id] = seeded;
    }
  }
  return {
    urls: resolved,
    source: Object.keys(resolved).length > 0 ? "cache" : "fallback",
  };
}
