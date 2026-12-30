import { describe, it, expect, vi, afterEach } from "vitest";
import request from "supertest";
import { createApp } from "../app.js";
import {
  DEFAULT_GEMINI_MODEL,
  clearAiResponseCache,
  resolveGeminiModel,
} from "../geminiClient.js";

describe("SmartTrip India Express API", () => {
  const app = createApp();

  afterEach(() => {
    delete process.env.GEMINI_API_KEY;
    delete process.env.GEMINI_MODEL;
    delete process.env.GEMINI_FALLBACK_MODEL;
    clearAiResponseCache();
    vi.unstubAllGlobals();
    vi.restoreAllMocks();
  });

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

  it("defaults GEMINI_MODEL to supported model and normalizes env override", () => {
    delete process.env.GEMINI_MODEL;
    expect(resolveGeminiModel()).toBe(DEFAULT_GEMINI_MODEL);

    process.env.GEMINI_MODEL = "  models/gemini-3.8-flash  ";
    expect(resolveGeminiModel()).toBe("gemini-3.8-flash");
  });

  it("surfaces upstream HTTP error details in diagnosticMessage without leaking secrets", async () => {
    process.env.GEMINI_API_KEY = "AIzaTestFakeSecretKeyValue1234567890";
    process.env.GEMINI_MODEL = "gemini-2.5-flash";

    const errorSpy = vi.spyOn(console, "error").mockImplementation(() => {});
    const fetchMock = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          error: {
            code: 404,
            message:
              "models/gemini-2.5-flash is not found for API version v1beta",
            status: "NOT_FOUND",
          },
        }),
        { status: 404, headers: { "Content-Type": "application/json" } }
      )
    );
    vi.stubGlobal("fetch", fetchMock);

    const res = await request(app)
      .post("/api/ai/chat")
      .send({
        query: "Best hill station in October under ₹15k",
        selectedMonth: "Oct",
      });

    expect(res.status).toBe(200);
    expect(res.body.source).toBe("fallback");
    expect(res.body.diagnosticMessage).toContain("HTTP 404");
    expect(res.body.diagnosticMessage).toContain("NOT_FOUND");
    expect(res.body.diagnosticMessage).toContain("gemini-2.5-flash");
    expect(res.body.diagnosticMessage).not.toContain("AIzaTestFakeSecretKeyValue1234567890");
    expect(errorSpy).toHaveBeenCalled();

    const [calledUrl, calledInit] = fetchMock.mock.calls[0] as [
      string,
      RequestInit
    ];
    expect(calledUrl).toBe(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"
    );
    const headers = calledInit.headers as Record<string, string>;
    expect(headers["x-goog-api-key"]).toBe("AIzaTestFakeSecretKeyValue1234567890");
    const body = JSON.parse(String(calledInit.body));
    expect(body.systemInstruction.parts[0].text).toContain("SmartTrip India AI");
    expect(body.contents[0].role).toBe("user");
    expect(body.generationConfig.responseMimeType).toBe("application/json");
  });

  it("returns liveGemini when Gemini responds with valid JSON", async () => {
    process.env.GEMINI_API_KEY = "AIzaTestFakeSecretKeyValue1234567890";
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response(
          JSON.stringify({
            candidates: [
              {
                content: {
                  parts: [
                    {
                      text: JSON.stringify({
                        reply: "Manali is ideal in October at 22°C.",
                        recommendedWindow: "Oct 10 – Oct 24",
                        weatherReasoning: "Clear post-monsoon valley skies.",
                        recommendedDestinationIds: ["manali", "munnar"],
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          { status: 200, headers: { "Content-Type": "application/json" } }
        )
      )
    );

    const res = await request(app)
      .post("/api/ai/chat")
      .send({
        query: "Best hill station in October under 15k",
        selectedMonth: "Oct",
      });

    expect(res.status).toBe(200);
    expect(res.body.source).toBe("liveGemini");
    expect(res.body.text).toContain("Manali");
    expect(res.body.recommendedDestinationIds).toEqual(["manali", "munnar"]);
  });

  it("declines obvious off-topic queries without calling Gemini or attaching recommendations", async () => {
    process.env.GEMINI_API_KEY = "AIzaTestFakeSecretKeyValue1234567890";
    const fetchMock = vi.fn();
    vi.stubGlobal("fetch", fetchMock);

    const dogRes = await request(app)
      .post("/api/ai/chat")
      .send({ query: "what is a dog" });

    expect(dogRes.status).toBe(200);
    expect(dogRes.body.text).toContain("SmartTrip AI");
    expect(dogRes.body.recommendedDestinationIds).toEqual([]);
    expect(dogRes.body.weatherReasoning).toBeUndefined();
    expect(dogRes.body.isTravelRelated).toBe(false);
    expect(fetchMock).not.toHaveBeenCalled();

    const treeRes = await request(app)
      .post("/api/ai/chat")
      .send({ query: "what is a tree" });

    expect(treeRes.status).toBe(200);
    expect(treeRes.body.recommendedDestinationIds).toEqual([]);
    expect(treeRes.body.weatherReasoning).toBeUndefined();
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("handles Gemini isTravelRelated=false refusal with empty recommendations and no weatherReasoning", async () => {
    process.env.GEMINI_API_KEY = "AIzaTestFakeSecretKeyValue1234567890";
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response(
          JSON.stringify({
            candidates: [
              {
                content: {
                  parts: [
                    {
                      text: JSON.stringify({
                        isTravelRelated: false,
                        reply:
                          "I am SmartTrip AI and only help with India travel planning.",
                        recommendedWindow: "Ignored window",
                        weatherReasoning: "Should be stripped",
                        recommendedDestinationIds: ["manali"],
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          { status: 200, headers: { "Content-Type": "application/json" } }
        )
      )
    );

    const res = await request(app)
      .post("/api/ai/chat")
      .send({ query: "Tell me something interesting about clouds" });

    expect(res.status).toBe(200);
    expect(res.body.source).toBe("liveGemini");
    expect(res.body.isTravelRelated).toBe(false);
    expect(res.body.text).toContain("SmartTrip AI");
    expect(res.body.recommendedDestinationIds).toEqual([]);
    expect(res.body.weatherReasoning).toBeUndefined();
    expect(res.body.recommendedWindow).toBeUndefined();
  });

  it("retries transient 503 responses and succeeds on retry", async () => {
    process.env.GEMINI_API_KEY = "AIzaTestFakeSecretKeyValue1234567890";
    vi.spyOn(console, "error").mockImplementation(() => {});
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({
            error: { code: 503, status: "UNAVAILABLE", message: "Busy" },
          }),
          { status: 503, headers: { "Content-Type": "application/json" } }
        )
      )
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({
            candidates: [
              {
                content: {
                  parts: [
                    {
                      text: JSON.stringify({
                        isTravelRelated: true,
                        reply: "Manali in October is crisp at 22°C.",
                        recommendedWindow: "Oct 10 – Oct 24",
                        weatherReasoning: "Clear skies after monsoon.",
                        recommendedDestinationIds: ["manali"],
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          { status: 200, headers: { "Content-Type": "application/json" } }
        )
      );
    vi.stubGlobal("fetch", fetchMock);

    const res = await request(app)
      .post("/api/ai/chat")
      .send({ query: "Manali in October", selectedMonth: "Oct" });

    expect(res.status).toBe(200);
    expect(res.body.source).toBe("liveGemini");
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it("fails over to GEMINI_FALLBACK_MODEL when primary fails and caches repeated chat/itinerary calls", async () => {
    process.env.GEMINI_API_KEY = "AIzaTestFakeSecretKeyValue1234567890";
    process.env.GEMINI_MODEL = "gemini-3.5-flash-lite";
    process.env.GEMINI_FALLBACK_MODEL = "gemini-flash-latest";
    vi.spyOn(console, "error").mockImplementation(() => {});

    const fetchMock = vi.fn().mockImplementation((input: RequestInfo | URL) => {
      const url = String(input);
      if (url.includes("gemini-3.5-flash-lite")) {
        return Promise.resolve(
          new Response(
            JSON.stringify({
              error: { code: 503, status: "UNAVAILABLE", message: "Overloaded" },
            }),
            { status: 503, headers: { "Content-Type": "application/json" } }
          )
        );
      }
      if (url.includes("create")) {
        return Promise.resolve(
          new Response("not found", { status: 404 })
        );
      }
      return Promise.resolve(
        new Response(
          JSON.stringify({
            candidates: [
              {
                content: {
                  parts: [
                    {
                      text: JSON.stringify({
                        isTravelRelated: true,
                        reply: "Udaipur is lovely in November.",
                        recommendedWindow: "Nov",
                        weatherReasoning: "Dry pleasant evenings.",
                        recommendedDestinationIds: ["udaipur"],
                        dateRangeLabel: "Nov 12 – Nov 15",
                        note: "Couple plan",
                        days: [
                          {
                            dayNumber: 1,
                            title: "Lake Pichola",
                            activity: "Evening boat ride",
                            isSunny: true,
                          },
                        ],
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          { status: 200, headers: { "Content-Type": "application/json" } }
        )
      );
    });
    vi.stubGlobal("fetch", fetchMock);

    const chat1 = await request(app)
      .post("/api/ai/chat")
      .send({ query: "Udaipur in November", selectedMonth: "Nov" });
    expect(chat1.status).toBe(200);
    expect(chat1.body.source).toBe("liveGemini");
    expect(fetchMock).toHaveBeenCalledTimes(3);

    const chat2 = await request(app)
      .post("/api/ai/chat")
      .send({ query: "  udaipur   in november ", selectedMonth: "Nov" });
    expect(chat2.status).toBe(200);
    expect(chat2.body.source).toBe("liveGemini");
    expect(fetchMock).toHaveBeenCalledTimes(3);

    const itin1 = await request(app)
      .post("/api/ai/itinerary")
      .send({
        destinationId: "udaipur",
        month: "Nov",
        daysCount: 1,
        budgetInr: 15000,
        travelStyle: "Couple",
      });
    expect(itin1.status).toBe(200);
    expect(itin1.body.source).toBe("liveGemini");
    const callsAfterItin1 = fetchMock.mock.calls.length;

    const itin2 = await request(app)
      .post("/api/ai/itinerary")
      .send({
        destinationId: "udaipur",
        month: "Nov",
        daysCount: 1,
        budgetInr: 15000,
        travelStyle: "Couple",
      });
    expect(itin2.status).toBe(200);
    expect(itin2.body.source).toBe("liveGemini");
    expect(fetchMock).toHaveBeenCalledTimes(callsAfterItin1);
  });
});
