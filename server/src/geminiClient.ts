import {
  ALL_DESTINATIONS,
  CORE_DESTINATIONS,
  DestinationRecord,
  MonthCode,
  formatBudget,
  formatTemp,
  inferMonthFromQuery,
  rainForMonth,
  scoreForMonth,
  tempForMonth,
} from "./data.js";

export interface ChatResponsePayload {
  id: string;
  isUser: false;
  text: string;
  timestampLabel: string;
  recommendedDestinationIds: string[];
  recommendedWindow?: string;
  weatherReasoning?: string;
  contextMonth?: MonthCode | null;
  source: "liveGemini" | "fallback";
  diagnosticMessage?: string;
}

export interface ItineraryDayPayload {
  dayNumber: number;
  title: string;
  activity: string;
  isSunny: boolean;
}

export interface ItineraryResponsePayload {
  id: string;
  destinationId: string;
  destinationName: string;
  state: string;
  month: MonthCode;
  daysCount: number;
  budgetInr: number;
  travelStyle: string;
  dateRangeLabel: string;
  note: string;
  days: ItineraryDayPayload[];
  source: "liveGemini" | "fallback";
  diagnosticMessage?: string;
}

function buildFallbackChat(params: {
  query: string;
  selectedMonth: MonthCode | null;
  useFahrenheit: boolean;
  diagnosticMessage: string;
}): ChatResponsePayload {
  const lower = params.query.toLowerCase();
  const queryMonth = inferMonthFromQuery(params.query) ?? params.selectedMonth;
  const pick = (id: string) =>
    CORE_DESTINATIONS.find((d) => d.id === id) || CORE_DESTINATIONS[0];

  if (
    lower.includes("rajasthan") ||
    lower.includes("jaipur") ||
    lower.includes("udaipur") ||
    lower.includes("heritage")
  ) {
    const udaipur = pick("udaipur");
    const jaipur = pick("jaipur");
    const m = queryMonth ?? udaipur.bestMonth;
    return {
      id: `bot_${Date.now()}`,
      isUser: false,
      text: `For a weather-safe Rajasthan circuit in ${m}, pair Udaipur (${formatTemp(tempForMonth(udaipur, m), params.useFahrenheit)}, ${scoreForMonth(udaipur, m)}/100) and Jaipur (${formatTemp(tempForMonth(jaipur, m), params.useFahrenheit)}, ${scoreForMonth(jaipur, m)}/100).`,
      timestampLabel: "Just now",
      recommendedDestinationIds: ["udaipur", "jaipur"],
      recommendedWindow: `${m} heritage window`,
      weatherReasoning: `Historical ${m} data shows ${rainForMonth(udaipur, m)} mm rain in Udaipur and ${rainForMonth(jaipur, m)} mm in Jaipur with ${udaipur.rainRisk.toLowerCase()} rain risk.`,
      contextMonth: m,
      source: "fallback",
      diagnosticMessage: params.diagnosticMessage,
    };
  }

  if (
    lower.includes("beach") ||
    lower.includes("goa") ||
    lower.includes("andaman") ||
    lower.includes("island") ||
    lower.includes("feb")
  ) {
    const andaman = pick("andaman");
    const goa = pick("goa");
    const m = queryMonth ?? andaman.bestMonth;
    return {
      id: `bot_${Date.now()}`,
      isUser: false,
      text: `Andaman scores ${scoreForMonth(andaman, m)}/100 in ${m} (${formatTemp(tempForMonth(andaman, m), params.useFahrenheit)}) with calm turquoise lagoons, while Goa averages ${formatTemp(tempForMonth(goa, m), params.useFahrenheit)} (${scoreForMonth(goa, m)}/100).`,
      timestampLabel: "Just now",
      recommendedDestinationIds: ["andaman", "goa"],
      recommendedWindow: `${m} coastal window`,
      weatherReasoning: `Historical ${m} rainfall sits near ${rainForMonth(andaman, m)} mm in Andaman and ${rainForMonth(goa, m)} mm in Goa.`,
      contextMonth: m,
      source: "fallback",
      diagnosticMessage: params.diagnosticMessage,
    };
  }

  if (
    lower.includes("hill") ||
    lower.includes("manali") ||
    lower.includes("munnar") ||
    lower.includes("oct") ||
    lower.includes("15k") ||
    lower.includes("budget")
  ) {
    const manali = pick("manali");
    const munnar = pick("munnar");
    const m = queryMonth ?? "Oct";
    return {
      id: `bot_${Date.now()}`,
      isUser: false,
      text: `Manali (${formatBudget(manali.idealBudgetInr)}) and Munnar (${formatBudget(munnar.idealBudgetInr)}) both fit under ₹15k for ${m} (${formatTemp(tempForMonth(manali, m), params.useFahrenheit)}, ${scoreForMonth(manali, m)}/100 and ${formatTemp(tempForMonth(munnar, m), params.useFahrenheit)}, ${scoreForMonth(munnar, m)}/100).`,
      timestampLabel: "Just now",
      recommendedDestinationIds: ["manali", "munnar"],
      recommendedWindow: `${m} mountain window`,
      weatherReasoning: `In ${m}, Manali averages ${formatTemp(tempForMonth(manali, m), params.useFahrenheit)} (${rainForMonth(manali, m)} mm rain) during ${manali.topEvent}.`,
      contextMonth: m,
      source: "fallback",
      diagnosticMessage: params.diagnosticMessage,
    };
  }

  const manali = pick("manali");
  const rishikesh = pick("rishikesh");
  const coorg = pick("coorg");
  const m = queryMonth ?? params.selectedMonth;
  return {
    id: `bot_${Date.now()}`,
    isUser: false,
    text: `For ${m ?? "the best seasonal"} travel, Manali (${formatTemp(tempForMonth(manali, m), params.useFahrenheit)}, ${scoreForMonth(manali, m)}/100), Rishikesh (${formatTemp(tempForMonth(rishikesh, m), params.useFahrenheit)}, ${scoreForMonth(rishikesh, m)}/100), and Coorg (${formatTemp(tempForMonth(coorg, m), params.useFahrenheit)}, ${scoreForMonth(coorg, m)}/100) offer distinct climate and budget options.`,
    timestampLabel: "Just now",
    recommendedDestinationIds: ["manali", "rishikesh", "coorg"],
    recommendedWindow: m ? `${m} window` : "Best seasonal window",
    weatherReasoning: `Temperatures reflect the active ${m ?? "peak"} monthly weather profile.`,
    contextMonth: m,
    source: "fallback",
    diagnosticMessage: params.diagnosticMessage,
  };
}

function buildFallbackItinerary(params: {
  destination: DestinationRecord;
  month: MonthCode;
  daysCount: number;
  budgetInr: number;
  travelStyle: string;
  diagnosticMessage: string;
}): ItineraryResponsePayload {
  const rainMm = rainForMonth(params.destination, params.month);
  const tempC = tempForMonth(params.destination, params.month);
  const isWet = rainMm >= 160;
  const endDay = 11 + params.daysCount;
  const weatherNote = isWet
    ? `Carry light rain gear for ${params.month} showers (${rainMm}mm avg).`
    : tempC <= 10
    ? `Layer up for crisp ${params.month} air (~${tempC}°C).`
    : `Ideal ${params.month} skies (~${tempC}°C).`;

  const days: ItineraryDayPayload[] = Array.from(
    { length: params.daysCount },
    (_, i) => ({
      dayNumber: i + 1,
      title:
        i === 0
          ? `Arrival in ${params.destination.name}`
          : i === 1
          ? `${params.destination.name} Signature Highlights`
          : i === 2
          ? `${params.destination.topEvent} & Local Trails`
          : `${params.destination.name} Leisure Day ${i + 1}`,
      activity: `Curated ${params.travelStyle} exploration in ${params.destination.name}, ${params.destination.state} tailored for ₹${params.budgetInr}. ${weatherNote}`,
      isSunny: !isWet || i % 2 === 0,
    })
  );

  return {
    id: `gen_${Date.now()}`,
    destinationId: params.destination.id,
    destinationName: params.destination.name,
    state: params.destination.state,
    month: params.month,
    daysCount: params.daysCount,
    budgetInr: params.budgetInr,
    travelStyle: params.travelStyle,
    dateRangeLabel: `${params.month} 12 – ${params.month} ${endDay}`,
    note: `${params.travelStyle} itinerary crafted for ${params.month} weather.`,
    days,
    source: "fallback",
    diagnosticMessage: params.diagnosticMessage,
  };
}

async function callGeminiJson(params: {
  systemInstruction: string;
  prompt: string;
}): Promise<Record<string, unknown> | null> {
  const apiKey = (process.env.GEMINI_API_KEY || "").trim();
  if (!apiKey) {
    return null;
  }
  const model = (process.env.GEMINI_MODEL || "gemini-2.5-flash").trim();
  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent?key=${encodeURIComponent(apiKey)}`;

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 16000);
  try {
    const res = await fetch(endpoint, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      signal: controller.signal,
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: params.systemInstruction }] },
        contents: [{ role: "user", parts: [{ text: params.prompt }] }],
        generationConfig: {
          temperature: 0.4,
          responseMimeType: "application/json",
        },
      }),
    });
    clearTimeout(timer);
    if (!res.ok) {
      throw new Error(`Gemini HTTP ${res.status}`);
    }
    const json = (await res.json()) as {
      candidates?: Array<{
        content?: { parts?: Array<{ text?: string }> };
      }>;
    };
    const rawText = json.candidates?.[0]?.content?.parts?.[0]?.text || "";
    if (!rawText.trim()) {
      return null;
    }
    const start = rawText.indexOf("{");
    const end = rawText.lastIndexOf("}");
    if (start === -1 || end <= start) {
      return null;
    }
    return JSON.parse(rawText.slice(start, end + 1)) as Record<string, unknown>;
  } catch {
    clearTimeout(timer);
    return null;
  }
}

export async function handleChatWithGemini(params: {
  query: string;
  selectedMonth: MonthCode | null;
  useFahrenheit: boolean;
  travelPreferences: string[];
  history: Array<{ isUser: boolean; text: string }>;
}): Promise<ChatResponsePayload> {
  const apiKey = (process.env.GEMINI_API_KEY || "").trim();
  if (!apiKey) {
    return buildFallbackChat({
      query: params.query,
      selectedMonth: params.selectedMonth,
      useFahrenheit: params.useFahrenheit,
      diagnosticMessage:
        "GEMINI_API_KEY not configured on server; using deterministic travel intelligence.",
    });
  }

  const catalogLines = CORE_DESTINATIONS.map((dest) => {
    const m = params.selectedMonth ?? dest.bestMonth;
    return `- id=${dest.id} | ${dest.name} (${dest.state}) | ${m}: ${scoreForMonth(dest, m)}/100, temp=${formatTemp(tempForMonth(dest, m), params.useFahrenheit)}, rainRisk=${dest.rainRisk}, budget=₹${dest.idealBudgetInr}`;
  }).join("\n");

  const systemInstruction = `You are SmartTrip India AI. Return JSON with keys: reply (string), recommendedWindow (string), weatherReasoning (string), recommendedDestinationIds (array of 1-3 catalog ids).\nCatalog:\n${catalogLines}`;
  const historyText = params.history
    .slice(-6)
    .map((h) => `${h.isUser ? "User" : "Assistant"}: ${h.text}`)
    .join("\n");
  const prompt = `${historyText ? `${historyText}\n` : ""}Current user question: ${params.query}`;

  const parsed = await callGeminiJson({ systemInstruction, prompt });
  if (!parsed || typeof parsed.reply !== "string" || !parsed.reply.trim()) {
    return buildFallbackChat({
      query: params.query,
      selectedMonth: params.selectedMonth,
      useFahrenheit: params.useFahrenheit,
      diagnosticMessage:
        "Gemini service unavailable; using deterministic travel intelligence.",
    });
  }

  const knownIds = new Set(ALL_DESTINATIONS.map((d) => d.id));
  const rawIds = Array.isArray(parsed.recommendedDestinationIds)
    ? parsed.recommendedDestinationIds
    : [];
  const validIds = rawIds
    .map((x) => String(x).trim().toLowerCase())
    .filter((id) => knownIds.has(id))
    .slice(0, 3);

  return {
    id: `bot_${Date.now()}`,
    isUser: false,
    text: parsed.reply.trim(),
    timestampLabel: "Just now",
    recommendedDestinationIds: validIds.length > 0 ? validIds : ["manali"],
    recommendedWindow:
      typeof parsed.recommendedWindow === "string"
        ? parsed.recommendedWindow
        : undefined,
    weatherReasoning:
      typeof parsed.weatherReasoning === "string"
        ? parsed.weatherReasoning
        : undefined,
    contextMonth: inferMonthFromQuery(params.query) ?? params.selectedMonth,
    source: "liveGemini",
  };
}

export async function handleItineraryWithGemini(params: {
  destinationId: string;
  month: MonthCode;
  daysCount: number;
  budgetInr: number;
  travelStyle: string;
  useFahrenheit: boolean;
}): Promise<ItineraryResponsePayload> {
  const destination =
    ALL_DESTINATIONS.find((d) => d.id === params.destinationId) ||
    CORE_DESTINATIONS[0];

  const apiKey = (process.env.GEMINI_API_KEY || "").trim();
  if (!apiKey) {
    return buildFallbackItinerary({
      destination,
      month: params.month,
      daysCount: params.daysCount,
      budgetInr: params.budgetInr,
      travelStyle: params.travelStyle,
      diagnosticMessage:
        "GEMINI_API_KEY not configured on server; using deterministic itinerary planner.",
    });
  }

  const score = scoreForMonth(destination, params.month);
  const temp = formatTemp(
    tempForMonth(destination, params.month),
    params.useFahrenheit
  );
  const systemInstruction =
    "You are SmartTrip India AI Itinerary Planner. Return JSON with keys: dateRangeLabel (string), note (string), days (array of {dayNumber, title, activity, isSunny}).";
  const prompt = `Create a ${params.daysCount}-day itinerary for ${destination.name}, ${destination.state} in ${params.month}. Travel style: ${params.travelStyle}. Budget: ₹${params.budgetInr}. Weather suitability: ${score}/100, avg temp ${temp}, rain risk ${destination.rainRisk}.`;

  const parsed = await callGeminiJson({ systemInstruction, prompt });
  const rawDays = parsed?.days;
  if (!parsed || !Array.isArray(rawDays) || rawDays.length === 0) {
    return buildFallbackItinerary({
      destination,
      month: params.month,
      daysCount: params.daysCount,
      budgetInr: params.budgetInr,
      travelStyle: params.travelStyle,
      diagnosticMessage:
        "Gemini service unavailable; using deterministic itinerary planner.",
    });
  }

  const days: ItineraryDayPayload[] = rawDays
    .slice(0, params.daysCount)
    .map((item, idx) => {
      const obj = item as Record<string, unknown>;
      return {
        dayNumber: idx + 1,
        title: String(obj.title || `Day ${idx + 1}`),
        activity: String(obj.activity || `Explore ${destination.name}`),
        isSunny: obj.isSunny !== false,
      };
    });

  const endDay = 11 + params.daysCount;
  return {
    id: `gen_${Date.now()}`,
    destinationId: destination.id,
    destinationName: destination.name,
    state: destination.state,
    month: params.month,
    daysCount: params.daysCount,
    budgetInr: params.budgetInr,
    travelStyle: params.travelStyle,
    dateRangeLabel:
      typeof parsed.dateRangeLabel === "string" && parsed.dateRangeLabel.trim()
        ? parsed.dateRangeLabel.trim()
        : `${params.month} 12 – ${params.month} ${endDay}`,
    note:
      typeof parsed.note === "string" && parsed.note.trim()
        ? parsed.note.trim()
        : `${params.travelStyle} itinerary crafted for ${params.month} weather.`,
    days,
    source: "liveGemini",
  };
}
