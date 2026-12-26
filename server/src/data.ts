import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const REPO_ROOT = path.resolve(__dirname, "..", "..");

export const MONTHS = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
] as const;

export type MonthCode = (typeof MONTHS)[number];

export interface MonthlyWeatherPoint {
  month: MonthCode;
  avgTempC: number;
  rainfallMm: number;
  suitabilityScore?: number;
  label?: string;
}

export interface DestinationRecord {
  id: string;
  name: string;
  state: string;
  tagline: string;
  description: string;
  baseScore: number;
  avgTempC: number;
  bestMonth: MonthCode;
  bestDatesWindow: string;
  categories: string[];
  rainRisk: "Low" | "Moderate" | "High";
  crowdLevel: "Low" | "Moderate" | "High";
  idealBudgetInr: number;
  topEvent: string;
  festivals: string[];
  advisoryText: string;
  latitude: number;
  longitude: number;
  monthlyHistory: MonthlyWeatherPoint[];
  monthlyScores: Partial<Record<MonthCode, number>>;
  monthlyLabels: Partial<Record<MonthCode, string>>;
  isDistrict?: boolean;
  terrainType?: string;
}

function buildHistory(temps: number[], rain: number[]): MonthlyWeatherPoint[] {
  return MONTHS.map((month, i) => ({
    month,
    avgTempC: temps[i] ?? 22,
    rainfallMm: rain[i] ?? 20,
  }));
}

export const CORE_DESTINATIONS: DestinationRecord[] = [
  {
    id: "manali",
    name: "Manali",
    state: "Himachal Pradesh",
    tagline: "Crisp mountain valleys & pine trails",
    description:
      "Post-monsoon skies clear out across Kullu Valley, giving crisp 22°C afternoons, apple orchards in harvest, and unobstructed Rohtang views.",
    baseScore: 92,
    avgTempC: 22,
    bestMonth: "Oct",
    bestDatesWindow: "Oct 10 – Oct 24",
    categories: ["Mountains", "Adventure"],
    rainRisk: "Low",
    crowdLevel: "Moderate",
    idealBudgetInr: 12500,
    topEvent: "Kullu Dussehra",
    festivals: [
      "Kullu Dussehra (Oct)",
      "Winter Carnival (Jan)",
      "Hadimba Devi Fair (May)",
    ],
    advisoryText:
      "Morning fog possible near Atal Tunnel approach before 8 AM.",
    latitude: 32.2432,
    longitude: 77.1892,
    monthlyHistory: buildHistory(
      [10, 12, 16, 20, 24, 26, 24, 23, 22, 22, 16, 12],
      [45, 58, 70, 48, 42, 65, 195, 185, 95, 22, 18, 32]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "udaipur",
    name: "Udaipur",
    state: "Rajasthan",
    tagline: "Lakeside palaces & golden evenings",
    description:
      "Lake Pichola brims at peak water level after the rains while daytime heat softens into comfortable heritage walks and rooftop sunset dining.",
    baseScore: 88,
    avgTempC: 27,
    bestMonth: "Nov",
    bestDatesWindow: "Nov 04 – Nov 22",
    categories: ["Heritage", "Weekend", "Monsoon-Safe"],
    rainRisk: "Low",
    crowdLevel: "Low",
    idealBudgetInr: 14500,
    topEvent: "Mewar Festival",
    festivals: [
      "Mewar Festival (Mar–Apr)",
      "Shilpgram Crafts Fair (Dec)",
      "Diwali Lake Lighting (Nov)",
    ],
    advisoryText:
      "Old City lanes restrict four-wheelers between 9 AM and 8 PM.",
    latitude: 24.5854,
    longitude: 73.7125,
    monthlyHistory: buildHistory(
      [24, 27, 32, 37, 40, 37, 31, 29, 31, 32, 27, 25],
      [4, 3, 2, 4, 12, 78, 192, 168, 86, 14, 5, 2]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "goa",
    name: "Goa",
    state: "Goa",
    tagline: "Sun-washed beaches & coastal shacks",
    description:
      "Calm Arabian Sea currents, reopened coastal shacks, and lively music nights make winter weekends vibrant across North and South Goa.",
    baseScore: 79,
    avgTempC: 29,
    bestMonth: "Dec",
    bestDatesWindow: "Dec 01 – Dec 19",
    categories: ["Beaches", "Weekend"],
    rainRisk: "Moderate",
    crowdLevel: "High",
    idealBudgetInr: 17500,
    topEvent: "Goa Carnival",
    festivals: [
      "Serendipity Arts Festival (Dec)",
      "Sunburn Week (Dec)",
      "Goa Carnival (Feb)",
    ],
    advisoryText:
      "Peak coastal hotel tariffs apply around Dec 20 – Jan 3; book transfers early.",
    latitude: 15.4909,
    longitude: 73.8278,
    monthlyHistory: buildHistory(
      [29, 30, 31, 33, 33, 30, 28, 28, 29, 31, 31, 29],
      [2, 1, 2, 15, 92, 620, 810, 520, 260, 115, 34, 8]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "munnar",
    name: "Munnar",
    state: "Kerala",
    tagline: "Misty tea ridges & cardamom hills",
    description:
      "Rolling emerald tea gardens wake up under gentle morning mist with cool 20°C breezes and cascading post-rain waterfalls.",
    baseScore: 86,
    avgTempC: 20,
    bestMonth: "Sep",
    bestDatesWindow: "Sep 14 – Oct 08",
    categories: ["Mountains", "Adventure"],
    rainRisk: "Moderate",
    crowdLevel: "Low",
    idealBudgetInr: 11000,
    topEvent: "Onam Celebrations",
    festivals: [
      "Onam Celebrations (Aug–Sep)",
      "Neelakurinji Bloom Trek",
      "Tea Harvest Showcase (Oct)",
    ],
    advisoryText:
      "Carry a light rain shell for afternoon mountain mist along Eravikulam ridge.",
    latitude: 10.0889,
    longitude: 77.0595,
    monthlyHistory: buildHistory(
      [19, 21, 23, 24, 23, 20, 19, 19, 20, 20, 19, 19],
      [18, 22, 42, 95, 168, 410, 520, 340, 190, 210, 115, 38]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "jaipur",
    name: "Jaipur",
    state: "Rajasthan",
    tagline: "Sandstone forts & royal bazaars",
    description:
      "Amber Fort ramparts glow under crisp autumn skies, while Johari Bazaar stays lively for festive shopping without summer glare.",
    baseScore: 84,
    avgTempC: 28,
    bestMonth: "Oct",
    bestDatesWindow: "Oct 15 – Nov 10",
    categories: ["Heritage", "Weekend", "Monsoon-Safe"],
    rainRisk: "Low",
    crowdLevel: "Moderate",
    idealBudgetInr: 13000,
    topEvent: "Diwali Markets",
    festivals: [
      "Diwali Markets & Lighting (Oct–Nov)",
      "Jaipur Literature Festival (Jan)",
      "Teej Procession (Aug)",
    ],
    advisoryText:
      "Visit Amber Fort before 9:30 AM to beat midday tour coach queues.",
    latitude: 26.9124,
    longitude: 75.7873,
    monthlyHistory: buildHistory(
      [22, 25, 31, 37, 41, 39, 34, 32, 33, 28, 26, 23],
      [7, 10, 6, 7, 18, 62, 185, 175, 72, 14, 4, 5]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "leh",
    name: "Leh",
    state: "Ladakh",
    tagline: "High-altitude passes & turquoise lakes",
    description:
      "Mountain highways are fully open under rain-shadow sunshine, bringing crystal-clear reflections at Pangong Tso and monastery festivals.",
    baseScore: 90,
    avgTempC: 16,
    bestMonth: "Jul",
    bestDatesWindow: "Jul 05 – Aug 20",
    categories: ["Mountains", "Adventure", "Monsoon-Safe"],
    rainRisk: "Low",
    crowdLevel: "Moderate",
    idealBudgetInr: 22000,
    topEvent: "Hemis Festival",
    festivals: [
      "Hemis Monastery Festival (Jun–Jul)",
      "Ladakh Marathon (Sep)",
      "Sindhu Darshan (Jun)",
    ],
    advisoryText:
      "Reserve 48 hours in Leh town for altitude acclimatization before crossing Khardung La.",
    latitude: 34.1526,
    longitude: 77.5771,
    monthlyHistory: buildHistory(
      [-3, 1, 6, 12, 16, 20, 16, 21, 18, 12, 6, 0],
      [10, 8, 9, 7, 8, 6, 14, 15, 10, 6, 4, 8]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "rishikesh",
    name: "Rishikesh",
    state: "Uttarakhand",
    tagline: "Emerald Ganga rapids & yoga retreats",
    description:
      "Spring brings mild 24°C riverbanks, ideal white-water rafting flow, and serene evening Ganga Aarti along Laxman Jhula.",
    baseScore: 87,
    avgTempC: 24,
    bestMonth: "Mar",
    bestDatesWindow: "Mar 04 – Mar 26",
    categories: ["Adventure", "Weekend"],
    rainRisk: "Low",
    crowdLevel: "Moderate",
    idealBudgetInr: 9500,
    topEvent: "Yoga Festival",
    festivals: [
      "International Yoga Festival (Mar)",
      "Ganga Dussehra (May)",
      "Maha Shivaratri Aarti (Feb–Mar)",
    ],
    advisoryText:
      "White-water rafting camps pause during peak monsoon months (Jul–Aug).",
    latitude: 30.0869,
    longitude: 78.2676,
    monthlyHistory: buildHistory(
      [18, 21, 24, 31, 35, 34, 31, 30, 29, 27, 23, 19],
      [32, 34, 24, 16, 28, 125, 420, 395, 160, 24, 8, 18]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "coorg",
    name: "Coorg",
    state: "Karnataka",
    tagline: "Coffee estates & misty Kodava trails",
    description:
      "Cool mornings over Arabica coffee plantations pair with clear viewpoints at Raja Seat and roaring Abbey Falls.",
    baseScore: 85,
    avgTempC: 23,
    bestMonth: "Nov",
    bestDatesWindow: "Nov 02 – Dec 12",
    categories: ["Mountains", "Weekend"],
    rainRisk: "Low",
    crowdLevel: "Low",
    idealBudgetInr: 12000,
    topEvent: "Kaveri Sankramana",
    festivals: [
      "Kaveri Sankramana (Oct)",
      "Puttari Harvest Festival (Nov)",
      "Coffee Blossom Season (Mar)",
    ],
    advisoryText:
      "Estate roads near Mandalpatti require high-clearance jeeps after showers.",
    latitude: 12.4244,
    longitude: 75.7382,
    monthlyHistory: buildHistory(
      [22, 24, 26, 27, 26, 22, 21, 21, 22, 23, 23, 22],
      [8, 12, 24, 72, 145, 490, 740, 510, 210, 165, 58, 18]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "darjeeling",
    name: "Darjeeling",
    state: "West Bengal",
    tagline: "Kanchenjunga sunrises & heritage toy train",
    description:
      "Spring first-flush tea leaves scent the hills while clear dawn skies reveal snow-draped Kanchenjunga from Tiger Hill.",
    baseScore: 83,
    avgTempC: 18,
    bestMonth: "Apr",
    bestDatesWindow: "Apr 02 – Apr 25",
    categories: ["Mountains", "Heritage"],
    rainRisk: "Moderate",
    crowdLevel: "Moderate",
    idealBudgetInr: 13500,
    topEvent: "Spring Tea Harvest",
    festivals: [
      "First Flush Tea Festival (Apr)",
      "Darjeeling Carnival (Nov)",
      "Losar Tibetan New Year (Feb)",
    ],
    advisoryText:
      "Book Himalayan Railway joyride seats 2 weeks ahead during spring weekends.",
    latitude: 27.041,
    longitude: 88.2663,
    monthlyHistory: buildHistory(
      [10, 12, 16, 18, 20, 21, 21, 21, 20, 18, 15, 12],
      [20, 25, 48, 95, 185, 510, 720, 560, 380, 95, 18, 10]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "andaman",
    name: "Andaman",
    state: "Andaman & Nicobar",
    tagline: "Coral lagoons & Havelock white sands",
    description:
      "Glassy visibility across Radhanagar and Elephant beaches makes February peak season for snorkeling, diving, and island ferries.",
    baseScore: 91,
    avgTempC: 28,
    bestMonth: "Feb",
    bestDatesWindow: "Feb 03 – Feb 24",
    categories: ["Beaches", "Adventure"],
    rainRisk: "Low",
    crowdLevel: "Low",
    idealBudgetInr: 26500,
    topEvent: "Island Festival",
    festivals: [
      "Island Tourism Festival (Jan)",
      "Subhash Mela (Jan)",
      "Coral Reef Dive Week (Feb)",
    ],
    advisoryText:
      "Inter-island catamarans require morning check-in 45 minutes prior to departure.",
    latitude: 11.6234,
    longitude: 92.7265,
    monthlyHistory: buildHistory(
      [27, 28, 29, 31, 30, 29, 28, 28, 28, 29, 28, 27],
      [45, 25, 30, 68, 320, 460, 410, 405, 430, 295, 210, 110]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
  {
    id: "alleppey",
    name: "Alleppey",
    state: "Kerala",
    tagline: "Palm-fringed canals & wooden houseboats",
    description:
      "Serene Vembanad canals wind past paddy fields and village temples; winter evenings cool down gently across the backwaters.",
    baseScore: 69,
    avgTempC: 30,
    bestMonth: "Jan",
    bestDatesWindow: "Jan 06 – Jan 28",
    categories: ["Beaches", "Weekend"],
    rainRisk: "High",
    crowdLevel: "Low",
    idealBudgetInr: 9500,
    topEvent: "Nehru Boat Race",
    festivals: [
      "Nehru Trophy Boat Race (Aug)",
      "Champakulam Moolam (Jun)",
      "Mullakkal Chirappu (Dec)",
    ],
    advisoryText:
      "High tropical humidity outside winter; choose AC houseboats for midday cruising.",
    latitude: 9.4981,
    longitude: 76.3388,
    monthlyHistory: buildHistory(
      [29, 30, 31, 32, 31, 28, 27, 27, 28, 29, 29, 29],
      [24, 32, 58, 125, 290, 610, 540, 360, 250, 295, 175, 55]
    ),
    monthlyScores: {},
    monthlyLabels: {},
  },
];

interface RawDistrictRecord {
  state: string;
  district: string;
  latitude: number;
  longitude: number;
  terrain_type: string;
  monthly_scores: Array<{
    month: number;
    month_name: string;
    avg_temp_c: number;
    avg_rainfall_mm: number;
    suitability_score: number;
    label: string;
  }>;
}

function slugify(value: string): string {
  return value
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

function clamp(n: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, n));
}

function loadDistrictRecords(): DestinationRecord[] {
  const scoresPath = path.join(
    REPO_ROOT,
    "ml_pipeline",
    "output",
    "india_district_scores.json"
  );
  if (!fs.existsSync(scoresPath)) {
    return [];
  }
  const raw = JSON.parse(
    fs.readFileSync(scoresPath, "utf-8")
  ) as RawDistrictRecord[];
  return raw.map((rec) => {
    const ordered = [...rec.monthly_scores].sort((a, b) => a.month - b.month);
    const best = ordered.reduce(
      (b, c) => (c.suitability_score > b.suitability_score ? c : b),
      ordered[0]
    );
    const monthlyScores: Partial<Record<MonthCode, number>> = {};
    const monthlyLabels: Partial<Record<MonthCode, string>> = {};
    const monthlyHistory: MonthlyWeatherPoint[] = ordered.map((m) => {
      const code = m.month_name as MonthCode;
      const sc = clamp(Math.round(m.suitability_score), 0, 100);
      monthlyScores[code] = sc;
      monthlyLabels[code] = m.label;
      return {
        month: code,
        avgTempC: Math.round(m.avg_temp_c),
        rainfallMm: Math.round(m.avg_rainfall_mm),
        suitabilityScore: sc,
        label: m.label,
      };
    });
    const terrain = rec.terrain_type || "plains";
    const categories =
      terrain === "mountain"
        ? ["Mountains", "Adventure"]
        : terrain === "coastal"
        ? ["Beaches", "Weekend"]
        : terrain === "desert"
        ? ["Heritage", "Monsoon-Safe"]
        : ["Heritage", "Weekend"];
    const bestMonth = (best?.month_name || "Nov") as MonthCode;
    return {
      id: `district_${slugify(`${rec.state}-${rec.district}`)}`,
      name: rec.district,
      state: rec.state,
      tagline: `Regional climate profile in ${rec.state}`,
      description: `5-year Open-Meteo climate profile for ${rec.district}, ${rec.state}. Peak travel comfort occurs in ${bestMonth}.`,
      baseScore: clamp(Math.round(best?.suitability_score ?? 75), 0, 100),
      avgTempC: Math.round(best?.avg_temp_c ?? 22),
      bestMonth,
      bestDatesWindow: `${bestMonth} 08 – ${bestMonth} 24`,
      categories,
      rainRisk: "Low",
      crowdLevel: "Low",
      idealBudgetInr: 11500,
      topEvent: `${rec.district} Local Fair`,
      festivals: [`${bestMonth} Peak Weather Window`],
      advisoryText:
        "Offbeat district profile powered by 5-year historical rainfall and temperature models.",
      latitude: rec.latitude,
      longitude: rec.longitude,
      monthlyHistory,
      monthlyScores,
      monthlyLabels,
      isDistrict: true,
      terrainType: terrain,
    };
  });
}

export const DISTRICT_DESTINATIONS = loadDistrictRecords();
export const ALL_DESTINATIONS = [...CORE_DESTINATIONS, ...DISTRICT_DESTINATIONS];

export function loadPhotoCache(): Record<
  string,
  { imageUrl?: string; source?: string }
> {
  const cachePath = path.join(REPO_ROOT, "image_api", "photo_cache.json");
  if (!fs.existsSync(cachePath)) {
    return {};
  }
  try {
    return JSON.parse(fs.readFileSync(cachePath, "utf-8"));
  } catch {
    return {};
  }
}

export function scoreForMonth(
  dest: DestinationRecord,
  month?: MonthCode | null
): number {
  if (!month) {
    return dest.baseScore;
  }
  const exact = dest.monthlyScores[month];
  if (typeof exact === "number") {
    return clamp(exact, 0, 100);
  }
  if (month === dest.bestMonth) {
    return clamp(dest.baseScore, 45, 98);
  }
  const monsoon = new Set<MonthCode>(["Jun", "Jul", "Aug"]);
  const safe = dest.categories.includes("Monsoon-Safe");
  const delta = monsoon.has(month) && !safe ? -10 : -4;
  return clamp(dest.baseScore + delta, 45, 98);
}

export function tempForMonth(
  dest: DestinationRecord,
  month?: MonthCode | null
): number {
  if (!month) {
    return dest.avgTempC;
  }
  const found = dest.monthlyHistory.find((p) => p.month === month);
  return found ? found.avgTempC : dest.avgTempC;
}

export function rainForMonth(
  dest: DestinationRecord,
  month?: MonthCode | null
): number {
  if (!month) {
    return 20;
  }
  const found = dest.monthlyHistory.find((p) => p.month === month);
  return found ? found.rainfallMm : 20;
}

export function inferMonthFromQuery(query: string): MonthCode | null {
  const lower = query.toLowerCase();
  const aliases: Record<string, MonthCode> = {
    january: "Jan",
    jan: "Jan",
    february: "Feb",
    feb: "Feb",
    march: "Mar",
    mar: "Mar",
    april: "Apr",
    apr: "Apr",
    may: "May",
    june: "Jun",
    jun: "Jun",
    july: "Jul",
    jul: "Jul",
    august: "Aug",
    aug: "Aug",
    september: "Sep",
    sep: "Sep",
    october: "Oct",
    oct: "Oct",
    november: "Nov",
    nov: "Nov",
    december: "Dec",
    dec: "Dec",
  };
  for (const [token, m] of Object.entries(aliases)) {
    if (new RegExp(`\\b${token}\\b`).test(lower)) {
      return m;
    }
  }
  return null;
}

export function formatTemp(tempC: number, useFahrenheit: boolean): string {
  if (!useFahrenheit) {
    return `${tempC}°C`;
  }
  return `${Math.round((tempC * 9) / 5 + 32)}°F`;
}

export function formatBudget(inr: number): string {
  const str = String(Math.round(inr));
  if (str.length <= 3) {
    return `₹${str}`;
  }
  const lastThree = str.slice(-3);
  const rest = str.slice(0, -3);
  let out = "";
  for (let i = 0; i < rest.length; i += 1) {
    if (i > 0 && (rest.length - i) % 2 === 0) {
      out += ",";
    }
    out += rest[i];
  }
  return `₹${out},${lastThree}`;
}

export { REPO_ROOT };
