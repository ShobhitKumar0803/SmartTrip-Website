"use client";

import Link from "next/link";
import { Heart } from "lucide-react";
import { DestinationArtwork } from "@/components/DestinationArtwork";
import { ScoreBadge } from "@/components/ScoreBadge";
import { useSmartTrip } from "@/components/SmartTripProvider";
import { scoreForMonth, tempForMonth } from "@/lib/catalog";
import { Destination } from "@/types/smarttrip";

export function CarouselDestinationCard({
  destination,
}: {
  destination: Destination;
}) {
  const {
    selectedMonth,
    isSaved,
    toggleSaved,
    displayTemp,
    getPhotoForDestination,
  } = useSmartTrip();
  const score = scoreForMonth(destination, selectedMonth);
  const tempC = tempForMonth(destination, selectedMonth);
  const saved = isSaved(destination.id);
  const imageUrl = getPhotoForDestination(destination, selectedMonth);

  return (
    <div className="group relative h-[228px] w-full overflow-hidden rounded-card shadow-card transition-transform duration-200 hover:-translate-y-0.5">
      <Link
        href={`/destinations/${destination.id}`}
        className="block h-full w-full"
      >
        <DestinationArtwork
          scene={destination.scene}
          imageUrl={imageUrl}
          alt={`${destination.name}, ${destination.state}`}
          className="h-full w-full"
        />
        <div
          className="absolute inset-0"
          style={{
            background:
              "linear-gradient(180deg, rgba(0,0,0,0.22) 0%, rgba(0,0,0,0) 42%, rgba(6,30,39,0.92) 100%)",
          }}
        />
        <div className="absolute inset-x-0 bottom-0 p-4">
          <h3 className="text-xl font-extrabold tracking-tight text-white">
            {destination.name}
          </h3>
          <div className="mt-1 flex items-center justify-between gap-2">
            <p className="truncate text-[13px] font-medium text-[#E3F1ED]">
              {destination.state} · {displayTemp(tempC)}
            </p>
            <span className="shrink-0 rounded-full bg-white px-2.5 py-1 text-[11px] font-extrabold text-teal">
              Best in {destination.bestMonth}
            </span>
          </div>
        </div>
      </Link>

      <div className="pointer-events-none absolute inset-x-3.5 top-3.5 flex items-center justify-between">
        <ScoreBadge score={score} />
        <button
          type="button"
          aria-label={saved ? `Remove ${destination.name} from saved` : `Save ${destination.name}`}
          onClick={(e) => {
            e.preventDefault();
            e.stopPropagation();
            toggleSaved(destination.id);
          }}
          className="pointer-events-auto flex h-8 w-8 items-center justify-center rounded-full bg-[#173B45]/90 text-white transition-transform hover:scale-105"
        >
          <Heart
            className={`h-4 w-4 ${saved ? "fill-amber text-amber" : "text-white"}`}
          />
        </button>
      </div>
    </div>
  );
}

export function DestinationRowCard({
  destination,
  trailing,
}: {
  destination: Destination;
  trailing?: React.ReactNode;
}) {
  const { selectedMonth, displayTemp, getPhotoForDestination } = useSmartTrip();
  const score = scoreForMonth(destination, selectedMonth);
  const tempC = tempForMonth(destination, selectedMonth);
  const imageUrl = getPhotoForDestination(destination, selectedMonth);

  return (
    <div className="flex items-center gap-3 rounded-card border border-line bg-surface p-3 shadow-card transition-colors hover:border-teal/40">
      <Link
        href={`/destinations/${destination.id}`}
        className="flex min-w-0 flex-1 items-center gap-3"
      >
        <DestinationArtwork
          scene={destination.scene}
          imageUrl={imageUrl}
          alt={destination.name}
          className="h-14 w-14 shrink-0 rounded-control"
        />
        <div className="min-w-0 flex-1">
          <h4 className="truncate text-[15px] font-extrabold text-ink">
            {destination.name}
          </h4>
          <p className="mt-0.5 truncate text-xs font-medium text-muted">
            {destination.state} · Best {destination.bestMonth} ·{" "}
            {displayTemp(tempC)}
          </p>
        </div>
      </Link>
      <div className="shrink-0">
        {trailing ?? <ScoreBadge score={score} showIcon={false} />}
      </div>
    </div>
  );
}
