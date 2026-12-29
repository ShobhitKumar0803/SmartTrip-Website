import express from "express";
import cors from "cors";
import helmet from "helmet";
import rateLimit from "express-rate-limit";
import { z } from "zod";
import {
  ALL_DESTINATIONS,
  CORE_DESTINATIONS,
  MONTHS,
  MonthCode,
  loadPhotoCache,
  scoreForMonth,
  tempForMonth,
} from "./data.js";
import {
  handleChatWithGemini,
  handleItineraryWithGemini,
  resolveGeminiModel,
} from "./geminiClient.js";
import { runPythonPredict } from "./mlBridge.js";

const MonthEnum = z.enum(MONTHS);

const ChatRequestSchema = z.object({
  query: z.string().min(1).max(600),
  selectedMonth: MonthEnum.nullable().optional(),
  useFahrenheit: z.boolean().optional().default(false),
  travelPreferences: z.array(z.string()).optional().default([]),
  history: z
    .array(
      z.object({
        isUser: z.boolean(),
        text: z.string(),
      })
    )
    .optional()
    .default([]),
});

const ItineraryRequestSchema = z.object({
  destinationId: z.string().min(1),
  month: MonthEnum,
  daysCount: z.number().int().min(1).max(14),
  budgetInr: z.number().min(1000).max(500000),
  travelStyle: z.string().min(1).max(40),
  useFahrenheit: z.boolean().optional().default(false),
});

const PredictBodySchema = z.object({
  destinationId: z.string().optional(),
  district: z.string().optional(),
  month: MonthEnum.optional().default("Oct"),
  features: z
    .object({
      terrainType: z.string().optional(),
      avgTempC: z.number().optional(),
      minTempC: z.number().optional(),
      maxTempC: z.number().optional(),
      avgRainfallMm: z.number().optional(),
      rainyDaysRatio: z.number().optional(),
      avgWindKmh: z.number().optional(),
    })
    .optional(),
});

export function createApp() {
  const app = express();

  const allowedOrigins = (
    process.env.CORS_ORIGIN ||
    "http://localhost:3000,https://smarttrip-india-2026.web.app,https://smarttrip-india-2026.firebaseapp.com"
  )
    .split(",")
    .map((o) => o.trim())
    .filter(Boolean);

  app.use(helmet());
  app.use(
    cors({
      origin: (origin, callback) => {
        if (
          !origin ||
          allowedOrigins.includes("*") ||
          allowedOrigins.includes(origin) ||
          origin.startsWith("http://localhost:") ||
          origin.startsWith("http://127.0.0.1:")
        ) {
          callback(null, true);
          return;
        }
        callback(new Error("Origin not allowed by CORS"));
      },
    })
  );
  app.use(express.json({ limit: "256kb" }));

  const limiter = rateLimit({
    windowMs: 60 * 1000,
    max: 120,
    standardHeaders: true,
    legacyHeaders: false,
  });
  app.use("/api", limiter);

  app.get("/api/health", (_req, res) => {
    res.json({
      status: "ok",
      service: "smarttrip-india-api",
      coreDestinations: CORE_DESTINATIONS.length,
      totalCatalog: ALL_DESTINATIONS.length,
      geminiConfigured: Boolean((process.env.GEMINI_API_KEY || "").trim()),
      geminiModel: resolveGeminiModel(),
      imageApiUrl:
        process.env.IMAGE_API_BASE_URL ||
        "https://smarttrip-india-image-api.onrender.com",
      timestamp: new Date().toISOString(),
    });
  });

  app.get("/api/destinations", (req, res) => {
    const q = String(req.query.q || "").trim().toLowerCase();
    const category = String(req.query.category || "All").trim();
    const monthParam = req.query.month ? String(req.query.month) : null;
    const month = MONTHS.includes(monthParam as MonthCode)
      ? (monthParam as MonthCode)
      : null;
    const limit = Math.min(300, Math.max(1, Number(req.query.limit || 60)));

    const pool = q.length >= 2 ? ALL_DESTINATIONS : CORE_DESTINATIONS;
    const filtered = pool
      .filter((d) => {
        const catOk = category === "All" || d.categories.includes(category);
        if (!catOk) {
          return false;
        }
        if (!q) {
          return true;
        }
        return (
          d.name.toLowerCase().includes(q) ||
          d.state.toLowerCase().includes(q) ||
          d.bestMonth.toLowerCase().includes(q)
        );
      })
      .slice(0, limit)
      .map((d) => ({
        ...d,
        activeScore: scoreForMonth(d, month),
        activeTempC: tempForMonth(d, month),
      }));

    res.json({
      count: filtered.length,
      month,
      destinations: filtered,
    });
  });

  app.get("/api/destinations/:id", (req, res) => {
    const dest = ALL_DESTINATIONS.find((d) => d.id === req.params.id);
    if (!dest) {
      res.status(404).json({ error: "Destination not found" });
      return;
    }
    res.json(dest);
  });

  app.get("/api/predict", async (req, res) => {
    const parsed = PredictBodySchema.safeParse({
      destinationId: req.query.destinationId,
      district: req.query.district,
      month: req.query.month || "Oct",
    });
    if (!parsed.success) {
      res.status(400).json({ error: "Invalid predict query parameters" });
      return;
    }
    const result = await runPythonPredict(parsed.data);
    res.json(result);
  });

  app.post("/api/predict", async (req, res) => {
    const parsed = PredictBodySchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: "Invalid predict body" });
      return;
    }
    const result = await runPythonPredict(parsed.data);
    res.json(result);
  });

  app.get("/api/photos/batch", async (req, res) => {
    const items = String(req.query.items || "").trim();
    if (!items) {
      res.status(400).json({ error: "Missing items parameter" });
      return;
    }
    const imageApiBase = (
      process.env.IMAGE_API_BASE_URL ||
      "https://smarttrip-india-image-api.onrender.com"
    )
      .trim()
      .replace(/\/+$/, "");

    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 7000);
    try {
      const upstream = await fetch(
        `${imageApiBase}/api/photos/batch?items=${encodeURIComponent(items)}`,
        { signal: controller.signal }
      );
      clearTimeout(timer);
      if (upstream.ok) {
        const json = await upstream.json();
        res.json(json);
        return;
      }
    } catch {
      clearTimeout(timer);
    }

    const cache = loadPhotoCache();
    const results = items.split(",").map((entry) => {
      const parts = entry.split("|").map((p) => p.trim());
      const place = parts[0] || "";
      const state = parts[1] || "";
      const key = `${place.toLowerCase()}|${state.toLowerCase()}`;
      const found = cache[key];
      return {
        place,
        state,
        imageUrl: found?.imageUrl || null,
        source: found?.imageUrl ? "local-photo-cache" : "none",
      };
    });
    res.json({ results });
  });

  app.post("/api/ai/chat", async (req, res) => {
    const parsed = ChatRequestSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: "Invalid chat request" });
      return;
    }
    const reply = await handleChatWithGemini({
      query: parsed.data.query,
      selectedMonth: parsed.data.selectedMonth ?? null,
      useFahrenheit: parsed.data.useFahrenheit,
      travelPreferences: parsed.data.travelPreferences,
      history: parsed.data.history,
    });
    res.json(reply);
  });

  app.post("/api/ai/itinerary", async (req, res) => {
    const parsed = ItineraryRequestSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: "Invalid itinerary request" });
      return;
    }
    const plan = await handleItineraryWithGemini(parsed.data);
    res.json(plan);
  });

  return app;
}
