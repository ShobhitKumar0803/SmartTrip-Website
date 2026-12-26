"use client";

import Link from "next/link";
import { Compass } from "lucide-react";

export function BrandMark({ light = false }: { light?: boolean }) {
  return (
    <Link href="/" className="inline-flex items-center gap-2.5 group">
      <span
        className={`flex h-9 w-9 items-center justify-center rounded-[10px] transition-transform group-hover:scale-105 ${
          light ? "bg-white text-teal" : "bg-teal text-white"
        }`}
      >
        <Compass className="h-[19px] w-[19px]" />
      </span>
      <span
        className={`text-[15px] font-extrabold tracking-tight ${
          light ? "text-white" : "text-ink"
        }`}
      >
        SmartTrip India
      </span>
    </Link>
  );
}
