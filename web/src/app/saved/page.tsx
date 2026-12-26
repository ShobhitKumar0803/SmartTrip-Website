"use client";

import { useState } from "react";
import Link from "next/link";
import { Edit3, Heart, Luggage, Trash2, X } from "lucide-react";
import { DestinationArtwork } from "@/components/DestinationArtwork";
import { DestinationRowCard } from "@/components/DestinationCards";
import { useSmartTrip } from "@/components/SmartTripProvider";
import { TripPlan } from "@/types/smarttrip";

export default function SavedPage() {
  const {
    savedDestinations,
    toggleSaved,
    plannedTrips,
    updateTripNote,
    removeTrip,
    destinationById,
    displayBudget,
    getPhotoForDestination,
  } = useSmartTrip();

  const [tab, setTab] = useState<"places" | "trips">("places");
  const [editingTrip, setEditingTrip] = useState<TripPlan | null>(null);
  const [noteDraft, setNoteDraft] = useState("");

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-extrabold tracking-tight text-ink sm:text-3xl">
            Saved & trips
          </h1>
          <p className="mt-0.5 text-sm text-muted">
            Keep your next Indian getaway close.
          </p>
        </div>

        <div className="flex w-full rounded-control bg-track p-1 sm:w-auto sm:min-w-[300px]">
          <button
            type="button"
            onClick={() => setTab("places")}
            className={`flex-1 rounded-[9px] px-4 py-2 text-xs font-bold transition-colors ${
              tab === "places"
                ? "bg-surface text-teal shadow-sm"
                : "text-muted hover:text-ink"
            }`}
          >
            Saved Places ({savedDestinations.length})
          </button>
          <button
            type="button"
            onClick={() => setTab("trips")}
            className={`flex-1 rounded-[9px] px-4 py-2 text-xs font-bold transition-colors ${
              tab === "trips"
                ? "bg-surface text-teal shadow-sm"
                : "text-muted hover:text-ink"
            }`}
          >
            Planned Trips ({plannedTrips.length})
          </button>
        </div>
      </div>

      {tab === "places" ? (
        savedDestinations.length === 0 ? (
          <div className="flex flex-col items-center rounded-card border border-line bg-surface p-10 text-center shadow-card">
            <Heart className="h-9 w-9 text-muted" />
            <h2 className="mt-3 text-base font-extrabold text-ink">
              No saved places yet
            </h2>
            <p className="mt-1 text-xs text-muted">
              Tap the heart icon on any destination to shortlist it here.
            </p>
            <Link
              href="/"
              className="mt-4 rounded-control bg-teal px-4 py-2.5 text-xs font-bold text-white hover:bg-teal-hover"
            >
              Explore destinations
            </Link>
          </div>
        ) : (
          <div className="grid grid-cols-1 gap-3 md:grid-cols-2 lg:grid-cols-3">
            {savedDestinations.map((dest) => (
              <DestinationRowCard
                key={dest.id}
                destination={dest}
                trailing={
                  <button
                    type="button"
                    aria-label={`Remove ${dest.name}`}
                    onClick={() => toggleSaved(dest.id)}
                    className="flex h-8 w-8 items-center justify-center rounded-full bg-canvas text-muted hover:bg-avoid-bg hover:text-avoid-text"
                  >
                    <X className="h-4 w-4" />
                  </button>
                }
              />
            ))}
          </div>
        )
      ) : plannedTrips.length === 0 ? (
        <div className="flex flex-col items-center rounded-card border border-line bg-surface p-10 text-center shadow-card">
          <Luggage className="h-9 w-9 text-muted" />
          <h2 className="mt-3 text-base font-extrabold text-ink">
            No planned trips yet
          </h2>
          <p className="mt-1 text-xs text-muted">
            Add a trip from any destination page or generate one in AI Planner.
          </p>
          <Link
            href="/planner"
            className="mt-4 rounded-control bg-teal px-4 py-2.5 text-xs font-bold text-white hover:bg-teal-hover"
          >
            Open AI Planner
          </Link>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          {plannedTrips.map((trip) => {
            const dest = destinationById(trip.destinationId);
            return (
              <div
                key={trip.id}
                className="rounded-card border border-line bg-surface p-4 shadow-card"
              >
                <div className="flex items-center justify-between gap-3">
                  <Link
                    href={`/destinations/${dest.id}`}
                    className="flex min-w-0 flex-1 items-center gap-3"
                  >
                    <DestinationArtwork
                      scene={dest.scene}
                      imageUrl={getPhotoForDestination(dest, trip.month)}
                      alt={trip.destinationName}
                      className="h-14 w-14 shrink-0 rounded-control"
                    />
                    <div className="min-w-0">
                      <h3 className="truncate text-[15px] font-extrabold text-ink">
                        {trip.destinationName} ({trip.daysCount}d)
                      </h3>
                      <p className="truncate text-xs text-muted">
                        {trip.dateRangeLabel} · {trip.travelStyle} ·{" "}
                        {displayBudget(trip.budgetInr)}
                      </p>
                    </div>
                  </Link>
                  <span className="shrink-0 rounded-full bg-good-bg px-2.5 py-1 text-[11px] font-extrabold text-good-text">
                    Planned
                  </span>
                </div>

                {trip.note ? (
                  <div className="mt-3 rounded-lg border border-line bg-canvas p-2.5 text-xs text-ink">
                    {trip.note}
                  </div>
                ) : null}

                <div className="mt-3 flex items-center justify-end gap-2">
                  <button
                    type="button"
                    onClick={() => {
                      setEditingTrip(trip);
                      setNoteDraft(trip.note);
                    }}
                    className="inline-flex items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-xs font-bold text-teal hover:bg-mint"
                  >
                    <Edit3 className="h-3.5 w-3.5" />
                    <span>{trip.note ? "Edit note" : "Add note"}</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => removeTrip(trip.id)}
                    className="inline-flex items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-xs font-bold text-avoid-text hover:bg-avoid-bg"
                  >
                    <Trash2 className="h-3.5 w-3.5" />
                    <span>Remove</span>
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {editingTrip ? (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/45 p-4"
          role="dialog"
          aria-modal="true"
          onClick={() => setEditingTrip(null)}
        >
          <div
            className="w-full max-w-md rounded-hero bg-surface p-5 shadow-elevated"
            onClick={(e) => e.stopPropagation()}
          >
            <h2 className="text-lg font-extrabold text-ink">
              Note for {editingTrip.destinationName}
            </h2>
            <textarea
              rows={3}
              value={noteDraft}
              onChange={(e) => setNoteDraft(e.target.value)}
              placeholder="Add packing reminders, stays, or timings..."
              className="mt-3 w-full rounded-control border border-line bg-canvas p-3 text-sm focus:border-teal focus:outline-none"
            />
            <div className="mt-4 flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setEditingTrip(null)}
                className="rounded-control border border-line px-4 py-2 text-xs font-bold text-muted"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => {
                  updateTripNote(editingTrip.id, noteDraft);
                  setEditingTrip(null);
                }}
                className="rounded-control bg-teal px-4 py-2 text-xs font-bold text-white hover:bg-teal-hover"
              >
                Save note
              </button>
            </div>
          </div>
        </div>
      ) : null}
    </div>
  );
}
