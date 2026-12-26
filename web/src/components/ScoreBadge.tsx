"use client";

import { Sparkles } from "lucide-react";
import { getScoreStyle } from "@/lib/catalog";
import { AiResponseSource } from "@/types/smarttrip";

export function ScoreBadge({
  score,
  showIcon = true,
  customLabel,
}: {
  score: number;
  showIcon?: boolean;
  customLabel?: string;
}) {
  const style = getScoreStyle(score);
  return (
    <span
      className="inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-xs font-extrabold leading-none"
      style={{ backgroundColor: style.bg, color: style.text }}
    >
      {showIcon ? <Sparkles className="h-3 w-3" /> : null}
      <span>{customLabel ?? `${score}/100`}</span>
    </span>
  );
}

export function SuitabilityRing({
  score,
  size = 68,
}: {
  score: number;
  size?: number;
}) {
  const style = getScoreStyle(score);
  const strokeWidth = 5.5;
  const radius = (size - strokeWidth) / 2;
  const circumference = 2 * Math.PI * radius;
  const progress = Math.max(0, Math.min(1, score / 100));
  const offset = circumference * (1 - progress);

  return (
    <div
      className="relative inline-flex items-center justify-center shrink-0"
      style={{ width: size, height: size }}
    >
      <svg width={size} height={size} className="-rotate-90">
        <circle
          cx={size / 2}
          cy={size / 2}
          r={radius}
          fill="none"
          stroke="#E4EFEC"
          strokeWidth={strokeWidth}
        />
        <circle
          cx={size / 2}
          cy={size / 2}
          r={radius}
          fill="none"
          stroke={style.ring}
          strokeWidth={strokeWidth}
          strokeLinecap="round"
          strokeDasharray={circumference}
          strokeDashoffset={offset}
        />
      </svg>
      <div className="absolute inset-0 flex flex-col items-center justify-center">
        <span className="text-lg font-extrabold leading-none text-ink">
          {score}
        </span>
        <span className="text-[10px] font-bold text-muted">/100</span>
      </div>
    </div>
  );
}

export function SourceBadge({
  source,
}: {
  source: AiResponseSource | "live" | "cache";
}) {
  if (source === "liveGemini" || source === "live") {
    return (
      <span className="inline-flex items-center rounded-full border border-mint bg-mint px-2 py-0.5 text-[10px] font-bold text-teal">
        {source === "liveGemini" ? "Live · Gemini" : "Live"}
      </span>
    );
  }
  if (source === "fallback") {
    return (
      <span className="inline-flex items-center rounded-full border border-moderate-bg bg-moderate-bg px-2 py-0.5 text-[10px] font-bold text-moderate-text">
        Fallback
      </span>
    );
  }
  return (
    <span className="inline-flex items-center rounded-full border border-line bg-canvas px-2 py-0.5 text-[10px] font-bold text-muted">
      {source === "cache" ? "Cached" : "Demo"}
    </span>
  );
}
