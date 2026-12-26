import {
  buildFallbackChatReply,
  buildFallbackTripPlan,
} from "@/lib/fallbackAi";
import {
  ChatMessage,
  Destination,
  MonthCode,
  TravelStyle,
  TripPlan,
} from "@/types/smarttrip";

function getApiBaseUrl(): string {
  return (process.env.NEXT_PUBLIC_API_BASE_URL || "")
    .trim()
    .replace(/\/+$/, "");
}

export async function sendAiChatRequest(params: {
  query: string;
  selectedMonth: MonthCode | null;
  useFahrenheit: boolean;
  travelPreferences: string[];
  catalog: Destination[];
  history: ChatMessage[];
}): Promise<ChatMessage> {
  const baseUrl = getApiBaseUrl();
  if (!baseUrl) {
    return buildFallbackChatReply(
      params.query,
      params.catalog,
      params.selectedMonth,
      params.useFahrenheit,
      "Connected in offline/demo mode (configure NEXT_PUBLIC_API_BASE_URL for live Gemini)."
    );
  }

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 18000);
  try {
    const res = await fetch(`${baseUrl}/api/ai/chat`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      signal: controller.signal,
      body: JSON.stringify({
        query: params.query,
        selectedMonth: params.selectedMonth,
        useFahrenheit: params.useFahrenheit,
        travelPreferences: params.travelPreferences,
        history: params.history.slice(-6).map((m) => ({
          isUser: m.isUser,
          text: m.text,
        })),
      }),
    });
    clearTimeout(timer);
    if (!res.ok) {
      throw new Error(`API returned HTTP ${res.status}`);
    }
    const data = (await res.json()) as Partial<ChatMessage>;
    if (!data.text) {
      throw new Error("API omitted reply text");
    }
    return {
      id: data.id || `bot_${Date.now()}`,
      isUser: false,
      text: data.text,
      timestampLabel: "Just now",
      recommendedDestinationIds: data.recommendedDestinationIds || ["manali"],
      recommendedWindow: data.recommendedWindow,
      weatherReasoning: data.weatherReasoning,
      contextMonth: data.contextMonth ?? params.selectedMonth,
      source: data.source || "fallback",
      diagnosticMessage: data.diagnosticMessage,
    };
  } catch (err) {
    clearTimeout(timer);
    const reason =
      err instanceof Error && err.name === "AbortError"
        ? "AI backend timed out; using deterministic seasonal intelligence."
        : "AI backend unreachable; using deterministic seasonal intelligence.";
    return buildFallbackChatReply(
      params.query,
      params.catalog,
      params.selectedMonth,
      params.useFahrenheit,
      reason
    );
  }
}

export async function generateItineraryRequest(params: {
  destination: Destination;
  month: MonthCode;
  daysCount: number;
  budgetInr: number;
  travelStyle: TravelStyle;
  useFahrenheit: boolean;
}): Promise<TripPlan> {
  const baseUrl = getApiBaseUrl();
  if (!baseUrl) {
    return buildFallbackTripPlan({
      destination: params.destination,
      month: params.month,
      daysCount: params.daysCount,
      budgetInr: params.budgetInr,
      travelStyle: params.travelStyle,
      diagnosticMessage:
        "Offline itinerary planner active (configure NEXT_PUBLIC_API_BASE_URL for live Gemini).",
    });
  }

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 20000);
  try {
    const res = await fetch(`${baseUrl}/api/ai/itinerary`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      signal: controller.signal,
      body: JSON.stringify({
        destinationId: params.destination.id,
        month: params.month,
        daysCount: params.daysCount,
        budgetInr: params.budgetInr,
        travelStyle: params.travelStyle,
        useFahrenheit: params.useFahrenheit,
      }),
    });
    clearTimeout(timer);
    if (!res.ok) {
      throw new Error(`API returned HTTP ${res.status}`);
    }
    const data = (await res.json()) as Partial<TripPlan>;
    if (!data.days || data.days.length === 0) {
      throw new Error("API returned empty itinerary");
    }
    return {
      id: data.id || `gen_${Date.now()}`,
      destinationId: data.destinationId || params.destination.id,
      destinationName: data.destinationName || params.destination.name,
      state: data.state || params.destination.state,
      month: (data.month as MonthCode) || params.month,
      daysCount: data.daysCount || params.daysCount,
      budgetInr: data.budgetInr || params.budgetInr,
      travelStyle: (data.travelStyle as TravelStyle) || params.travelStyle,
      dateRangeLabel:
        data.dateRangeLabel || `${params.month} 12 – ${params.month} ${11 + params.daysCount}`,
      note:
        data.note ||
        `${params.travelStyle} itinerary crafted for ${params.month} weather.`,
      days: data.days,
      source: data.source || "fallback",
      diagnosticMessage: data.diagnosticMessage,
    };
  } catch (err) {
    clearTimeout(timer);
    const reason =
      err instanceof Error && err.name === "AbortError"
        ? "Itinerary API timed out; using offline planner."
        : "Itinerary API unreachable; using offline planner.";
    return buildFallbackTripPlan({
      destination: params.destination,
      month: params.month,
      daysCount: params.daysCount,
      budgetInr: params.budgetInr,
      travelStyle: params.travelStyle,
      diagnosticMessage: reason,
    });
  }
}

export interface MlPredictionResult {
  district: string;
  state: string;
  terrainType: string;
  month: MonthCode;
  avgTempC: number;
  avgRainfallMm: number;
  suitabilityScore: number;
  label: string;
  source: "python-sklearn" | "cached-model" | "local-catalog";
}

export async function fetchMlPrediction(
  destinationId: string,
  month: MonthCode
): Promise<MlPredictionResult | null> {
  const baseUrl = getApiBaseUrl();
  if (!baseUrl) {
    return null;
  }
  try {
    const res = await fetch(
      `${baseUrl}/api/predict?destinationId=${encodeURIComponent(destinationId)}&month=${encodeURIComponent(month)}`
    );
    if (!res.ok) {
      return null;
    }
    return (await res.json()) as MlPredictionResult;
  } catch {
    return null;
  }
}
