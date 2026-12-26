"use client";

import { useState } from "react";
import Link from "next/link";
import { ArrowLeft, Search, X } from "lucide-react";
import { DestinationRowCard } from "@/components/DestinationCards";
import { GoogleMapView } from "@/components/GoogleMapView";
import { useSmartTrip } from "@/components/SmartTripProvider";

export default function MapPage() {
  const { coreDestinations, destinationById } = useSmartTrip();
  const [mapQuery, setMapQuery] = useState("");
  const [selectedId, setSelectedId] = useState("manali");

  const visible = coreDestinations.filter((d) => {
    const q = mapQuery.trim().toLowerCase();
    if (!q) {
      return true;
    }
    return (
      d.name.toLowerCase().includes(q) || d.state.toLowerCase().includes(q)
    );
  });

  const selectedDestination =
    visible.find((d) => d.id === selectedId) ||
    visible[0] ||
    destinationById(selectedId);

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center gap-3">
        <Link
          href="/"
          className="inline-flex h-10 w-10 items-center justify-center rounded-full border border-line bg-surface text-teal hover:bg-mint"
          aria-label="Back to Explore"
        >
          <ArrowLeft className="h-5 w-5" />
        </Link>
        <div className="relative flex-1">
          <Search className="pointer-events-none absolute left-3.5 top-3 h-4 w-4 text-muted" />
          <input
            type="text"
            value={mapQuery}
            onChange={(e) => setMapQuery(e.target.value)}
            placeholder="Search destinations on map..."
            className="w-full rounded-control border border-line bg-surface py-2.5 pl-10 pr-9 text-sm text-ink focus:border-teal focus:outline-none"
          />
          {mapQuery ? (
            <button
              type="button"
              onClick={() => setMapQuery("")}
              className="absolute right-3 top-2.5 text-muted"
            >
              <X className="h-4 w-4" />
            </button>
          ) : null}
        </div>
      </div>

      <GoogleMapView
        destinations={visible.length > 0 ? visible : coreDestinations}
        selectedId={selectedDestination.id}
        onSelect={setSelectedId}
        heightClass="h-[460px]"
      />

      <DestinationRowCard destination={selectedDestination} />
    </div>
  );
}
