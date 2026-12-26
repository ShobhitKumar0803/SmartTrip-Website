"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { ArrowLeft, CheckCircle2, Database, Image as ImageIcon, Smartphone } from "lucide-react";

export default function FlutterWebParityPage() {
  const [hasFlutterWebBundle, setHasFlutterWebBundle] = useState(false);

  useEffect(() => {
    fetch("/flutter-web/index.html", { method: "HEAD" })
      .then((res) => {
        if (res.ok) {
          setHasFlutterWebBundle(true);
        }
      })
      .catch(() => {});
  }, []);

  return (
    <div className="mx-auto max-w-4xl space-y-6">
      <div className="flex items-center gap-3">
        <Link
          href="/profile"
          className="flex h-10 w-10 items-center justify-center rounded-full border border-line bg-surface text-teal hover:bg-mint"
        >
          <ArrowLeft className="h-5 w-5" />
        </Link>
        <div>
          <h1 className="text-2xl font-extrabold tracking-tight text-ink">
            Flutter Mobile & Web Parity
          </h1>
          <p className="text-xs text-muted">
            Shared Firebase project (smarttrip-india-2026), ML scoring & seasonal media API
          </p>
        </div>
      </div>

      {hasFlutterWebBundle ? (
        <div className="overflow-hidden rounded-card border border-line bg-surface shadow-card">
          <div className="flex items-center justify-between border-b border-line bg-mint px-4 py-2.5">
            <span className="text-xs font-extrabold text-teal">
              Embedded Flutter Web Artifact (/flutter-web/index.html)
            </span>
            <a
              href="/flutter-web/index.html"
              target="_blank"
              rel="noopener noreferrer"
              className="text-xs font-bold text-teal underline"
            >
              Open full tab
            </a>
          </div>
          <iframe
            src="/flutter-web/index.html"
            title="SmartTrip India Flutter Web"
            className="h-[620px] w-full border-0"
          />
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
          <div className="rounded-card border border-line bg-surface p-5 shadow-card">
            <Smartphone className="h-6 w-6 text-teal" />
            <h2 className="mt-3 text-sm font-extrabold text-ink">
              Flutter / Dart Mobile App
            </h2>
            <p className="mt-1 text-xs leading-relaxed text-muted">
              Preserved in lib/ with identical 11 core destinations, scoreForMonth,
              tempForMonth, and Firestore users/&#123;uid&#125; schema.
            </p>
          </div>

          <div className="rounded-card border border-line bg-surface p-5 shadow-card">
            <Database className="h-6 w-6 text-teal" />
            <h2 className="mt-3 text-sm font-extrabold text-ink">
              Scikit-learn + Pandas ML
            </h2>
            <p className="mt-1 text-xs leading-relaxed text-muted">
              252 Indian districts across 27 states/UTs scored from 5-year Open-Meteo
              daily climatology via MinMaxScaler.
            </p>
          </div>

          <div className="rounded-card border border-line bg-surface p-5 shadow-card">
            <ImageIcon className="h-6 w-6 text-teal" />
            <h2 className="mt-3 text-sm font-extrabold text-ink">
              Weather-Aware Image API
            </h2>
            <p className="mt-1 text-xs leading-relaxed text-muted">
              Connected to smarttrip-india-image-api.onrender.com with local
              photo_cache fallback and seasonal Jan/Jul/Oct buckets.
            </p>
          </div>
        </div>
      )}

      <div className="rounded-card border border-line bg-surface p-5 shadow-card">
        <h3 className="text-sm font-extrabold text-ink">
          Contract Parity Checklist
        </h3>
        <ul className="mt-3 space-y-2 text-xs text-muted">
          <li className="flex items-center gap-2">
            <CheckCircle2 className="h-4 w-4 text-good-ring" />
            <span>Manali (Oct) consistent across Explore (22°C · 92/100), AI Chat, and Build Itinerary</span>
          </li>
          <li className="flex items-center gap-2">
            <CheckCircle2 className="h-4 w-4 text-good-ring" />
            <span>Semantic suitability pills: Good (80+), Moderate (72–79), Avoid (&lt;72)</span>
          </li>
          <li className="flex items-center gap-2">
            <CheckCircle2 className="h-4 w-4 text-good-ring" />
            <span>Server-side Gemini proxy via Express /api/ai/chat & /api/ai/itinerary with offline fallback</span>
          </li>
        </ul>
      </div>
    </div>
  );
}
