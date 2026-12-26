"use client";

import { useState } from "react";
import Image from "next/image";
import { ArtworkScene } from "@/types/smarttrip";

const SCENE_PALETTES: Record<
  ArtworkScene,
  { top: string; bottom: string; ridge1: string; ridge2: string; accent: string }
> = {
  himalaya: {
    top: "#103A43",
    bottom: "#4D8A8E",
    ridge1: "#1D5660",
    ridge2: "#8AC0BC",
    accent: "#F4A261",
  },
  lakePalace: {
    top: "#1F3F57",
    bottom: "#F4A261",
    ridge1: "#2A586E",
    ridge2: "#F8E7D1",
    accent: "#FFD89B",
  },
  beachPalms: {
    top: "#0E5A68",
    bottom: "#35A39B",
    ridge1: "#0B4652",
    ridge2: "#E6C79C",
    accent: "#F4A261",
  },
  teaHills: {
    top: "#164A41",
    bottom: "#61A38B",
    ridge1: "#22685B",
    ridge2: "#95C9B4",
    accent: "#E8F1EF",
  },
  pinkFort: {
    top: "#6B3D4B",
    bottom: "#E79E7B",
    ridge1: "#8B4F5A",
    ridge2: "#F6D5B8",
    accent: "#F4A261",
  },
  ladakhPass: {
    top: "#0D2F4F",
    bottom: "#4393B8",
    ridge1: "#205072",
    ridge2: "#B9DFEC",
    accent: "#F8FAFC",
  },
  riverBridge: {
    top: "#0F3D42",
    bottom: "#4FA19A",
    ridge1: "#195A60",
    ridge2: "#A9D9D3",
    accent: "#F4A261",
  },
  coffeeMist: {
    top: "#1D443E",
    bottom: "#74A592",
    ridge1: "#2E6057",
    ridge2: "#CFE3DC",
    accent: "#E8F1EF",
  },
  toyTrainHills: {
    top: "#174657",
    bottom: "#66A3A6",
    ridge1: "#256072",
    ridge2: "#D8ECEC",
    accent: "#F4A261",
  },
  islandLagoon: {
    top: "#0B4E64",
    bottom: "#2BB5B0",
    ridge1: "#136F84",
    ridge2: "#CBEFEE",
    accent: "#FFD180",
  },
  backwaters: {
    top: "#114746",
    bottom: "#589D86",
    ridge1: "#1D615B",
    ridge2: "#CBE2D3",
    accent: "#F4A261",
  },
};

export function DestinationArtwork({
  scene,
  imageUrl,
  alt,
  className = "",
}: {
  scene: ArtworkScene;
  imageUrl?: string;
  alt: string;
  className?: string;
}) {
  const [failedUrl, setFailedUrl] = useState<string | null>(null);
  const palette = SCENE_PALETTES[scene] || SCENE_PALETTES.himalaya;
  const showImage = Boolean(imageUrl && imageUrl !== failedUrl);

  return (
    <div className={`relative overflow-hidden bg-teal ${className}`}>
      <svg
        viewBox="0 0 400 260"
        preserveAspectRatio="xMidYMid slice"
        className="h-full w-full"
        aria-hidden="true"
      >
        <defs>
          <linearGradient id={`grad-${scene}`} x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor={palette.top} />
            <stop offset="100%" stopColor={palette.bottom} />
          </linearGradient>
        </defs>
        <rect width="400" height="260" fill={`url(#grad-${scene})`} />
        <circle cx="315" cy="64" r="28" fill={palette.accent} opacity="0.85" />
        <path
          d="M0 175 Q95 110 185 155 T400 138 L400 260 L0 260 Z"
          fill={palette.ridge2}
          opacity="0.45"
        />
        <path
          d="M0 198 Q120 142 230 184 T400 168 L400 260 L0 260 Z"
          fill={palette.ridge1}
        />
      </svg>
      {showImage ? (
        <Image
          src={imageUrl!}
          alt={alt}
          fill
          unoptimized
          sizes="(max-width: 768px) 100vw, 400px"
          referrerPolicy="no-referrer"
          onError={() => setFailedUrl(imageUrl || null)}
          className="object-cover transition-opacity duration-300"
        />
      ) : null}
    </div>
  );
}
