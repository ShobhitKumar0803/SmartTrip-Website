"use client";

import { useState } from "react";
import Link from "next/link";
import { ArrowLeftRight, Plus, Minus, Search, Sparkles, X } from "lucide-react";
import { DestinationArtwork } from "@/components/DestinationArtwork";
import { ScoreBadge } from "@/components/ScoreBadge";
import { useSmartTrip } from "@/components/SmartTripProvider";
import { MONTHS, scoreForMonth, tempForMonth } from "@/lib/catalog";
import { MonthCode } from "@/types/smarttrip";

export default function ComparePage() {
  const {
    allDestinations,
    compareDestinations,
    recommendedCompareDestination,
    compareMonth,
    setCompareMonth,
    setCompareSlot,
    addCompareSlot,
    removeThirdCompareSlot,
    swapCompareSlots,
    displayTemp,
    displayBudget,
    getPhotoForDestination,
  } = useSmartTrip();

  const [pickerSlot, setPickerSlot] = useState<number | null>(null);
  const [pickerQuery, setPickerQuery] = useState("");

  const maxScore = Math.max(
    ...compareDestinations.map((d) => scoreForMonth(d, compareMonth))
  );
  const minBudget = Math.min(
    ...compareDestinations.map((d) => d.idealBudgetInr)
  );

  const pickerPool = allDestinations
    .filter((d) => {
      const q = pickerQuery.trim().toLowerCase();
      if (!q) {
        return !d.isDistrict;
      }
      return (
        d.name.toLowerCase().includes(q) || d.state.toLowerCase().includes(q)
      );
    })
    .slice(0, 30);

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-extrabold tracking-tight text-ink sm:text-3xl">
          Compare destinations
        </h1>
        <p className="mt-1 text-sm text-muted">
          See the weather & budget trade-offs before you book.
        </p>
      </div>

      <div
        className={`grid gap-3 ${
          compareDestinations.length === 3
            ? "grid-cols-1 sm:grid-cols-3"
            : "grid-cols-2"
        }`}
      >
        {compareDestinations.map((dest, index) => {
          const score = scoreForMonth(dest, compareMonth);
          return (
            <div
              key={`${dest.id}-${index}`}
              className="overflow-hidden rounded-card border border-line bg-surface shadow-card"
            >
              <div className="relative h-28 w-full sm:h-36">
                <DestinationArtwork
                  scene={dest.scene}
                  imageUrl={getPhotoForDestination(dest, compareMonth)}
                  alt={dest.name}
                  className="h-full w-full"
                />
                <div className="absolute left-3 top-3">
                  <ScoreBadge score={score} showIcon={false} />
                </div>
              </div>
              <div className="p-3.5">
                <div className="flex items-start justify-between gap-2">
                  <div className="min-w-0">
                    <Link
                      href={`/destinations/${dest.id}`}
                      className="block truncate text-base font-extrabold text-ink hover:text-teal"
                    >
                      {dest.name}
                    </Link>
                    <p className="truncate text-xs text-muted">{dest.state}</p>
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      setPickerQuery("");
                      setPickerSlot(index);
                    }}
                    className="shrink-0 rounded-lg bg-mint px-2.5 py-1 text-xs font-bold text-teal hover:bg-teal hover:text-white"
                  >
                    Change
                  </button>
                </div>
              </div>
            </div>
          );
        })}
      </div>

      <div className="flex flex-wrap items-center gap-2.5">
        <button
          type="button"
          onClick={swapCompareSlots}
          className="inline-flex items-center gap-1.5 rounded-control border border-line bg-surface px-3.5 py-2 text-xs font-bold text-teal hover:bg-mint"
        >
          <ArrowLeftRight className="h-4 w-4" />
          <span>Swap</span>
        </button>

        {compareDestinations.length < 3 ? (
          <button
            type="button"
            onClick={addCompareSlot}
            className="inline-flex items-center gap-1.5 rounded-control border border-line bg-surface px-3.5 py-2 text-xs font-bold text-teal hover:bg-mint"
          >
            <Plus className="h-4 w-4" />
            <span>Add 3rd</span>
          </button>
        ) : (
          <button
            type="button"
            onClick={removeThirdCompareSlot}
            className="inline-flex items-center gap-1.5 rounded-control border border-line bg-surface px-3.5 py-2 text-xs font-bold text-teal hover:bg-mint"
          >
            <Minus className="h-4 w-4" />
            <span>Remove 3rd</span>
          </button>
        )}

        <label className="inline-flex items-center gap-2 rounded-control border border-line bg-surface px-3 py-1.5 text-xs font-bold text-teal">
          <span>Month</span>
          <select
            aria-label="Compare month"
            value={compareMonth}
            onChange={(e) => setCompareMonth(e.target.value as MonthCode)}
            className="bg-transparent font-extrabold text-teal focus:outline-none"
          >
            {MONTHS.map((m) => (
              <option key={m} value={m}>
                For {m}
              </option>
            ))}
          </select>
        </label>
      </div>

      <div className="overflow-hidden rounded-card border border-line bg-surface shadow-card">
        <div className="overflow-x-auto">
          <table className="w-full min-w-[460px] text-left text-xs">
            <thead className="bg-mint text-teal">
              <tr>
                <th className="px-4 py-3 font-extrabold">Metric</th>
                {compareDestinations.map((d, i) => (
                  <th
                    key={`${d.id}-head-${i}`}
                    className="px-4 py-3 text-center font-extrabold"
                  >
                    {d.name}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y divide-line">
              <tr>
                <td className="px-4 py-3 font-bold text-muted">Suitability</td>
                {compareDestinations.map((d, i) => {
                  const s = scoreForMonth(d, compareMonth);
                  const best = s === maxScore;
                  return (
                    <td
                      key={`${d.id}-score-${i}`}
                      className={`px-4 py-3 text-center font-extrabold ${
                        best ? "bg-good-bg/60 text-good-text" : "text-ink"
                      }`}
                    >
                      {s}/100
                    </td>
                  );
                })}
              </tr>
              <tr>
                <td className="px-4 py-3 font-bold text-muted">Avg temp</td>
                {compareDestinations.map((d, i) => (
                  <td
                    key={`${d.id}-temp-${i}`}
                    className="px-4 py-3 text-center font-bold text-ink"
                  >
                    {displayTemp(tempForMonth(d, compareMonth))}
                  </td>
                ))}
              </tr>
              <tr>
                <td className="px-4 py-3 font-bold text-muted">Rain risk</td>
                {compareDestinations.map((d, i) => (
                  <td
                    key={`${d.id}-rain-${i}`}
                    className="px-4 py-3 text-center font-bold text-ink"
                  >
                    {d.rainRisk}
                  </td>
                ))}
              </tr>
              <tr>
                <td className="px-4 py-3 font-bold text-muted">Ideal budget</td>
                {compareDestinations.map((d, i) => {
                  const best = d.idealBudgetInr === minBudget;
                  return (
                    <td
                      key={`${d.id}-budget-${i}`}
                      className={`px-4 py-3 text-center font-bold ${
                        best ? "text-teal font-extrabold" : "text-ink"
                      }`}
                    >
                      {displayBudget(d.idealBudgetInr)}
                    </td>
                  );
                })}
              </tr>
              <tr>
                <td className="px-4 py-3 font-bold text-muted">Crowd level</td>
                {compareDestinations.map((d, i) => (
                  <td
                    key={`${d.id}-crowd-${i}`}
                    className="px-4 py-3 text-center font-bold text-ink"
                  >
                    {d.crowdLevel}
                  </td>
                ))}
              </tr>
              <tr>
                <td className="px-4 py-3 font-bold text-muted">Top event</td>
                {compareDestinations.map((d, i) => (
                  <td
                    key={`${d.id}-event-${i}`}
                    className="px-4 py-3 text-center font-semibold text-ink"
                  >
                    {d.topEvent}
                  </td>
                ))}
              </tr>
              <tr>
                <td className="px-4 py-3 font-bold text-muted">Best window</td>
                {compareDestinations.map((d, i) => (
                  <td
                    key={`${d.id}-win-${i}`}
                    className="px-4 py-3 text-center font-semibold text-teal"
                  >
                    {d.bestDatesWindow}
                  </td>
                ))}
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <div className="flex flex-wrap items-center justify-between gap-4 rounded-card border border-teal/20 bg-mint p-4">
        <div className="flex items-start gap-3">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-control bg-surface text-teal shadow-sm">
            <Sparkles className="h-5 w-5" />
          </div>
          <div>
            <p className="text-xs font-extrabold uppercase tracking-wider text-teal">
              Recommended for {compareMonth}
            </p>
            <h3 className="text-base font-extrabold text-ink">
              {recommendedCompareDestination.name} leads at{" "}
              {scoreForMonth(recommendedCompareDestination, compareMonth)}/100
            </h3>
            <p className="text-xs text-muted">
              {displayTemp(
                tempForMonth(recommendedCompareDestination, compareMonth)
              )}{" "}
              avg · {recommendedCompareDestination.rainRisk} rain risk ·{" "}
              {displayBudget(recommendedCompareDestination.idealBudgetInr)}{" "}
              budget
            </p>
          </div>
        </div>
        <Link
          href={`/destinations/${recommendedCompareDestination.id}`}
          className="rounded-control bg-teal px-4 py-2 text-xs font-bold text-white hover:bg-teal-hover"
        >
          View {recommendedCompareDestination.name}
        </Link>
      </div>

      {pickerSlot !== null ? (
        <div
          className="fixed inset-0 z-50 flex items-end justify-center bg-black/45 p-0 sm:items-center sm:p-4"
          role="dialog"
          aria-modal="true"
          onClick={() => setPickerSlot(null)}
        >
          <div
            className="w-full max-w-md rounded-t-hero bg-surface p-5 shadow-elevated sm:rounded-hero"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-extrabold text-ink">
                Choose destination {pickerSlot + 1}
              </h2>
              <button
                type="button"
                onClick={() => setPickerSlot(null)}
                className="flex h-8 w-8 items-center justify-center rounded-full bg-mint text-teal"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
            <div className="relative mt-3">
              <Search className="absolute left-3 top-2.5 h-4 w-4 text-muted" />
              <input
                type="text"
                value={pickerQuery}
                onChange={(e) => setPickerQuery(e.target.value)}
                placeholder="Search destinations or districts..."
                className="w-full rounded-control border border-line bg-canvas py-2 pl-9 pr-3 text-sm focus:border-teal focus:outline-none"
              />
            </div>
            <div className="mt-3 max-h-80 space-y-2 overflow-y-auto pr-1">
              {pickerPool.map((dest) => {
                const selected =
                  compareDestinations[pickerSlot]?.id === dest.id;
                return (
                  <button
                    key={dest.id}
                    type="button"
                    onClick={() => {
                      setCompareSlot(pickerSlot, dest.id);
                      setPickerSlot(null);
                    }}
                    className={`flex w-full items-center justify-between rounded-control border p-2.5 text-left transition-colors ${
                      selected
                        ? "border-teal bg-mint"
                        : "border-line bg-canvas hover:border-teal/40"
                    }`}
                  >
                    <div className="flex items-center gap-3">
                      <DestinationArtwork
                        scene={dest.scene}
                        imageUrl={getPhotoForDestination(dest, compareMonth)}
                        alt={dest.name}
                        className="h-10 w-10 rounded-lg"
                      />
                      <div>
                        <p className="text-sm font-extrabold text-ink">
                          {dest.name}
                        </p>
                        <p className="text-xs text-muted">
                          {dest.state} · Best {dest.bestMonth}
                        </p>
                      </div>
                    </div>
                    <ScoreBadge
                      score={scoreForMonth(dest, compareMonth)}
                      showIcon={false}
                    />
                  </button>
                );
              })}
            </div>
          </div>
        </div>
      ) : null}
    </div>
  );
}
