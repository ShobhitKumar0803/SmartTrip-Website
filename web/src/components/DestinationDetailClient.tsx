"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  AlertTriangle,
  ArrowLeft,
  ArrowLeftRight,
  CalendarPlus,
  Cloud,
  Heart,
  MapPin,
  Minus,
  PartyPopper,
  Plus,
  Sun,
  X,
} from "lucide-react";
import { DestinationArtwork } from "@/components/DestinationArtwork";
import { GoogleMapView } from "@/components/GoogleMapView";
import { SuitabilityRing } from "@/components/ScoreBadge";
import { useSmartTrip } from "@/components/SmartTripProvider";
import { WeatherChart } from "@/components/WeatherChart";
import {
  MONTHS,
  getScoreStyle,
  scoreForMonth,
  tempForMonth,
} from "@/lib/catalog";
import { MonthCode } from "@/types/smarttrip";

export function DestinationDetailClient({
  destinationId,
}: {
  destinationId: string;
}) {
  const router = useRouter();
  const {
    destinationById,
    selectedMonth,
    isSaved,
    toggleSaved,
    addToCompare,
    addTrip,
    setAdvisoriesOpen,
    displayTemp,
    displayShortTemp,
    displayBudget,
    getPhotoForDestination,
  } = useSmartTrip();

  const destination = destinationById(destinationId);
  const score = scoreForMonth(destination, selectedMonth);
  const tempC = tempForMonth(destination, selectedMonth);
  const saved = isSaved(destination.id);

  const [tripModalOpen, setTripModalOpen] = useState(false);
  const [tripMonth, setTripMonth] = useState<MonthCode>(
    selectedMonth ?? destination.bestMonth
  );
  const [tripDays, setTripDays] = useState(4);
  const [tripNote, setTripNote] = useState("");
  const [tripSavedBanner, setTripSavedBanner] = useState(false);

  const breakdownRows = [
    { label: "Weather Comfort", value: destination.breakdown.weatherComfort },
    { label: "Crowd Level", value: destination.breakdown.crowdLevel },
    { label: "Event Activity", value: destination.breakdown.eventActivity },
    { label: "Budget Fit", value: destination.breakdown.budgetFit },
  ];

  return (
    <div className="space-y-6">
      <div className="relative h-64 overflow-hidden rounded-hero shadow-card sm:h-80">
        <DestinationArtwork
          scene={destination.scene}
          imageUrl={getPhotoForDestination(destination, selectedMonth)}
          alt={`${destination.name}, ${destination.state}`}
          className="h-full w-full"
        />
        <div
          className="absolute inset-0"
          style={{
            background:
              "linear-gradient(180deg, rgba(0,0,0,0.34) 0%, rgba(0,0,0,0) 45%, rgba(8,43,54,0.9) 100%)",
          }}
        />
        <div className="absolute inset-x-4 top-4 flex items-center justify-between">
          <button
            type="button"
            aria-label="Back"
            onClick={() => router.back()}
            className="flex h-10 w-10 items-center justify-center rounded-full bg-white text-teal shadow-md hover:bg-mint"
          >
            <ArrowLeft className="h-5 w-5" />
          </button>

          <div className="flex items-center gap-2">
            <Link
              href={`/map?selected=${destination.id}`}
              aria-label="View on map"
              className="flex h-10 w-10 items-center justify-center rounded-full bg-white text-teal shadow-md hover:bg-mint"
            >
              <MapPin className="h-5 w-5" />
            </Link>
            <button
              type="button"
              aria-label={saved ? "Remove from saved" : "Save destination"}
              onClick={() => toggleSaved(destination.id)}
              className="flex h-10 w-10 items-center justify-center rounded-full bg-white text-teal shadow-md hover:bg-mint"
            >
              <Heart
                className={`h-5 w-5 ${saved ? "fill-amber text-amber" : "text-teal"}`}
              />
            </button>
          </div>
        </div>

        <div className="absolute inset-x-5 bottom-5">
          <p className="text-xs font-bold uppercase tracking-[0.14em] text-[#E3F1ED]">
            {destination.state}, INDIA
          </p>
          <h1 className="mt-1 text-3xl font-extrabold tracking-tight text-white sm:text-4xl">
            {destination.name}
          </h1>
          <p className="mt-0.5 text-sm font-medium text-[#E3F1ED]">
            {destination.categories[0]} escape · Best{" "}
            {destination.bestDatesWindow}
          </p>
        </div>
      </div>

      {tripSavedBanner ? (
        <div className="flex items-center justify-between rounded-control border border-good-ring/40 bg-good-bg px-4 py-2.5 text-xs font-bold text-good-text">
          <span>{destination.name} added to Planned Trips!</span>
          <Link href="/saved" className="underline">
            View in Saved
          </Link>
        </div>
      ) : null}

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        <div className="space-y-5 lg:col-span-7">
          <div className="flex items-center justify-between gap-4 rounded-card border border-line bg-surface p-5 shadow-card">
            <div className="space-y-1.5">
              <h2 className="text-lg font-extrabold text-ink">
                Seasonal suitability{" "}
                {selectedMonth ? `(${selectedMonth})` : ""}
              </h2>
              <p className="text-sm leading-relaxed text-muted">
                {destination.description}
              </p>
            </div>
            <SuitabilityRing score={score} size={74} />
          </div>

          <div className="grid grid-cols-2 divide-y divide-line rounded-card border border-line bg-surface shadow-card sm:grid-cols-4 sm:divide-x sm:divide-y-0">
            <div className="p-4 text-center">
              <p className="text-[11px] font-semibold text-muted">Avg temp</p>
              <p className="mt-1 text-sm font-extrabold text-ink">
                {displayTemp(tempC)}
              </p>
            </div>
            <div className="p-4 text-center">
              <p className="text-[11px] font-semibold text-muted">Rain risk</p>
              <p className="mt-1 text-sm font-extrabold text-ink">
                {destination.rainRisk}
              </p>
            </div>
            <div className="p-4 text-center">
              <p className="text-[11px] font-semibold text-muted">Crowds</p>
              <p className="mt-1 text-sm font-extrabold text-ink">
                {destination.crowdLevel}
              </p>
            </div>
            <div className="p-4 text-center">
              <p className="text-[11px] font-semibold text-muted">Budget</p>
              <p className="mt-1 text-sm font-extrabold text-ink">
                {displayBudget(destination.idealBudgetInr)}
              </p>
            </div>
          </div>

          <div className="rounded-card border border-line bg-surface p-5 shadow-card">
            <h3 className="text-base font-extrabold text-ink">
              Suitability breakdown
            </h3>
            <div className="mt-4 space-y-3">
              {breakdownRows.map((row) => {
                const st = getScoreStyle(row.value);
                return (
                  <div key={row.label}>
                    <div className="flex items-center justify-between text-xs">
                      <span className="font-semibold text-ink">
                        {row.label}
                      </span>
                      <span
                        className="font-extrabold"
                        style={{ color: st.text }}
                      >
                        {row.value}/100
                      </span>
                    </div>
                    <div className="mt-1.5 h-2 w-full overflow-hidden rounded-full bg-ringtrack">
                      <div
                        className="h-full rounded-full"
                        style={{
                          width: `${row.value}%`,
                          backgroundColor: st.ring,
                        }}
                      />
                    </div>
                  </div>
                );
              })}
            </div>
          </div>

          <WeatherChart
            history={destination.monthlyHistory}
            highlightMonth={selectedMonth ?? destination.bestMonth}
          />
        </div>

        <div className="space-y-5 lg:col-span-5">
          <div className="rounded-card border border-line bg-surface p-5 shadow-card">
            <div className="flex items-center gap-2">
              <h3 className="text-base font-extrabold text-ink">
                7-day forecast
              </h3>
              <span className="rounded-full bg-mint px-2.5 py-0.5 text-[11px] font-bold text-teal">
                Sample
              </span>
            </div>
            <div className="no-scrollbar mt-3 flex gap-2 overflow-x-auto pb-1">
              {destination.forecast.map((day, idx) => (
                <div
                  key={day.dayLabel}
                  className={`flex w-20 shrink-0 flex-col items-center justify-between gap-2 rounded-control border py-3 ${
                    idx === 0
                      ? "border-teal bg-mint"
                      : "border-line bg-canvas/50"
                  }`}
                >
                  <span
                    className={`text-xs font-bold ${
                      idx === 0 ? "text-teal" : "text-muted"
                    }`}
                  >
                    {day.dayLabel}
                  </span>
                  {day.isSunny ? (
                    <Sun className="h-5 w-5 text-amber" />
                  ) : (
                    <Cloud className="h-5 w-5 text-teal" />
                  )}
                  <span className="text-sm font-extrabold text-ink">
                    {displayShortTemp(day.tempC)}
                  </span>
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-card border border-line bg-surface p-5 shadow-card">
            <h3 className="text-base font-extrabold text-ink">
              Local festivals & events
            </h3>
            <ul className="mt-3 space-y-2.5">
              {destination.festivals.map((event) => (
                <li
                  key={event}
                  className="flex items-center gap-2.5 text-xs font-semibold text-ink"
                >
                  <PartyPopper className="h-4 w-4 shrink-0 text-teal" />
                  <span>{event}</span>
                </li>
              ))}
            </ul>
          </div>

          <button
            type="button"
            onClick={() => setAdvisoriesOpen(true)}
            className="flex w-full items-start gap-3 rounded-card border border-amber/40 bg-moderate-bg p-4 text-left transition-colors hover:bg-moderate-bg/80"
          >
            <AlertTriangle className="mt-0.5 h-5 w-5 shrink-0 text-moderate-text" />
            <div>
              <p className="text-xs font-bold text-moderate-text">
                {destination.advisoryText}
              </p>
              <p className="mt-1 text-xs font-extrabold text-moderate-text underline">
                Check current travel advisories &gt;
              </p>
            </div>
          </button>

          <GoogleMapView
            destinations={[destination]}
            selectedId={destination.id}
            heightClass="h-64"
            singleZoom
          />

          <div className="flex gap-3">
            <button
              type="button"
              onClick={() => {
                addToCompare(destination.id);
                router.push("/compare");
              }}
              className="inline-flex flex-1 items-center justify-center gap-2 rounded-control border border-line bg-surface py-3 text-sm font-bold text-teal hover:bg-mint"
            >
              <ArrowLeftRight className="h-4 w-4" />
              <span>Compare</span>
            </button>
            <button
              type="button"
              onClick={() => setTripModalOpen(true)}
              className="inline-flex flex-1 items-center justify-center gap-2 rounded-control bg-teal py-3 text-sm font-bold text-white hover:bg-teal-hover"
            >
              <CalendarPlus className="h-4 w-4" />
              <span>Add to Trip</span>
            </button>
          </div>
        </div>
      </div>

      {tripModalOpen ? (
        <div
          className="fixed inset-0 z-50 flex items-end justify-center bg-black/45 p-0 sm:items-center sm:p-4"
          role="dialog"
          aria-modal="true"
          onClick={() => setTripModalOpen(false)}
        >
          <div
            className="w-full max-w-md rounded-t-hero bg-surface p-5 shadow-elevated sm:rounded-hero"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-extrabold text-ink">
                Plan trip to {destination.name}
              </h2>
              <button
                type="button"
                onClick={() => setTripModalOpen(false)}
                className="flex h-8 w-8 items-center justify-center rounded-full bg-mint text-teal"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <div className="mt-4 space-y-3">
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-bold text-ink">
                    Travel month
                  </label>
                  <select
                    value={tripMonth}
                    onChange={(e) => setTripMonth(e.target.value as MonthCode)}
                    className="w-full rounded-control border border-line bg-canvas px-3 py-2 text-sm font-semibold"
                  >
                    {MONTHS.map((m) => (
                      <option key={m} value={m}>
                        {m}
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="mb-1 block text-xs font-bold text-ink">
                    Days
                  </label>
                  <div className="flex items-center justify-between rounded-control border border-line bg-canvas px-2 py-1">
                    <button
                      type="button"
                      onClick={() => setTripDays((d) => Math.max(1, d - 1))}
                      className="p-1 text-teal"
                    >
                      <Minus className="h-4 w-4" />
                    </button>
                    <span className="text-sm font-extrabold">{tripDays} d</span>
                    <button
                      type="button"
                      onClick={() => setTripDays((d) => Math.min(14, d + 1))}
                      className="p-1 text-teal"
                    >
                      <Plus className="h-4 w-4" />
                    </button>
                  </div>
                </div>
              </div>

              <div>
                <label className="mb-1 block text-xs font-bold text-ink">
                  Trip note (optional)
                </label>
                <input
                  type="text"
                  value={tripNote}
                  onChange={(e) => setTripNote(e.target.value)}
                  placeholder="E.g. Book sunrise cab or lakeside stay"
                  className="w-full rounded-control border border-line bg-canvas px-3 py-2 text-sm"
                />
              </div>

              <button
                type="button"
                onClick={() => {
                  addTrip({
                    destination,
                    month: tripMonth,
                    daysCount: tripDays,
                    note: tripNote,
                  });
                  setTripModalOpen(false);
                  setTripSavedBanner(true);
                }}
                className="w-full rounded-control bg-teal py-3 text-sm font-bold text-white hover:bg-teal-hover"
              >
                Save to Planned Trips
              </button>
            </div>
          </div>
        </div>
      ) : null}
    </div>
  );
}
