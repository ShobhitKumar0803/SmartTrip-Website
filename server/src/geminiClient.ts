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
  isTravelRelated?: boolean;
  source: "liveGemini" | "fallback";
  diagnosticMessage?: string;
}

const OFF_TOPIC_REFUSAL_MESSAGE =
  "I'm SmartTrip AI, your India travel planner! I can only help with Indian destinations, weather & seasonal scores, trip itineraries, budgets, transport, stays, food, local culture, and packing. Try asking about places like Manali, Goa, or Rajasthan.";

const TRAVEL_DOMAIN_SIGNAL_RE =
  /\b(india|indian|trip|trips|travel|traveling|travelling|tour|tourism|itinerary|itineraries|plan|planning|planner|vacation|holiday|getaway|weekend|destination|destinations|place|places|visit|explore|sightseeing|weather|climate|season|seasonal|temperature|temp|rain|rainfall|monsoon|winter|summer|autumn|spring|snow|crowd|crowds|budget|cost|price|prices|expense|hotel|hotels|stay|stays|resort|resorts|hostel|homestay|flight|flights|train|trains|bus|buses|drive|road|route|routes|transport|pack|packing|clothes|clothing|food|cuisine|restaurant|festival|festivals|temple|temples|fort|forts|palace|palaces|beach|beaches|hill|hills|mountain|mountains|valley|valleys|lake|lakes|trek|trekking|hiking|rafting|safari|camp|camping|airport|station|honeymoon|solo|family|couple|friends|days|day|inr|rupees|delhi|mumbai|bengaluru|bangalore|kolkata|chennai|hyderabad|pune|kerala|rajasthan|himachal|ladakh|uttarakhand|kashmir|sikkim|meghalaya|assam|varanasi|agra|shimla|mussoorie|nainital|kasol|spiti|hampi|mysore|ooty|kodaikanal|pondicherry|andaman|goa|manali|udaipur|jaipur|munnar|leh|rishikesh|coorg|darjeeling|alleppey|bhopal|kullu|pangong|solang|cardamom)\b/i;

const OBVIOUS_OFF_TOPIC_RE =
  /^\s*(what is|what's|whats|who is|who was|define|definition of|meaning of|explain|solve|calculate|compute|convert|write|generate|debug|fix|translate|summarize)\b|\b(python|javascript|typescript|java|c\+\+|html|css|sql|react|node\.js|algorithm|coding|program|programming|compiler|regex|equation|calculus|algebra|geometry|math|derivative|integral|homework|assignment|essay|poem|poetry|joke|riddle|politics|election|president|prime minister|parliament|stock market|crypto|bitcoin|ethereum|dog|dogs|cat|cats|tree|trees|animal|animals|biology|physics|chemistry|photosynthesis|gravity|planet|universe)\b|^\s*\d+\s*[\+\-\*\/\%\^]\s*\d+/i;

const CATALOG_NAME_TOKENS = new Set(
  ALL_DESTINATIONS.flatMap((d) => [
    d.name.toLowerCase(),
    d.state.toLowerCase(),
  ]).filter((token) => token.length >= 3)
);

export function isOffTopicQuery(query: string): boolean {
  const trimmed = query.trim();
  if (!trimmed) {
    return false;
  }
  const lower = trimmed.toLowerCase();
  if (inferMonthFromQuery(lower) !== null) {
    return false;
  }
  if (TRAVEL_DOMAIN_SIGNAL_RE.test(lower) || /₹|\b\d+\s*k\b/i.test(lower)) {
    return false;
  }
  for (const token of CATALOG_NAME_TOKENS) {
    if (lower.includes(token)) {
      return false;
    }
  }
  return OBVIOUS_OFF_TOPIC_RE.test(lower);
}

function buildOffTopicRefusal(params: {
  source: "liveGemini" | "fallback";
  text?: string;
  diagnosticMessage?: string;
}): ChatResponsePayload {
  return {
    id: `bot_${Date.now()}`,
    isUser: false,
    text: params.text?.trim() || OFF_TOPIC_REFUSAL_MESSAGE,
    timestampLabel: "Just now",
    recommendedDestinationIds: [],
    contextMonth: null,
    isTravelRelated: false,
    source: params.source,
    diagnosticMessage: params.diagnosticMessage,
  };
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

export const DEFAULT_GEMINI_MODEL = "gemini-3.5-flash-lite";
const TOTAL_GEMINI_BUDGET_MS = 16000;
const MIN_ATTEMPT_BUDGET_MS = 2000;
const MAX_ATTEMPT_TIMEOUT_MS = 9000;
const AI_CACHE_TTL_MS = 5 * 60 * 1000;
const MAX_AI_CACHE_ENTRIES = 200;
const TRANSIENT_HTTP_STATUSES = new Set([408, 429, 500, 502, 503, 504]);

interface CacheEntry<T> {
  expiresAt: number;
  payload: T;
}

const chatResponseCache = new Map<string, CacheEntry<ChatResponsePayload>>();
const itineraryResponseCache = new Map<
  string,
  CacheEntry<ItineraryResponsePayload>
>();

export function clearAiResponseCache(): void {
  chatResponseCache.clear();
  itineraryResponseCache.clear();
}

function getCachedValue<T>(
  cache: Map<string, CacheEntry<T>>,
  key: string
): T | null {
  const entry = cache.get(key);
  if (!entry) {
    return null;
  }
  if (Date.now() > entry.expiresAt) {
    cache.delete(key);
    return null;
  }
  return entry.payload;
}

function setCachedValue<T>(
  cache: Map<string, CacheEntry<T>>,
  key: string,
  payload: T
): void {
  if (cache.size >= MAX_AI_CACHE_ENTRIES) {
    const oldestKey = cache.keys().next().value;
    if (oldestKey !== undefined) {
      cache.delete(oldestKey);
    }
  }
  cache.set(key, {
    expiresAt: Date.now() + AI_CACHE_TTL_MS,
    payload,
  });
}

function normalizeCacheText(value: string): string {
  return value.trim().toLowerCase().replace(/\s+/g, " ");
}

function buildChatCacheKey(params: {
  query: string;
  selectedMonth: MonthCode | null;
  useFahrenheit: boolean;
  travelPreferences: string[];
  history: Array<{ isUser: boolean; text: string }>;
}): string {
  const normalizedQuery = normalizeCacheText(params.query);
  const prefs = [...params.travelPreferences]
    .map((p) => normalizeCacheText(p))
    .sort()
    .join(",");
  const histTail = params.history
    .slice(-4)
    .map((h) => `${h.isUser ? "u" : "a"}:${normalizeCacheText(h.text)}`)
    .join("|");
  return `chat|${normalizedQuery}|${params.selectedMonth || "any"}|${params.useFahrenheit ? "F" : "C"}|${prefs}|${histTail}`;
}

function buildItineraryCacheKey(params: {
  destinationId: string;
  month: MonthCode;
  daysCount: number;
  budgetInr: number;
  travelStyle: string;
  useFahrenheit: boolean;
}): string {
  return `itin|${params.destinationId.trim().toLowerCase()}|${params.month}|${params.daysCount}|${Math.round(params.budgetInr)}|${normalizeCacheText(params.travelStyle)}|${params.useFahrenheit ? "F" : "C"}`;
}

export function resolveGeminiModel(): string {
  const raw = (process.env.GEMINI_MODEL || "").trim().replace(/^models\//i, "");
  return raw || DEFAULT_GEMINI_MODEL;
}

export function resolveFallbackGeminiModel(primaryModel: string): string | null {
  const raw = (process.env.GEMINI_FALLBACK_MODEL || "")
    .trim()
    .replace(/^models\//i, "");
  if (!raw || raw === primaryModel) {
    return null;
  }
  return raw;
}

function sanitizeDiagnosticText(input: string, maxLen = 220): string {
  const cleaned = input
    .replace(/([?&]key=)[^&\s"']+/gi, "$1[REDACTED]")
    .replace(/AIza[0-9A-Za-z_-]{20,}/g, "[REDACTED]")
    .replace(/\s+/g, " ")
    .trim();
  if (cleaned.length <= maxLen) {
    return cleaned;
  }
  return `${cleaned.slice(0, maxLen - 3)}...`;
}

function sleepWithBudget(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

type GeminiCallResult =
  | { ok: true; data: Record<string, unknown>; model: string }
  | {
      ok: false;
      diagnostic: string;
      model: string;
      retryable: boolean;
      allowFailover: boolean;
    };

async function callSingleGeminiAttempt(params: {
  model: string;
  apiKey: string;
  systemInstruction: string;
  prompt: string;
  timeoutMs: number;
}): Promise<GeminiCallResult> {
  const { model, apiKey, timeoutMs } = params;
  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`;

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const res = await fetch(endpoint, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-goog-api-key": apiKey,
      },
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
    const rawBody = await res.text();
    if (!res.ok) {
      let errorCode: number | string = res.status;
      let errorStatus = "";
      let errorMessage = rawBody || res.statusText || "Upstream error";
      try {
        const errJson = JSON.parse(rawBody) as {
          error?: { code?: number; message?: string; status?: string };
        };
        if (errJson.error) {
          errorCode = errJson.error.code ?? res.status;
          errorStatus = errJson.error.status || "";
          errorMessage = errJson.error.message || errorMessage;
        }
      } catch {
      }
      const safeMessage = sanitizeDiagnosticText(errorMessage);
      console.error("[Gemini] Upstream HTTP error", {
        model,
        httpStatus: res.status,
        errorCode,
        errorStatus: errorStatus || undefined,
        message: safeMessage,
      });
      const codeLabel = errorStatus
        ? `HTTP ${res.status} (${errorCode}/${errorStatus})`
        : `HTTP ${res.status} (code ${errorCode})`;
      const isTransient = TRANSIENT_HTTP_STATUSES.has(res.status);
      return {
        ok: false,
        model,
        diagnostic: `Gemini ${codeLabel} for ${model}: ${safeMessage}`,
        retryable: isTransient,
        allowFailover: isTransient || res.status === 404,
      };
    }

    const json = JSON.parse(rawBody) as {
      promptFeedback?: { blockReason?: string };
      candidates?: Array<{
        finishReason?: string;
        content?: { parts?: Array<{ text?: string }> };
      }>;
    };
    const rawText = json.candidates?.[0]?.content?.parts?.[0]?.text || "";
    if (!rawText.trim()) {
      const reason =
        json.promptFeedback?.blockReason ||
        json.candidates?.[0]?.finishReason ||
        "empty candidate";
      console.error("[Gemini] Empty response payload", {
        model,
        reason,
      });
      return {
        ok: false,
        model,
        diagnostic: `Gemini returned empty content (${sanitizeDiagnosticText(reason)}) for ${model}`,
        retryable: false,
        allowFailover: true,
      };
    }
    const start = rawText.indexOf("{");
    const end = rawText.lastIndexOf("}");
    if (start === -1 || end <= start) {
      console.error("[Gemini] Non-JSON text payload", {
        model,
        preview: sanitizeDiagnosticText(rawText, 120),
      });
      return {
        ok: false,
        model,
        diagnostic: `Gemini returned non-JSON payload for ${model}`,
        retryable: false,
        allowFailover: true,
      };
    }
    const parsed = JSON.parse(rawText.slice(start, end + 1)) as Record<
      string,
      unknown
    >;
    return { ok: true, data: parsed, model };
  } catch (err) {
    clearTimeout(timer);
    const errObj = err as {
      name?: string;
      code?: string;
      message?: string;
      cause?: { code?: string; message?: string };
    };
    const name = errObj?.name || "Error";
    const code = errObj?.cause?.code || errObj?.code;
    const rawMsg =
      name === "AbortError"
        ? `Request timed out after ${timeoutMs}ms`
        : errObj?.cause?.message || errObj?.message || "Unknown network error";
    const safeMsg = sanitizeDiagnosticText(rawMsg);
    console.error("[Gemini] Request failed", {
      model,
      name,
      code: code || undefined,
      message: safeMsg,
    });
    const codeSuffix = code ? ` [${code}]` : "";
    return {
      ok: false,
      model,
      diagnostic: `Gemini request failed (${name}${codeSuffix}) for ${model}: ${safeMsg}`,
      retryable: true,
      allowFailover: true,
    };
  }
}

async function callGeminiJson(params: {
  systemInstruction: string;
  prompt: string;
}): Promise<GeminiCallResult> {
  const primaryModel = resolveGeminiModel();
  const apiKey = (process.env.GEMINI_API_KEY || "").trim();
  if (!apiKey) {
    return {
      ok: false,
      model: primaryModel,
      diagnostic: "GEMINI_API_KEY not configured on server",
      retryable: false,
      allowFailover: false,
    };
  }

  const deadline = Date.now() + TOTAL_GEMINI_BUDGET_MS;
  let lastResult: GeminiCallResult = {
    ok: false,
    model: primaryModel,
    diagnostic: `Gemini request budget exceeded for ${primaryModel}`,
    retryable: false,
    allowFailover: false,
  };

  for (let attempt = 0; attempt < 2; attempt += 1) {
    const remaining = deadline - Date.now();
    if (remaining < MIN_ATTEMPT_BUDGET_MS) {
      break;
    }
    const timeoutMs = Math.min(MAX_ATTEMPT_TIMEOUT_MS, remaining);
    lastResult = await callSingleGeminiAttempt({
      model: primaryModel,
      apiKey,
      systemInstruction: params.systemInstruction,
      prompt: params.prompt,
      timeoutMs,
    });
    if (lastResult.ok) {
      return lastResult;
    }
    if (!lastResult.retryable || attempt === 1) {
      break;
    }
    const jitterMs = 150 + Math.floor(Math.random() * 200);
    if (deadline - Date.now() <= MIN_ATTEMPT_BUDGET_MS + jitterMs) {
      break;
    }
    await sleepWithBudget(jitterMs);
  }

  const fallbackModel = resolveFallbackGeminiModel(primaryModel);
  if (
    !lastResult.ok &&
    lastResult.allowFailover &&
    fallbackModel &&
    deadline - Date.now() >= MIN_ATTEMPT_BUDGET_MS
  ) {
    const remaining = deadline - Date.now();
    const failoverResult = await callSingleGeminiAttempt({
      model: fallbackModel,
      apiKey,
      systemInstruction: params.systemInstruction,
      prompt: params.prompt,
      timeoutMs: Math.min(MAX_ATTEMPT_TIMEOUT_MS, remaining),
    });
    if (failoverResult.ok) {
      return failoverResult;
    }
    return failoverResult;
  }

  return lastResult;
}

export async function handleChatWithGemini(params: {
  query: string;
  selectedMonth: MonthCode | null;
  useFahrenheit: boolean;
  travelPreferences: string[];
  history: Array<{ isUser: boolean; text: string }>;
}): Promise<ChatResponsePayload> {
  if (isOffTopicQuery(params.query)) {
    return buildOffTopicRefusal({
      source: "fallback",
      diagnosticMessage: "Off-topic query declined by SmartTrip travel guardrail.",
    });
  }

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

  const chatCacheKey = buildChatCacheKey(params);
  const cachedChat = getCachedValue(chatResponseCache, chatCacheKey);
  if (cachedChat) {
    return {
      ...cachedChat,
      id: `bot_${Date.now()}`,
    };
  }

  const catalogLines = CORE_DESTINATIONS.map((dest) => {
    const m = params.selectedMonth ?? dest.bestMonth;
    return `- id=${dest.id} | ${dest.name} (${dest.state}) | ${m}: ${scoreForMonth(dest, m)}/100, temp=${formatTemp(tempForMonth(dest, m), params.useFahrenheit)}, rainRisk=${dest.rainRisk}, budget=₹${dest.idealBudgetInr}`;
  }).join("\n");

  const systemInstruction = [
    "You are SmartTrip India AI, strictly dedicated to travel in India.",
    "Allowed topics ONLY: Indian destinations, weather, seasons, itineraries, trip budgets, transport, stays, food, local culture, and packing.",
    "Strictly refuse ANY off-topic prompt (including general trivia, coding, math, definitions such as 'what is a dog' or 'what is a tree', politics, or homework).",
    "Return JSON with keys: isTravelRelated (boolean), reply (string), recommendedWindow (string), weatherReasoning (string), recommendedDestinationIds (array of 1-3 catalog ids).",
    "If the prompt is off-topic, set isTravelRelated to false, recommendedDestinationIds to [], recommendedWindow to '', weatherReasoning to '', and set reply to a brief, polite SmartTrip-branded message redirecting the user back to India trip planning.",
    `Catalog:\n${catalogLines}`,
  ].join("\n");
  const historyText = params.history
    .slice(-6)
    .map((h) => `${h.isUser ? "User" : "Assistant"}: ${h.text}`)
    .join("\n");
  const prompt = `${historyText ? `${historyText}\n` : ""}Current user question: ${params.query}`;

  const result = await callGeminiJson({ systemInstruction, prompt });
  if (!result.ok) {
    return buildFallbackChat({
      query: params.query,
      selectedMonth: params.selectedMonth,
      useFahrenheit: params.useFahrenheit,
      diagnosticMessage: `${result.diagnostic}; using deterministic travel intelligence.`,
    });
  }
  const parsed = result.data;
  if (parsed.isTravelRelated === false) {
    return buildOffTopicRefusal({
      source: "liveGemini",
      text: typeof parsed.reply === "string" ? parsed.reply : undefined,
    });
  }
  if (typeof parsed.reply !== "string" || !parsed.reply.trim()) {
    console.error("[Gemini] Chat JSON missing reply field", {
      model: result.model,
    });
    return buildFallbackChat({
      query: params.query,
      selectedMonth: params.selectedMonth,
      useFahrenheit: params.useFahrenheit,
      diagnosticMessage: `Gemini response omitted reply field (${result.model}); using deterministic travel intelligence.`,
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

  const liveChatResponse: ChatResponsePayload = {
    id: `bot_${Date.now()}`,
    isUser: false,
    text: parsed.reply.trim(),
    timestampLabel: "Just now",
    recommendedDestinationIds: validIds.length > 0 ? validIds : ["manali"],
    recommendedWindow:
      typeof parsed.recommendedWindow === "string" && parsed.recommendedWindow.trim()
        ? parsed.recommendedWindow.trim()
        : undefined,
    weatherReasoning:
      typeof parsed.weatherReasoning === "string" && parsed.weatherReasoning.trim()
        ? parsed.weatherReasoning.trim()
        : undefined,
    contextMonth: inferMonthFromQuery(params.query) ?? params.selectedMonth,
    isTravelRelated: true,
    source: "liveGemini",
  };
  setCachedValue(chatResponseCache, chatCacheKey, liveChatResponse);
  return liveChatResponse;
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

  const itineraryCacheKey = buildItineraryCacheKey({
    destinationId: destination.id,
    month: params.month,
    daysCount: params.daysCount,
    budgetInr: params.budgetInr,
    travelStyle: params.travelStyle,
    useFahrenheit: params.useFahrenheit,
  });
  const cachedItinerary = getCachedValue(
    itineraryResponseCache,
    itineraryCacheKey
  );
  if (cachedItinerary) {
    return {
      ...cachedItinerary,
      id: `gen_${Date.now()}`,
    };
  }

  const score = scoreForMonth(destination, params.month);
  const temp = formatTemp(
    tempForMonth(destination, params.month),
    params.useFahrenheit
  );
  const systemInstruction =
    "You are SmartTrip India AI Itinerary Planner. Return JSON with keys: dateRangeLabel (string), note (string), days (array of {dayNumber, title, activity, isSunny}).";
  const prompt = `Create a ${params.daysCount}-day itinerary for ${destination.name}, ${destination.state} in ${params.month}. Travel style: ${params.travelStyle}. Budget: ₹${params.budgetInr}. Weather suitability: ${score}/100, avg temp ${temp}, rain risk ${destination.rainRisk}.`;

  const result = await callGeminiJson({ systemInstruction, prompt });
  if (!result.ok) {
    return buildFallbackItinerary({
      destination,
      month: params.month,
      daysCount: params.daysCount,
      budgetInr: params.budgetInr,
      travelStyle: params.travelStyle,
      diagnosticMessage: `${result.diagnostic}; using deterministic itinerary planner.`,
    });
  }
  const parsed = result.data;
  const rawDays = parsed.days;
  if (!Array.isArray(rawDays) || rawDays.length === 0) {
    console.error("[Gemini] Itinerary JSON missing days array", {
      model: result.model,
    });
    return buildFallbackItinerary({
      destination,
      month: params.month,
      daysCount: params.daysCount,
      budgetInr: params.budgetInr,
      travelStyle: params.travelStyle,
      diagnosticMessage: `Gemini response omitted itinerary days (${result.model}); using deterministic itinerary planner.`,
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
  const liveItineraryResponse: ItineraryResponsePayload = {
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
  setCachedValue(
    itineraryResponseCache,
    itineraryCacheKey,
    liveItineraryResponse
  );
  return liveItineraryResponse;
}
