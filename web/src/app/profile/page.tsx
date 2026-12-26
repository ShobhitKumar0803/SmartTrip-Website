"use client";

import Link from "next/link";
import { LogIn, LogOut, Smartphone, User } from "lucide-react";
import { useSmartTrip } from "@/components/SmartTripProvider";
import { FILTER_CATEGORIES } from "@/lib/catalog";
import { CategoryFilter } from "@/types/smarttrip";

export default function ProfilePage() {
  const {
    user,
    travelPreferences,
    togglePreference,
    useFahrenheit,
    setUseFahrenheit,
    weatherAlertsEnabled,
    setWeatherAlertsEnabled,
    advisoryNotificationsEnabled,
    setAdvisoryNotificationsEnabled,
    setAuthModalOpen,
    logout,
  } = useSmartTrip();

  const preferenceOptions = FILTER_CATEGORIES.filter(
    (c): c is Exclude<CategoryFilter, "All"> => c !== "All"
  );

  return (
    <div className="mx-auto max-w-3xl space-y-6">
      <div>
        <h1 className="text-2xl font-extrabold tracking-tight text-ink sm:text-3xl">
          Profile & settings
        </h1>
        <p className="mt-0.5 text-sm text-muted">
          Make SmartTrip India yours.
        </p>
      </div>

      <div className="flex flex-wrap items-center justify-between gap-4 rounded-card border border-line bg-surface p-5 shadow-card">
        <div className="flex items-center gap-3.5">
          <div className="flex h-12 w-12 items-center justify-center rounded-full bg-mint text-teal">
            <User className="h-6 w-6" />
          </div>
          <div>
            <div className="flex items-center gap-2">
              <h2 className="text-base font-extrabold text-ink">{user.name}</h2>
              <span
                className={`rounded-full px-2.5 py-0.5 text-[11px] font-extrabold ${
                  user.isGuest
                    ? "bg-moderate-bg text-moderate-text"
                    : "bg-good-bg text-good-text"
                }`}
              >
                {user.isGuest ? "Guest" : "Synced"}
              </span>
            </div>
            <p className="text-xs text-muted">{user.email}</p>
          </div>
        </div>

        {user.isGuest ? (
          <button
            type="button"
            onClick={() => setAuthModalOpen(true)}
            className="inline-flex items-center gap-2 rounded-control bg-teal px-4 py-2.5 text-xs font-bold text-white hover:bg-teal-hover"
          >
            <LogIn className="h-4 w-4" />
            <span>Sign in / Sync</span>
          </button>
        ) : (
          <button
            type="button"
            onClick={() => void logout()}
            className="inline-flex items-center gap-2 rounded-control border border-line bg-surface px-4 py-2.5 text-xs font-bold text-avoid-text hover:bg-avoid-bg"
          >
            <LogOut className="h-4 w-4" />
            <span>Log out</span>
          </button>
        )}
      </div>

      <section className="space-y-2.5">
        <h3 className="text-base font-extrabold text-ink">Travel preferences</h3>
        <div className="flex flex-wrap gap-2 rounded-card border border-line bg-surface p-4 shadow-card">
          {preferenceOptions.map((tag) => {
            const active = travelPreferences.includes(tag);
            return (
              <button
                key={tag}
                type="button"
                onClick={() => togglePreference(tag)}
                className={`rounded-full border px-3.5 py-1.5 text-xs font-bold transition-colors ${
                  active
                    ? "border-teal bg-teal text-white"
                    : "border-line bg-canvas text-ink hover:bg-mint"
                }`}
              >
                {tag}
              </button>
            );
          })}
        </div>
      </section>

      <section className="space-y-2.5">
        <h3 className="text-base font-extrabold text-ink">Settings</h3>
        <div className="divide-y divide-line rounded-card border border-line bg-surface shadow-card">
          <div className="flex items-center justify-between gap-4 p-4">
            <div>
              <p className="text-sm font-bold text-ink">Temperature unit</p>
              <p className="text-xs text-muted">
                Applies across Explore, Detail, Compare & AI Planner
              </p>
            </div>
            <div className="flex gap-1.5">
              <button
                type="button"
                onClick={() => setUseFahrenheit(false)}
                className={`rounded-lg px-3 py-1.5 text-xs font-extrabold ${
                  !useFahrenheit
                    ? "bg-teal text-white"
                    : "border border-line bg-canvas text-muted"
                }`}
              >
                °C
              </button>
              <button
                type="button"
                onClick={() => setUseFahrenheit(true)}
                className={`rounded-lg px-3 py-1.5 text-xs font-extrabold ${
                  useFahrenheit
                    ? "bg-teal text-white"
                    : "border border-line bg-canvas text-muted"
                }`}
              >
                °F
              </button>
            </div>
          </div>

          <div className="flex items-center justify-between p-4">
            <span className="text-sm font-bold text-ink">Currency</span>
            <span className="text-xs font-extrabold text-teal">INR (₹)</span>
          </div>

          <label className="flex cursor-pointer items-center justify-between gap-4 p-4">
            <div>
              <p className="text-sm font-bold text-ink">Weather alerts</p>
              <p className="text-xs text-muted">
                Sudden rain & chill shifts on saved trips
              </p>
            </div>
            <input
              type="checkbox"
              checked={weatherAlertsEnabled}
              onChange={(e) => setWeatherAlertsEnabled(e.target.checked)}
              className="h-5 w-5 accent-teal"
            />
          </label>

          <label className="flex cursor-pointer items-center justify-between gap-4 p-4">
            <div>
              <p className="text-sm font-bold text-ink">
                Advisory notifications
              </p>
              <p className="text-xs text-muted">
                Highway updates & festival crowd warnings
              </p>
            </div>
            <input
              type="checkbox"
              checked={advisoryNotificationsEnabled}
              onChange={(e) =>
                setAdvisoryNotificationsEnabled(e.target.checked)
              }
              className="h-5 w-5 accent-teal"
            />
          </label>
        </div>
      </section>

      <Link
        href="/flutter-web"
        className="flex items-center justify-between rounded-card border border-line bg-mint/60 p-4 transition-colors hover:bg-mint"
      >
        <div className="flex items-center gap-3">
          <Smartphone className="h-5 w-5 text-teal" />
          <div>
            <p className="text-sm font-extrabold text-teal">
              Flutter Mobile & Shared API Parity
            </p>
            <p className="text-xs text-muted">
              Inspect mobile contracts, ML pipeline (252 districts) & Image API
            </p>
          </div>
        </div>
        <span className="text-xs font-extrabold text-teal">Open &gt;</span>
      </Link>
    </div>
  );
}
