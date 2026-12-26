"use client";

import { useEffect, useRef, useState } from "react";
import { ExternalLink, MapPin } from "lucide-react";
import { useSmartTrip } from "@/components/SmartTripProvider";
import { getScoreStyle, scoreForMonth } from "@/lib/catalog";
import { Destination } from "@/types/smarttrip";

interface GoogleMapLike {
  panTo: (pos: { lat: number; lng: number }) => void;
  setZoom: (zoom: number) => void;
}

interface GoogleMapsGlobal {
  maps?: {
    Map: new (
      el: HTMLElement,
      opts: {
        center: { lat: number; lng: number };
        zoom: number;
        mapTypeControl?: boolean;
        streetViewControl?: boolean;
      }
    ) => GoogleMapLike;
    Marker: new (opts: {
      position: { lat: number; lng: number };
      map: GoogleMapLike;
      title: string;
      label?: { text: string; color: string; fontWeight: string; fontSize: string };
    }) => {
      addListener: (event: string, cb: () => void) => void;
      setMap: (map: GoogleMapLike | null) => void;
    };
  };
}

export function GoogleMapView({
  destinations,
  selectedId,
  onSelect,
  heightClass = "h-[380px]",
  singleZoom = false,
}: {
  destinations: Destination[];
  selectedId: string;
  onSelect?: (id: string) => void;
  heightClass?: string;
  singleZoom?: boolean;
}) {
  const { selectedMonth } = useSmartTrip();
  const mapsKey = (process.env.NEXT_PUBLIC_GOOGLE_MAPS_API_KEY || "").trim();
  const mapRef = useRef<HTMLDivElement | null>(null);
  const [mapsReady, setMapsReady] = useState(false);
  const [mapsFailed, setMapsFailed] = useState(false);

  const selected =
    destinations.find((d) => d.id === selectedId) || destinations[0];

  useEffect(() => {
    if (!mapsKey || typeof window === "undefined") {
      return;
    }
    const g = (window as unknown as { google?: GoogleMapsGlobal }).google;
    if (g?.maps?.Map) {
      setMapsReady(true);
      return;
    }
    const existing = document.getElementById("smarttrip-google-maps-script");
    if (existing) {
      existing.addEventListener("load", () => setMapsReady(true));
      existing.addEventListener("error", () => setMapsFailed(true));
      return;
    }
    const script = document.createElement("script");
    script.id = "smarttrip-google-maps-script";
    script.src = `https://maps.googleapis.com/maps/api/js?key=${encodeURIComponent(mapsKey)}`;
    script.async = true;
    script.defer = true;
    script.onload = () => setMapsReady(true);
    script.onerror = () => setMapsFailed(true);
    document.head.appendChild(script);
  }, [mapsKey]);

  useEffect(() => {
    if (!mapsReady || !mapRef.current || !selected) {
      return;
    }
    const g = (window as unknown as { google?: GoogleMapsGlobal }).google;
    if (!g?.maps?.Map || !g.maps.Marker) {
      setMapsFailed(true);
      return;
    }
    try {
      const map = new g.maps.Map(mapRef.current, {
        center: { lat: selected.latitude, lng: selected.longitude },
        zoom: singleZoom ? 9 : 5,
        mapTypeControl: false,
        streetViewControl: false,
      });
      const markers = destinations.map((dest) => {
        const score = scoreForMonth(dest, selectedMonth);
        const marker = new g.maps!.Marker({
          position: { lat: dest.latitude, lng: dest.longitude },
          map,
          title: `${dest.name} (${score}/100)`,
          label: {
            text: String(score),
            color: "#FFFFFF",
            fontWeight: "700",
            fontSize: "11px",
          },
        });
        marker.addListener("click", () => {
          onSelect?.(dest.id);
        });
        return marker;
      });
      return () => {
        markers.forEach((m) => m.setMap(null));
      };
    } catch {
      setMapsFailed(true);
    }
  }, [mapsReady, destinations, selected, selectedMonth, singleZoom, onSelect]);

  const useGoogleMaps = Boolean(mapsKey && mapsReady && !mapsFailed);
  const externalMapHref = selected
    ? `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(`${selected.name}, ${selected.state}, India`)}`
    : "https://www.google.com/maps";

  return (
    <div className="overflow-hidden rounded-card border border-line bg-[#E7F0F0] shadow-card">
      <div className={`relative w-full ${heightClass}`}>
        {useGoogleMaps ? (
          <div ref={mapRef} className="h-full w-full" />
        ) : (
          <div className="relative h-full w-full overflow-hidden bg-[#E7F0F0]">
            <svg
              viewBox="0 0 600 480"
              preserveAspectRatio="xMidYMid slice"
              className="h-full w-full"
              aria-label="Interactive India travel weather map"
            >
              {[1, 2, 3, 4, 5].map((n) => (
                <g key={n}>
                  <line
                    x1={0}
                    y1={n * 80}
                    x2={600}
                    y2={n * 80}
                    stroke="#CEDFDF"
                    strokeWidth={1}
                  />
                  <line
                    x1={n * 100}
                    y1={0}
                    x2={n * 100}
                    y2={480}
                    stroke="#CEDFDF"
                    strokeWidth={1}
                  />
                </g>
              ))}
              <path
                d="M225 40 L295 45 L335 90 L315 130 L395 150 L465 138 L495 182 L442 224 L420 272 L365 325 L312 405 L278 446 L245 415 L215 340 L175 275 L145 225 L168 176 L142 135 L192 98 Z"
                fill="#F8F6E9"
                stroke="#9EBBB2"
                strokeWidth={2.5}
                strokeLinejoin="round"
              />
              <path
                d="M170 215 Q295 205 425 220"
                fill="none"
                stroke="#C5D7CB"
                strokeWidth={1.5}
                strokeDasharray="6 6"
              />
              <path
                d="M268 70 Q282 230 284 425"
                fill="none"
                stroke="#C5D7CB"
                strokeWidth={1.5}
                strokeDasharray="6 6"
              />
              <text
                x="56"
                y="340"
                fill="#647465"
                fontSize="12"
                fontWeight="700"
                letterSpacing="2"
              >
                ARABIAN SEA
              </text>
              <text
                x="418"
                y="340"
                fill="#647465"
                fontSize="12"
                fontWeight="700"
                letterSpacing="2"
              >
                BAY OF BENGAL
              </text>
            </svg>

            {destinations.map((dest) => {
              const score = scoreForMonth(dest, selectedMonth);
              const style = getScoreStyle(score);
              const isSelected = selected?.id === dest.id;
              return (
                <button
                  key={dest.id}
                  type="button"
                  onClick={() => onSelect?.(dest.id)}
                  style={{
                    left: `${Math.min(90, Math.max(8, dest.mapX * 100))}%`,
                    top: `${Math.min(86, Math.max(8, dest.mapY * 100))}%`,
                  }}
                  className="absolute -translate-x-1/2 -translate-y-1/2 flex flex-col items-center gap-1 focus:outline-none"
                >
                  <span
                    className={`flex items-center justify-center rounded-full font-extrabold text-white shadow-md transition-transform ${
                      isSelected
                        ? "h-10 w-10 scale-110 ring-4 ring-teal"
                        : "h-8 w-8 border-2 border-white hover:scale-105"
                    } text-xs`}
                    style={{ backgroundColor: style.ring }}
                  >
                    {score}
                  </span>
                  <span
                    className={`rounded-full px-2 py-0.5 text-[10px] font-bold shadow-sm ${
                      isSelected
                        ? "bg-teal text-white"
                        : "bg-white/95 text-ink"
                    }`}
                  >
                    {dest.name}
                  </span>
                </button>
              );
            })}
          </div>
        )}

        <div className="absolute left-3 top-3 rounded-full border border-line bg-surface/95 px-2.5 py-1 text-[11px] font-bold text-teal shadow-sm">
          {useGoogleMaps ? "Google Maps · Live" : "India Weather Map · Offline-Ready"}
        </div>

        <a
          href={externalMapHref}
          target="_blank"
          rel="noopener noreferrer"
          className="absolute right-3 top-3 inline-flex items-center gap-1 rounded-full border border-line bg-surface/95 px-2.5 py-1 text-[11px] font-bold text-teal shadow-sm hover:bg-mint"
        >
          <MapPin className="h-3.5 w-3.5" />
          <span>Open in Google Maps</span>
          <ExternalLink className="h-3 w-3" />
        </a>
      </div>

      <div className="flex flex-wrap items-center justify-center gap-4 border-t border-line bg-surface px-4 py-2.5 text-[11px] font-bold text-muted">
        <span className="inline-flex items-center gap-1.5">
          <span className="h-2.5 w-2.5 rounded-full bg-good-ring" />
          Good (80+)
        </span>
        <span className="inline-flex items-center gap-1.5">
          <span className="h-2.5 w-2.5 rounded-full bg-moderate-ring" />
          Moderate (72–79)
        </span>
        <span className="inline-flex items-center gap-1.5">
          <span className="h-2.5 w-2.5 rounded-full bg-avoid-ring" />
          Avoid (&lt;72)
        </span>
      </div>
    </div>
  );
}
