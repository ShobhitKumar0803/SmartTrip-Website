import React from "react";
import { describe, it, expect, vi, beforeEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/react";
import { SmartTripProvider } from "@/components/SmartTripProvider";
import ExplorePage from "@/app/page";
import PlannerPage from "@/app/planner/page";
import {
  CORE_DESTINATIONS,
  scoreForMonth,
  tempForMonth,
} from "@/lib/catalog";
import {
  buildFallbackChatReply,
  buildFallbackTripPlan,
} from "@/lib/fallbackAi";

vi.mock("next/navigation", () => ({
  usePathname: () => "/",
  useRouter: () => ({
    push: vi.fn(),
    back: vi.fn(),
  }),
}));

describe("SmartTrip India Web", () => {
  beforeEach(() => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockRejectedValue(new Error("Offline test environment"))
    );
  });

  it("keeps Manali (Oct) score and temperature consistent across catalog and AI fallback", () => {
    const manali = CORE_DESTINATIONS.find((d) => d.id === "manali")!;
    expect(scoreForMonth(manali, "Oct")).toBe(92);
    expect(tempForMonth(manali, "Oct")).toBe(22);

    const chatReply = buildFallbackChatReply(
      "Best hill station in October under ₹15k",
      CORE_DESTINATIONS,
      "Oct",
      false
    );
    expect(chatReply.text).toContain("22°C");
    expect(chatReply.text).toContain("92/100");
    expect(chatReply.contextMonth).toBe("Oct");

    const plan = buildFallbackTripPlan({
      destination: manali,
      month: "Oct",
      daysCount: 4,
      budgetInr: 15000,
      travelStyle: "Couple",
    });
    expect(plan.days.length).toBe(4);
    expect(plan.days[0].activity).toContain("22°C");
  });

  it("renders Explore and filters by category and month switcher", async () => {
    render(
      <SmartTripProvider>
        <ExplorePage />
      </SmartTripProvider>
    );

    expect(screen.getByText("Where to next?")).toBeInTheDocument();
    expect(screen.getAllByText("Manali").length).toBeGreaterThan(0);

    fireEvent.click(screen.getByRole("button", { name: "Beaches" }));
    expect(screen.getAllByText("Goa").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Andaman").length).toBeGreaterThan(0);
    expect(screen.queryByText("Manali")).not.toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "All" }));
    fireEvent.click(screen.getByRole("button", { name: "Jan" }));
    expect(screen.getByText("Best for Jan")).toBeInTheDocument();
  });

  it("renders AI Planner and builds Manali Oct itinerary with fallback badge", async () => {
    render(
      <SmartTripProvider>
        <PlannerPage />
      </SmartTripProvider>
    );

    fireEvent.click(screen.getByRole("button", { name: "Build Itinerary" }));
    expect(screen.getByText("Manali (Oct)")).toBeInTheDocument();
    expect(screen.getByText("22°C · 92/100")).toBeInTheDocument();

    fireEvent.click(
      screen.getByRole("button", { name: "Generate itinerary" })
    );

    await waitFor(() => {
      expect(screen.getByText("Manali · 4 days (Oct)")).toBeInTheDocument();
    });
    expect(screen.getByText("Day 1")).toBeInTheDocument();
    expect(screen.getByText("Fallback")).toBeInTheDocument();
  });
});
