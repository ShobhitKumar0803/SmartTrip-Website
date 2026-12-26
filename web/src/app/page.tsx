"use client";

import { useState } from "react";
import Link from "next/link";
import {
  ChevronRight,
  CloudOff,
  Compass,
  MapPin,
  RefreshCw,
  Search,
  SlidersHorizontal,
  X,
} from "lucide-react";
import {
  CarouselDestinationCard,
  DestinationRowCard,
} from "@/components/DestinationCards";
import { SourceBadge } from "@/components/ScoreBadge";
import { useSmartTrip } from "@/components/SmartTripProvider";
import { FILTER_CATEGORIES, MONTHS } from "@/lib/catalog";

export default function ExplorePage() {
  const {
    user,
    searchQuery,
    setSearchQuery,
    selectedCategory,
    setSelectedCategory,
    selectedMonth,
    setSelectedMonth,
    resetExploreFilters,
    bestNowDestinations,
    trendingDestinations,
    photoLoadError,
    photoSource,
    isLoadingPhotos,
    retryLoadPhotos,
  } = useSmartTrip();

  const [showFilters, setShowFilters] = useState(true);
  const firstName = user.name.split(" ")[0] || "Traveler";

  return (
    <div className="space-y-6">
      <section className="rounded-hero border border-line bg-surface p-5 shadow-card sm:p-6">
        <div className="flex flex-wrap items-end justify-between gap-4">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-muted">
              Hello, {firstName}!
            </p>
            <h1 className="mt-1 text-2xl font-extrabold tracking-tight text-ink sm:text-3xl">
              Where to next?
            </h1>
            <p className="mt-1 text-sm text-muted">
              Seasonal scores powered by 5–8 years of Indian weather telemetry.
            </p>
          </div>
          <div className="flex items-center gap-2">
            <SourceBadge source={photoSource} />
            <Link
              href="/map"
              className="inline-flex items-center gap-1.5 rounded-full bg-mint px-3.5 py-2 text-xs font-extrabold text-teal transition-colors hover:bg-teal hover:text-white"
            >
              <MapPin className="h-3.5 w-3.5" />
              <span>Bhopal, IN</span>
            </Link>
          </div>
        </div>

        <div className="mt-5 flex items-center gap-2.5">
          <div className="relative flex-1">
            <Search className="pointer-events-none absolute left-3.5 top-3.5 h-4 w-4 text-muted" />
            <input
              type="text"
              aria-label="Search places, states, or months"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Search places, 252 districts, states, or months"
              className="w-full rounded-control border border-line bg-canvas py-3 pl-10 pr-10 text-sm text-ink placeholder:text-muted focus:border-teal focus:bg-surface focus:outline-none"
            />
            {searchQuery ? (
              <button
                type="button"
                aria-label="Clear search"
                onClick={() => setSearchQuery("")}
                className="absolute right-3 top-3 text-muted hover:text-ink"
              >
                <X className="h-4 w-4" />
              </button>
            ) : null}
          </div>

          <button
            type="button"
            aria-label="Toggle category filters"
            onClick={() => setShowFilters((v) => !v)}
            className={`flex h-[46px] w-[46px] shrink-0 items-center justify-center rounded-control border transition-colors ${
              showFilters
                ? "border-teal bg-teal text-white"
                : "border-line bg-surface text-teal hover:bg-mint"
            }`}
          >
            <SlidersHorizontal className="h-4 w-4" />
          </button>
        </div>

        {showFilters ? (
          <div className="no-scrollbar mt-4 flex gap-2 overflow-x-auto pb-1">
            {FILTER_CATEGORIES.map((category) => {
              const active = selectedCategory === category;
              return (
                <button
                  key={category}
                  type="button"
                  onClick={() => setSelectedCategory(category)}
                  className={`shrink-0 rounded-full border px-3.5 py-1.5 text-xs font-bold transition-colors ${
                    active
                      ? "border-teal bg-teal text-white"
                      : "border-line bg-surface text-ink hover:bg-mint/60"
                  }`}
                >
                  {category}
                </button>
              );
            })}
          </div>
        ) : null}
      </section>

      {photoLoadError ? (
        <div className="flex items-center justify-between gap-3 rounded-control border border-amber/40 bg-moderate-bg px-4 py-2.5">
          <div className="flex items-center gap-2.5">
            <CloudOff className="h-4 w-4 shrink-0 text-moderate-text" />
            <p className="text-xs font-semibold text-moderate-text">
              {photoLoadError}
            </p>
          </div>
          <button
            type="button"
            disabled={isLoadingPhotos}
            onClick={() => void retryLoadPhotos()}
            className="inline-flex shrink-0 items-center gap-1 rounded-lg bg-surface px-2.5 py-1 text-xs font-extrabold text-teal shadow-sm hover:bg-mint disabled:opacity-60"
          >
            <RefreshCw
              className={`h-3 w-3 ${isLoadingPhotos ? "animate-spin" : ""}`}
            />
            <span>Retry</span>
          </button>
        </div>
      ) : null}

      <section>
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-extrabold tracking-tight text-ink">
            {selectedMonth ? `Best for ${selectedMonth}` : "Best right now"}
          </h2>
          <Link
            href="/map"
            className="inline-flex items-center gap-0.5 text-xs font-bold text-teal hover:underline"
          >
            <span>Map</span>
            <ChevronRight className="h-4 w-4" />
          </Link>
        </div>

        {bestNowDestinations.length === 0 ? (
          <div className="mt-3 flex flex-col items-center rounded-card border border-line bg-surface p-8 text-center shadow-card">
            <Compass className="h-9 w-9 text-muted" />
            <h3 className="mt-3 text-base font-extrabold text-ink">
              No destinations match those filters
            </h3>
            <p className="mt-1 text-xs text-muted">
              Try clearing your search or choosing another category.
            </p>
            <button
              type="button"
              onClick={resetExploreFilters}
              className="mt-4 rounded-control border border-line bg-surface px-4 py-2 text-xs font-bold text-teal hover:bg-mint"
            >
              Reset filters
            </button>
          </div>
        ) : (
          <div className="mt-3 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {bestNowDestinations.slice(0, 8).map((dest) => (
              <CarouselDestinationCard key={dest.id} destination={dest} />
            ))}
          </div>
        )}
      </section>

      <section>
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-extrabold tracking-tight text-ink">
            Find by month
          </h2>
          {selectedMonth ? (
            <button
              type="button"
              onClick={() => setSelectedMonth(null)}
              className="text-xs font-bold text-teal hover:underline"
            >
              Clear
            </button>
          ) : null}
        </div>
        <div className="no-scrollbar mt-3 flex gap-2 overflow-x-auto pb-1">
          {MONTHS.map((month) => {
            const active = selectedMonth === month;
            return (
              <button
                key={month}
                type="button"
                onClick={() => setSelectedMonth(month)}
                className={`shrink-0 rounded-full border px-4 py-2 text-xs font-bold transition-colors ${
                  active
                    ? "border-teal bg-mint text-teal"
                    : "border-line bg-surface text-muted hover:border-teal/40 hover:text-ink"
                }`}
              >
                {month}
              </button>
            );
          })}
        </div>
      </section>

      <section>
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-extrabold tracking-tight text-ink">
            Trending upcoming
          </h2>
          <span className="text-xs font-semibold text-muted">
            {trendingDestinations.length} destinations
          </span>
        </div>
        <div className="mt-3 grid grid-cols-1 gap-3 md:grid-cols-2 lg:grid-cols-3">
          {trendingDestinations.map((dest) => (
            <DestinationRowCard key={dest.id} destination={dest} />
          ))}
        </div>
      </section>
    </div>
  );
}
