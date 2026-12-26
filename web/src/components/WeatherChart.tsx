"use client";

import { useState } from "react";
import { useSmartTrip } from "@/components/SmartTripProvider";
import { MonthCode, MonthlyWeatherPoint } from "@/types/smarttrip";

export function WeatherChart({
  history,
  highlightMonth,
}: {
  history: MonthlyWeatherPoint[];
  highlightMonth: MonthCode;
}) {
  const { displayTemp } = useSmartTrip();
  const initialIndex = Math.max(
    0,
    history.findIndex((p) => p.month === highlightMonth)
  );
  const [selectedIndex, setSelectedIndex] = useState<number>(initialIndex);

  if (history.length === 0) {
    return null;
  }

  const safeIndex = Math.min(selectedIndex, history.length - 1);
  const active = history[safeIndex];
  const width = 560;
  const height = 148;
  const topPad = 16;
  const bottomPad = 10;
  const plotHeight = height - topPad - bottomPad;
  const maxRain = Math.max(100, ...history.map((p) => p.rainfallMm));
  const minTemp = Math.min(...history.map((p) => p.avgTempC)) - 3;
  const maxTemp = Math.max(...history.map((p) => p.avgTempC)) + 3;
  const tempSpan = Math.max(1, maxTemp - minTemp);
  const slotWidth = width / history.length;

  const linePoints = history
    .map((p, i) => {
      const x = slotWidth * i + slotWidth / 2;
      const y =
        topPad +
        plotHeight -
        ((p.avgTempC - minTemp) / tempSpan) * (plotHeight - 10);
      return `${x},${y}`;
    })
    .join(" ");

  return (
    <div className="rounded-card border border-line bg-surface p-4 shadow-card">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h3 className="text-base font-extrabold text-ink">
            Historical weather
          </h3>
          <p className="text-xs text-muted">
            8-year averages · Click or tap a month
          </p>
        </div>
        <span className="rounded-full bg-mint px-3 py-1 text-xs font-bold text-teal">
          {active.month}: {displayTemp(active.avgTempC)} · {active.rainfallMm}{" "}
          mm
        </span>
      </div>

      <div className="mt-4">
        <svg
          viewBox={`0 0 ${width} ${height}`}
          className="h-36 w-full overflow-visible"
          role="img"
          aria-label="12-month historical temperature and rainfall chart"
        >
          {[0, 1, 2, 3].map((row) => {
            const y = topPad + (plotHeight / 3) * row;
            return (
              <line
                key={row}
                x1={0}
                y1={y}
                x2={width}
                y2={y}
                stroke="#E2EAE9"
                strokeWidth={1}
              />
            );
          })}

          {history.map((p, i) => {
            const cx = slotWidth * i + slotWidth / 2;
            const barWidth = Math.min(20, slotWidth * 0.45);
            const rainRatio = Math.min(1, Math.max(0, p.rainfallMm / maxRain));
            const barH = rainRatio * (plotHeight * 0.72);
            const barY = topPad + plotHeight - barH;
            const selected = i === safeIndex;
            return (
              <g
                key={p.month}
                onClick={() => setSelectedIndex(i)}
                className="cursor-pointer"
              >
                <rect
                  x={slotWidth * i}
                  y={0}
                  width={slotWidth}
                  height={height}
                  fill="transparent"
                />
                <rect
                  x={cx - barWidth / 2}
                  y={barY}
                  width={barWidth}
                  height={Math.max(3, barH)}
                  rx={4}
                  fill={selected ? "#0F3D42" : "#B6DCD5"}
                  opacity={selected ? 0.35 : 0.85}
                />
              </g>
            );
          })}

          <polyline
            fill="none"
            stroke="#0F3D42"
            strokeWidth={2.5}
            strokeLinecap="round"
            strokeLinejoin="round"
            points={linePoints}
          />

          {history.map((p, i) => {
            const cx = slotWidth * i + slotWidth / 2;
            const cy =
              topPad +
              plotHeight -
              ((p.avgTempC - minTemp) / tempSpan) * (plotHeight - 10);
            const selected = i === safeIndex;
            return (
              <circle
                key={`pt-${p.month}`}
                cx={cx}
                cy={cy}
                r={selected ? 5.5 : 3.5}
                fill={selected ? "#F4A261" : "#FFFFFF"}
                stroke="#0F3D42"
                strokeWidth={2}
                onClick={() => setSelectedIndex(i)}
                className="cursor-pointer"
              />
            );
          })}
        </svg>

        <div className="mt-1.5 grid grid-cols-12 gap-1">
          {history.map((p, i) => {
            const selected = i === safeIndex;
            return (
              <button
                key={p.month}
                type="button"
                onClick={() => setSelectedIndex(i)}
                className={`rounded-md py-1 text-center text-[11px] transition-colors ${
                  selected
                    ? "bg-mint font-extrabold text-teal"
                    : "font-semibold text-muted hover:text-ink"
                }`}
              >
                {p.month}
              </button>
            );
          })}
        </div>
      </div>

      <div className="mt-3 flex items-center gap-4 text-xs font-semibold text-muted">
        <span className="inline-flex items-center gap-1.5">
          <span className="h-0.5 w-3.5 rounded bg-teal" />
          Avg temperature
        </span>
        <span className="inline-flex items-center gap-1.5">
          <span className="h-2.5 w-2.5 rounded-sm bg-[#B6DCD5]" />
          Rainfall (mm)
        </span>
      </div>
    </div>
  );
}
