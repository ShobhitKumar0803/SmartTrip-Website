"use client";

import { BellOff, X } from "lucide-react";
import { useSmartTrip } from "@/components/SmartTripProvider";

export function AdvisoriesModal() {
  const { advisoriesOpen, setAdvisoriesOpen, visibleAdvisories } =
    useSmartTrip();

  if (!advisoriesOpen) {
    return null;
  }

  return (
    <div
      className="fixed inset-0 z-50 flex items-end justify-center bg-black/40 p-0 sm:items-center sm:p-4"
      role="dialog"
      aria-modal="true"
      aria-label="Travel advisories"
      onClick={() => setAdvisoriesOpen(false)}
    >
      <div
        className="w-full max-w-lg rounded-t-hero bg-surface p-5 shadow-elevated sm:rounded-hero"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="mx-auto mb-3 h-1 w-11 rounded-full bg-[#BAC9CA] sm:hidden" />
        <div className="flex items-start justify-between gap-4">
          <div>
            <h2 className="text-xl font-extrabold text-ink">
              Travel advisories
            </h2>
            <p className="text-xs text-muted">
              Live alerts for popular & saved Indian circuits
            </p>
          </div>
          <button
            type="button"
            aria-label="Close advisories"
            onClick={() => setAdvisoriesOpen(false)}
            className="flex h-9 w-9 items-center justify-center rounded-full bg-mint text-teal hover:bg-teal hover:text-white"
          >
            <X className="h-4 w-4" />
          </button>
        </div>

        <div className="mt-4 max-h-[65vh] space-y-3 overflow-y-auto pr-1">
          {visibleAdvisories.length === 0 ? (
            <div className="flex items-center gap-3 rounded-card border border-line bg-canvas p-4">
              <BellOff className="h-5 w-5 text-muted" />
              <p className="text-xs font-medium text-muted">
                All weather and advisory alerts are turned off in Profile
                settings.
              </p>
            </div>
          ) : (
            visibleAdvisories.map((item) => (
              <div
                key={item.id}
                className="rounded-card border border-line bg-surface p-4 shadow-card"
              >
                <div className="flex items-center justify-between gap-2">
                  <span
                    className={`rounded-full px-2.5 py-0.5 text-[11px] font-extrabold ${
                      item.isWarning
                        ? "bg-moderate-bg text-moderate-text"
                        : "bg-good-bg text-good-text"
                    }`}
                  >
                    {item.category}
                  </span>
                  <span className="text-xs font-semibold text-muted">
                    {item.location}
                  </span>
                </div>
                <h3 className="mt-2 text-sm font-extrabold text-ink">
                  {item.title}
                </h3>
                <p className="mt-1 text-xs leading-relaxed text-muted">
                  {item.summary}
                </p>
              </div>
            ))
          )}
        </div>
      </div>
    </div>
  );
}
