export type MonthCode =
  | "Jan"
  | "Feb"
  | "Mar"
  | "Apr"
  | "May"
  | "Jun"
  | "Jul"
  | "Aug"
  | "Sep"
  | "Oct"
  | "Nov"
  | "Dec";

export type CategoryFilter =
  | "All"
  | "Mountains"
  | "Beaches"
  | "Heritage"
  | "Weekend"
  | "Adventure"
  | "Monsoon-Safe";

export type TravelStyle = "Solo" | "Couple" | "Family" | "Friends";

export type AiResponseSource = "liveGemini" | "fallback" | "demo";

export type ArtworkScene =
  | "himalaya"
  | "lakePalace"
  | "beachPalms"
  | "teaHills"
  | "pinkFort"
  | "ladakhPass"
  | "riverBridge"
  | "coffeeMist"
  | "toyTrainHills"
  | "islandLagoon"
  | "backwaters";

export interface MonthlyWeatherPoint {
  month: MonthCode;
  avgTempC: number;
  rainfallMm: number;
  suitabilityScore?: number;
  label?: string;
}

export interface ForecastDay {
  dayLabel: string;
  tempC: number;
  isSunny: boolean;
  condition: string;
}

export interface ScoreBreakdown {
  weatherComfort: number;
  crowdLevel: number;
  eventActivity: number;
  budgetFit: number;
}

export interface Destination {
  id: string;
  name: string;
  state: string;
  tagline: string;
  description: string;
  baseScore: number;
  avgTempC: number;
  bestMonth: MonthCode;
  bestDatesWindow: string;
  categories: Exclude<CategoryFilter, "All">[];
  rainRisk: "Low" | "Moderate" | "High";
  crowdLevel: "Low" | "Moderate" | "High";
  idealBudgetInr: number;
  topEvent: string;
  festivals: string[];
  advisoryText: string;
  latitude: number;
  longitude: number;
  mapX: number;
  mapY: number;
  monthlyHistory: MonthlyWeatherPoint[];
  monthlyScores: Partial<Record<MonthCode, number>>;
  monthlyLabels: Partial<Record<MonthCode, string>>;
  forecast: ForecastDay[];
  breakdown: ScoreBreakdown;
  scene: ArtworkScene;
  isDistrict?: boolean;
  terrainType?: string;
  imageUrl?: string;
  weatherImageUrls?: Record<string, string>;
}

export interface TravelAdvisory {
  id: string;
  category: string;
  title: string;
  location: string;
  summary: string;
  isWarning: boolean;
  isWeatherType: boolean;
}

export interface ItineraryDay {
  dayNumber: number;
  title: string;
  activity: string;
  isSunny: boolean;
}

export interface TripPlan {
  id: string;
  destinationId: string;
  destinationName: string;
  state: string;
  month: MonthCode;
  daysCount: number;
  budgetInr: number;
  travelStyle: TravelStyle;
  dateRangeLabel: string;
  note: string;
  days: ItineraryDay[];
  source: AiResponseSource;
  diagnosticMessage?: string;
}

export interface ChatMessage {
  id: string;
  isUser: boolean;
  text: string;
  timestampLabel: string;
  recommendedDestinationIds: string[];
  recommendedWindow?: string;
  weatherReasoning?: string;
  contextMonth?: MonthCode | null;
  source: AiResponseSource;
  diagnosticMessage?: string;
}

export interface UserPreferencesSnapshot {
  travelPreferences: Exclude<CategoryFilter, "All">[];
  useFahrenheit: boolean;
  weatherAlertsEnabled: boolean;
  advisoryNotificationsEnabled: boolean;
}

export interface AuthUserProfile {
  uid: string | null;
  name: string;
  email: string;
  isGuest: boolean;
}
