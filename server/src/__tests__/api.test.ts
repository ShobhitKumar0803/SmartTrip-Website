import { describe, it, expect } from "vitest";
import request from "supertest";
import { createApp } from "../app.js";

describe("SmartTrip India Express API", () => {
  const app = createApp();

  it("returns health status with ML catalog count and allows Firebase Hosting CORS", async () => {
    const res = await request(app)
      .get("/api/health")
      .set("Origin", "https://smarttrip-india-2026.web.app");
    expect(res.status).toBe(200);
    expect(res.headers["access-control-allow-origin"]).toBe(
      "https://smarttrip-india-2026.web.app"
    );
    expect(res.body.status).toBe("ok");
    expect(typeof res.body.geminiConfigured).toBe("boolean");
    expect(res.body.coreDestinations).toBe(11);
    expect(res.body.totalCatalog).toBeGreaterThan(250);

    const fbRes = await request(app)
      .get("/api/health")
      .set("Origin", "https://smarttrip-india-2026.firebaseapp.com");
    expect(fbRes.status).toBe(200);
    expect(fbRes.headers["access-control-allow-origin"]).toBe(
      "https://smarttrip-india-2026.firebaseapp.com"
    );
  });

  it("returns destinations with Manali Oct score 92 and temp 22", async () => {
    const res = await request(app).get("/api/destinations?month=Oct");
    expect(res.status).toBe(200);
    const manali = res.body.destinations.find(
      (d: { id: string }) => d.id === "manali"
    );
    expect(manali).toBeDefined();
    expect(manali.activeScore).toBe(92);
    expect(manali.activeTempC).toBe(22);
  });

  it("predicts seasonal score via ML bridge", async () => {
    const res = await request(app)
      .post("/api/predict")
      .send({ destinationId: "manali", month: "Oct" });
    expect(res.status).toBe(200);
    expect(res.body.suitabilityScore).toBe(92);
    expect(res.body.avgTempC).toBe(22);

    const distRes = await request(app)
      .post("/api/predict")
      .send({ district: "district_madhya-pradesh-bhopal", month: "Nov" });
    expect(distRes.status).toBe(200);
    expect(distRes.body.district).toBe("Bhopal");
    expect(typeof distRes.body.suitabilityScore).toBe("number");
  });

  it("handles AI chat with deterministic fallback when no Gemini key is set", async () => {
    const res = await request(app)
      .post("/api/ai/chat")
      .send({
        query: "Best hill station in October under ₹15k",
        selectedMonth: "Oct",
      });
    expect(res.status).toBe(200);
    expect(res.body.text).toContain("Manali");
    expect(res.body.text).toContain("22°C");
    expect(res.body.text).toContain("92/100");
    expect(res.body.source).toBe("fallback");
  });

  it("builds day-by-day itinerary via /api/ai/itinerary", async () => {
    const res = await request(app)
      .post("/api/ai/itinerary")
      .send({
        destinationId: "manali",
        month: "Oct",
        daysCount: 4,
        budgetInr: 15000,
        travelStyle: "Couple",
      });
    expect(res.status).toBe(200);
    expect(res.body.destinationName).toBe("Manali");
    expect(res.body.days).toHaveLength(4);
    expect(res.body.days[0].activity).toContain("22°C");
  });
});
