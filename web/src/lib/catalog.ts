import rawDistrictScores from "@/data/india_district_scores.json";
import {
  ArtworkScene,
  CategoryFilter,
  Destination,
  MonthlyWeatherPoint,
  MonthCode,
  TravelAdvisory,
  TravelStyle,
} from "@/types/smarttrip";

export const MONTHS: MonthCode[] = [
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
];

export const FILTER_CATEGORIES: CategoryFilter[] = [
  "All",
  "Mountains",
  "Beaches",
  "Heritage",
  "Weekend",
  "Adventure",
  "Monsoon-Safe",
];

export const TRAVEL_STYLES: TravelStyle[] = [
  "Solo",
  "Couple",
  "Family",
  "Friends",
];

export const QUICK_PROMPTS: string[] = [
  "Best hill station in October under ₹15k",
  "5-day Rajasthan weather-safe plan",
  "Low-crowd beach trip in Feb",
  "Weekend monsoon-safe getaway",
];

function buildHistory(temps: number[], rain: number[]): MonthlyWeatherPoint[] {
  return MONTHS.map((month, i) => ({
    month,
    avgTempC: temps[i] ?? 22,
    rainfallMm: rain[i] ?? 20,
  }));
}

export const CORE_DESTINATIONS: Destination[] = [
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
    mapX: 0.37,
    mapY: 0.21,
    monthlyHistory: buildHistory(
      [10, 12, 16, 20, 24, 26, 24, 23, 22, 22, 16, 12],
      [45, 58, 70, 48, 42, 65, 195, 185, 95, 22, 18, 32]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 22, isSunny: true, condition: "Clear" },
      { dayLabel: "Tue", tempC: 21, isSunny: true, condition: "Sunny" },
      { dayLabel: "Wed", tempC: 20, isSunny: false, condition: "Breezy" },
      { dayLabel: "Thu", tempC: 22, isSunny: true, condition: "Clear" },
      { dayLabel: "Fri", tempC: 23, isSunny: true, condition: "Sunny" },
      { dayLabel: "Sat", tempC: 21, isSunny: false, condition: "Cloudy" },
      { dayLabel: "Sun", tempC: 22, isSunny: true, condition: "Clear" },
    ],
    breakdown: {
      weatherComfort: 95,
      crowdLevel: 84,
      eventActivity: 94,
      budgetFit: 92,
    },
    scene: "himalaya",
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
    mapX: 0.25,
    mapY: 0.45,
    monthlyHistory: buildHistory(
      [24, 27, 32, 37, 40, 37, 31, 29, 31, 32, 27, 25],
      [4, 3, 2, 4, 12, 78, 192, 168, 86, 14, 5, 2]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 27, isSunny: true, condition: "Clear" },
      { dayLabel: "Tue", tempC: 28, isSunny: true, condition: "Warm" },
      { dayLabel: "Wed", tempC: 27, isSunny: true, condition: "Clear" },
      { dayLabel: "Thu", tempC: 26, isSunny: true, condition: "Pleasant" },
      { dayLabel: "Fri", tempC: 27, isSunny: true, condition: "Clear" },
      { dayLabel: "Sat", tempC: 28, isSunny: false, condition: "Light haze" },
      { dayLabel: "Sun", tempC: 26, isSunny: true, condition: "Clear" },
    ],
    breakdown: {
      weatherComfort: 89,
      crowdLevel: 88,
      eventActivity: 90,
      budgetFit: 85,
    },
    scene: "lakePalace",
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
    mapX: 0.31,
    mapY: 0.65,
    monthlyHistory: buildHistory(
      [29, 30, 31, 33, 33, 30, 28, 28, 29, 31, 31, 29],
      [2, 1, 2, 15, 92, 620, 810, 520, 260, 115, 34, 8]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 29, isSunny: true, condition: "Sunny" },
      { dayLabel: "Tue", tempC: 30, isSunny: true, condition: "Breezy" },
      { dayLabel: "Wed", tempC: 29, isSunny: false, condition: "Humid" },
      { dayLabel: "Thu", tempC: 29, isSunny: true, condition: "Sunny" },
      { dayLabel: "Fri", tempC: 30, isSunny: true, condition: "Clear" },
      { dayLabel: "Sat", tempC: 28, isSunny: false, condition: "Clouds" },
      { dayLabel: "Sun", tempC: 29, isSunny: true, condition: "Sunny" },
    ],
    breakdown: {
      weatherComfort: 84,
      crowdLevel: 64,
      eventActivity: 92,
      budgetFit: 74,
    },
    scene: "beachPalms",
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
    mapX: 0.5,
    mapY: 0.81,
    monthlyHistory: buildHistory(
      [19, 21, 23, 24, 23, 20, 19, 19, 20, 20, 19, 19],
      [18, 22, 42, 95, 168, 410, 520, 340, 190, 210, 115, 38]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 20, isSunny: false, condition: "Misty" },
      { dayLabel: "Tue", tempC: 21, isSunny: true, condition: "Clear" },
      { dayLabel: "Wed", tempC: 20, isSunny: false, condition: "Shower" },
      { dayLabel: "Thu", tempC: 19, isSunny: false, condition: "Misty" },
      { dayLabel: "Fri", tempC: 21, isSunny: true, condition: "Sunny" },
      { dayLabel: "Sat", tempC: 22, isSunny: true, condition: "Clear" },
      { dayLabel: "Sun", tempC: 20, isSunny: true, condition: "Cool" },
    ],
    breakdown: {
      weatherComfort: 87,
      crowdLevel: 90,
      eventActivity: 80,
      budgetFit: 90,
    },
    scene: "teaHills",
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
    mapX: 0.36,
    mapY: 0.35,
    monthlyHistory: buildHistory(
      [22, 25, 31, 37, 41, 39, 34, 32, 33, 28, 26, 23],
      [7, 10, 6, 7, 18, 62, 185, 175, 72, 14, 4, 5]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 28, isSunny: true, condition: "Sunny" },
      { dayLabel: "Tue", tempC: 29, isSunny: true, condition: "Warm" },
      { dayLabel: "Wed", tempC: 28, isSunny: true, condition: "Clear" },
      { dayLabel: "Thu", tempC: 27, isSunny: true, condition: "Clear" },
      { dayLabel: "Fri", tempC: 28, isSunny: true, condition: "Sunny" },
      { dayLabel: "Sat", tempC: 29, isSunny: false, condition: "Breezy" },
      { dayLabel: "Sun", tempC: 27, isSunny: true, condition: "Clear" },
    ],
    breakdown: {
      weatherComfort: 83,
      crowdLevel: 79,
      eventActivity: 91,
      budgetFit: 86,
    },
    scene: "pinkFort",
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
    mapX: 0.44,
    mapY: 0.11,
    monthlyHistory: buildHistory(
      [-3, 1, 6, 12, 16, 20, 16, 21, 18, 12, 6, 0],
      [10, 8, 9, 7, 8, 6, 14, 15, 10, 6, 4, 8]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 16, isSunny: true, condition: "Crisp" },
      { dayLabel: "Tue", tempC: 17, isSunny: true, condition: "Sunny" },
      { dayLabel: "Wed", tempC: 15, isSunny: true, condition: "Breezy" },
      { dayLabel: "Thu", tempC: 16, isSunny: true, condition: "Clear" },
      { dayLabel: "Fri", tempC: 18, isSunny: true, condition: "Sunny" },
      { dayLabel: "Sat", tempC: 15, isSunny: false, condition: "Windy" },
      { dayLabel: "Sun", tempC: 16, isSunny: true, condition: "Crisp" },
    ],
    breakdown: {
      weatherComfort: 91,
      crowdLevel: 85,
      eventActivity: 92,
      budgetFit: 78,
    },
    scene: "ladakhPass",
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
    mapX: 0.52,
    mapY: 0.26,
    monthlyHistory: buildHistory(
      [18, 21, 24, 31, 35, 34, 31, 30, 29, 27, 23, 19],
      [32, 34, 24, 16, 28, 125, 420, 395, 160, 24, 8, 18]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 24, isSunny: true, condition: "Clear" },
      { dayLabel: "Tue", tempC: 25, isSunny: true, condition: "Sunny" },
      { dayLabel: "Wed", tempC: 24, isSunny: true, condition: "Clear" },
      { dayLabel: "Thu", tempC: 23, isSunny: false, condition: "Breezy" },
      { dayLabel: "Fri", tempC: 25, isSunny: true, condition: "Sunny" },
      { dayLabel: "Sat", tempC: 26, isSunny: true, condition: "Warm" },
      { dayLabel: "Sun", tempC: 24, isSunny: true, condition: "Clear" },
    ],
    breakdown: {
      weatherComfort: 89,
      crowdLevel: 82,
      eventActivity: 88,
      budgetFit: 94,
    },
    scene: "riverBridge",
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
    mapX: 0.39,
    mapY: 0.74,
    monthlyHistory: buildHistory(
      [22, 24, 26, 27, 26, 22, 21, 21, 22, 23, 23, 22],
      [8, 12, 24, 72, 145, 490, 740, 510, 210, 165, 58, 18]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 23, isSunny: true, condition: "Pleasant" },
      { dayLabel: "Tue", tempC: 23, isSunny: false, condition: "Mist" },
      { dayLabel: "Wed", tempC: 24, isSunny: true, condition: "Clear" },
      { dayLabel: "Thu", tempC: 22, isSunny: false, condition: "Clouds" },
      { dayLabel: "Fri", tempC: 23, isSunny: true, condition: "Sunny" },
      { dayLabel: "Sat", tempC: 24, isSunny: true, condition: "Clear" },
      { dayLabel: "Sun", tempC: 23, isSunny: true, condition: "Pleasant" },
    ],
    breakdown: {
      weatherComfort: 86,
      crowdLevel: 89,
      eventActivity: 79,
      budgetFit: 88,
    },
    scene: "coffeeMist",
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
    mapX: 0.73,
    mapY: 0.33,
    monthlyHistory: buildHistory(
      [10, 12, 16, 18, 20, 21, 21, 21, 20, 18, 15, 12],
      [20, 25, 48, 95, 185, 510, 720, 560, 380, 95, 18, 10]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 18, isSunny: true, condition: "Clear" },
      { dayLabel: "Tue", tempC: 19, isSunny: true, condition: "Crisp" },
      { dayLabel: "Wed", tempC: 17, isSunny: false, condition: "Foggy" },
      { dayLabel: "Thu", tempC: 18, isSunny: true, condition: "Clear" },
      { dayLabel: "Fri", tempC: 19, isSunny: true, condition: "Sunny" },
      { dayLabel: "Sat", tempC: 17, isSunny: false, condition: "Breezy" },
      { dayLabel: "Sun", tempC: 18, isSunny: true, condition: "Clear" },
    ],
    breakdown: {
      weatherComfort: 85,
      crowdLevel: 80,
      eventActivity: 84,
      budgetFit: 84,
    },
    scene: "toyTrainHills",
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
    mapX: 0.86,
    mapY: 0.82,
    monthlyHistory: buildHistory(
      [27, 28, 29, 31, 30, 29, 28, 28, 28, 29, 28, 27],
      [45, 25, 30, 68, 320, 460, 410, 405, 430, 295, 210, 110]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 28, isSunny: true, condition: "Clear" },
      { dayLabel: "Tue", tempC: 29, isSunny: true, condition: "Sunny" },
      { dayLabel: "Wed", tempC: 28, isSunny: true, condition: "Calm sea" },
      { dayLabel: "Thu", tempC: 28, isSunny: true, condition: "Clear" },
      { dayLabel: "Fri", tempC: 29, isSunny: false, condition: "Breezy" },
      { dayLabel: "Sat", tempC: 28, isSunny: true, condition: "Sunny" },
      { dayLabel: "Sun", tempC: 28, isSunny: true, condition: "Clear" },
    ],
    breakdown: {
      weatherComfort: 93,
      crowdLevel: 90,
      eventActivity: 86,
      budgetFit: 79,
    },
    scene: "islandLagoon",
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
    mapX: 0.37,
    mapY: 0.88,
    monthlyHistory: buildHistory(
      [29, 30, 31, 32, 31, 28, 27, 27, 28, 29, 29, 29],
      [24, 32, 58, 125, 290, 610, 540, 360, 250, 295, 175, 55]
    ),
    monthlyScores: {},
    monthlyLabels: {},
    forecast: [
      { dayLabel: "Today", tempC: 30, isSunny: false, condition: "Humid" },
      { dayLabel: "Tue", tempC: 30, isSunny: true, condition: "Sunny" },
      { dayLabel: "Wed", tempC: 29, isSunny: false, condition: "Shower" },
      { dayLabel: "Thu", tempC: 29, isSunny: false, condition: "Cloudy" },
      { dayLabel: "Fri", tempC: 30, isSunny: true, condition: "Clear" },
      { dayLabel: "Sat", tempC: 31, isSunny: true, condition: "Warm" },
      { dayLabel: "Sun", tempC: 29, isSunny: false, condition: "Breezy" },
    ],
    breakdown: {
      weatherComfort: 65,
      crowdLevel: 86,
      eventActivity: 72,
      budgetFit: 92,
    },
    scene: "backwaters",
  },
];

export const TRAVEL_ADVISORIES: TravelAdvisory[] = [
  {
    id: "adv1",
    category: "Weather alert",
    title: "Crisp evening chill in Himachal valleys",
    location: "Manali & Rohtang Corridor",
    summary:
      "Night temperatures dip to 6°C after sunset. Carry layered fleece for Solang Valley outings.",
    isWarning: true,
    isWeatherType: true,
  },
  {
    id: "adv2",
    category: "Road conditions",
    title: "NH-3 & Atal Tunnel flowing smoothly",
    location: "Himachal & Uttarakhand Routes",
    summary:
      "All major mountain highways report dry tarmac with morning traffic checks at Gulaba.",
    isWarning: false,
    isWeatherType: false,
  },
  {
    id: "adv3",
    category: "Festival crowds",
    title: "Higher footfall near Udaipur & Jaipur forts",
    location: "Rajasthan Heritage Circuit",
    summary:
      "Weekend cultural performances extend evening lighting around Lake Pichola and Hawa Mahal.",
    isWarning: true,
    isWeatherType: false,
  },
];

interface RawDistrictMonth {
  month: number;
  month_name: string;
  avg_temp_c: number;
  min_temp_c: number;
  max_temp_c: number;
  avg_rainfall_mm: number;
  rainy_days_ratio: number;
  avg_wind_kmh: number;
  temp_spread_c: number;
  suitability_score: number;
  label: string;
}

interface RawDistrictRecord {
  state: string;
  district: string;
  latitude: number;
  longitude: number;
  terrain_type: string;
  monthly_scores: RawDistrictMonth[];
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

function deriveDistrictRainRisk(
  monthly: RawDistrictMonth[],
  bestEntry: RawDistrictMonth
): "Low" | "Moderate" | "High" {
  const annual = monthly.reduce((acc, m) => acc + m.avg_rainfall_mm, 0);
  const maxMonth = monthly.reduce((acc, m) => Math.max(acc, m.avg_rainfall_mm), 0);
  if (annual >= 2400 || bestEntry.avg_rainfall_mm >= 140) {
    return "High";
  }
  if (maxMonth >= 300 || bestEntry.avg_rainfall_mm >= 55) {
    return "Moderate";
  }
  return "Low";
}

function terrainCategories(
  terrain: string
): Exclude<CategoryFilter, "All">[] {
  switch (terrain) {
    case "mountain":
      return ["Mountains", "Adventure"];
    case "coastal":
      return ["Beaches", "Weekend"];
    case "desert":
      return ["Heritage", "Monsoon-Safe"];
    case "plateau":
      return ["Weekend", "Heritage"];
    default:
      return ["Heritage", "Weekend"];
  }
}

function terrainScene(terrain: string): ArtworkScene {
  switch (terrain) {
    case "mountain":
      return "himalaya";
    case "coastal":
      return "beachPalms";
    case "desert":
      return "pinkFort";
    case "plateau":
      return "teaHills";
    default:
      return "riverBridge";
  }
}

function terrainTagline(terrain: string, state: string): string {
  switch (terrain) {
    case "mountain":
      return `Scenic hill district in ${state}`;
    case "coastal":
      return `Coastal breezes & shoreline in ${state}`;
    case "desert":
      return `Heritage desert sands in ${state}`;
    case "plateau":
      return `Elevated plateau trails in ${state}`;
    default:
      return `Cultural plains getaway in ${state}`;
  }
}

export const DISTRICT_DESTINATIONS: Destination[] = (
  rawDistrictScores as RawDistrictRecord[]
).map((record) => {
  const ordered = [...record.monthly_scores].sort((a, b) => a.month - b.month);
  const bestEntry = ordered.reduce(
    (best, cur) => (cur.suitability_score > best.suitability_score ? cur : best),
    ordered[0]
  );
  const districtSlug = slugify(`${record.state}-${record.district}`);
  const bestMonth = (bestEntry?.month_name || "Nov") as MonthCode;
  const peakScore = clamp(Math.round(bestEntry?.suitability_score ?? 75), 0, 100);
  const peakTemp = Math.round(bestEntry?.avg_temp_c ?? 22);
  const rainRisk = deriveDistrictRainRisk(ordered, bestEntry);
  const terrain = record.terrain_type || "plains";

  const monthlyScores: Partial<Record<MonthCode, number>> = {};
  const monthlyLabels: Partial<Record<MonthCode, string>> = {};
  const monthlyHistory: MonthlyWeatherPoint[] = ordered.map((m) => {
    const code = m.month_name as MonthCode;
    const score = clamp(Math.round(m.suitability_score), 0, 100);
    monthlyScores[code] = score;
    monthlyLabels[code] = m.label;
    return {
      month: code,
      avgTempC: Math.round(m.avg_temp_c),
      rainfallMm: Math.round(m.avg_rainfall_mm),
      suitabilityScore: score,
      label: m.label,
    };
  });

  const normX = clamp(((record.longitude - 68.0) / 29.5) * 0.74 + 0.14, 0.12, 0.88);
  const normY = clamp(((37.0 - record.latitude) / 29.5) * 0.8 + 0.08, 0.08, 0.9);

  return {
    id: `district_${districtSlug}`,
    name: record.district,
    state: record.state,
    tagline: terrainTagline(terrain, record.state),
    description: `5-year Open-Meteo climate profile for ${record.district}, ${record.state}. Peak travel comfort occurs in ${bestMonth} around ${peakTemp}°C.`,
    baseScore: peakScore,
    avgTempC: peakTemp,
    bestMonth,
    bestDatesWindow: `${bestMonth} 08 – ${bestMonth} 24`,
    categories: terrainCategories(terrain),
    rainRisk,
    crowdLevel: "Low",
    idealBudgetInr: 11500,
    topEvent: `${record.district} Local Fair`,
    festivals: [
      `${bestMonth} Peak Weather Window`,
      `${record.state} Regional Harvest Fair`,
    ],
    advisoryText:
      "Offbeat district profile powered by 5-year historical rainfall and temperature models.",
    latitude: record.latitude,
    longitude: record.longitude,
    mapX: normX,
    mapY: normY,
    monthlyHistory,
    monthlyScores,
    monthlyLabels,
    forecast: [
      {
        dayLabel: "Today",
        tempC: peakTemp,
        isSunny: rainRisk !== "High",
        condition: rainRisk === "High" ? "Humid" : "Clear",
      },
      { dayLabel: "Tue", tempC: peakTemp + 1, isSunny: true, condition: "Sunny" },
      { dayLabel: "Wed", tempC: peakTemp, isSunny: true, condition: "Clear" },
      { dayLabel: "Thu", tempC: peakTemp - 1, isSunny: true, condition: "Pleasant" },
      { dayLabel: "Fri", tempC: peakTemp + 1, isSunny: true, condition: "Clear" },
      { dayLabel: "Sat", tempC: peakTemp, isSunny: false, condition: "Breezy" },
      { dayLabel: "Sun", tempC: peakTemp, isSunny: true, condition: "Sunny" },
    ],
    breakdown: {
      weatherComfort: peakScore,
      crowdLevel: 88,
      eventActivity: 74,
      budgetFit: 86,
    },
    scene: terrainScene(terrain),
    isDistrict: true,
    terrainType: terrain,
  };
});

export const ALL_DESTINATIONS: Destination[] = [
  ...CORE_DESTINATIONS,
  ...DISTRICT_DESTINATIONS,
];

export function findDestinationById(
  id: string,
  catalog: Destination[] = ALL_DESTINATIONS
): Destination {
  const exact = catalog.find((d) => d.id === id);
  if (exact) {
    return exact;
  }
  return CORE_DESTINATIONS[0];
}

export function scoreForMonth(
  destination: Destination,
  month?: MonthCode | null
): number {
  if (!month) {
    return destination.baseScore;
  }
  const exact = destination.monthlyScores?.[month];
  if (typeof exact === "number") {
    return clamp(exact, 0, 100);
  }
  if (month === destination.bestMonth) {
    return clamp(destination.baseScore, 45, 98);
  }
  const monsoonMonths = new Set<MonthCode>(["Jun", "Jul", "Aug"]);
  const isMonsoonSafe = destination.categories.includes("Monsoon-Safe");
  const delta = monsoonMonths.has(month) && !isMonsoonSafe ? -10 : -4;
  return clamp(destination.baseScore + delta, 45, 98);
}

export function tempForMonth(
  destination: Destination,
  month?: MonthCode | null
): number {
  if (!month) {
    return destination.avgTempC;
  }
  const match = destination.monthlyHistory.find((p) => p.month === month);
  return match ? match.avgTempC : destination.avgTempC;
}

export function rainForMonth(
  destination: Destination,
  month?: MonthCode | null
): number {
  if (!month) {
    return 20;
  }
  const match = destination.monthlyHistory.find((p) => p.month === month);
  return match ? match.rainfallMm : 20;
}

export function weatherBucketForMonth(
  destination: Destination,
  month?: MonthCode | null
): "clear" | "rain" | "snow" | "fog" | "default" {
  if (!month) {
    return "default";
  }
  const temp = tempForMonth(destination, month);
  const rain = rainForMonth(destination, month);
  if (
    temp <= 5 ||
    (destination.categories.includes("Mountains") &&
      (month === "Dec" || month === "Jan" || month === "Feb") &&
      temp <= 14)
  ) {
    return "snow";
  }
  if (rain >= 140) {
    return "rain";
  }
  if (rain >= 60 && temp <= 21) {
    return "fog";
  }
  return "clear";
}

export function formatTemp(tempC: number, useFahrenheit: boolean): string {
  if (!useFahrenheit) {
    return `${tempC}°C`;
  }
  return `${Math.round((tempC * 9) / 5 + 32)}°F`;
}

export function formatShortTemp(tempC: number, useFahrenheit: boolean): string {
  if (!useFahrenheit) {
    return `${tempC}°`;
  }
  return `${Math.round((tempC * 9) / 5 + 32)}°`;
}

export function formatBudget(inr: number): string {
  const rounded = Math.round(inr);
  const str = String(rounded);
  if (str.length <= 3) {
    return `₹${str}`;
  }
  const lastThree = str.slice(-3);
  const rest = str.slice(0, -3);
  let formatted = "";
  for (let i = 0; i < rest.length; i += 1) {
    if (i > 0 && (rest.length - i) % 2 === 0) {
      formatted += ",";
    }
    formatted += rest[i];
  }
  return `₹${formatted},${lastThree}`;
}

export interface ScoreBadgeStyle {
  bg: string;
  text: string;
  ring: string;
  label: "Good" | "Moderate" | "Avoid";
}

export function getScoreStyle(score: number): ScoreBadgeStyle {
  if (score >= 80) {
    return {
      bg: "#DDF5EA",
      text: "#155B47",
      ring: "#10B981",
      label: "Good",
    };
  }
  if (score >= 72) {
    return {
      bg: "#FFF0D9",
      text: "#79460A",
      ring: "#F59E0B",
    label: "Moderate",
    };
  }
  return {
    bg: "#FDE6E5",
    text: "#922D2B",
    ring: "#EF4444",
    label: "Avoid",
  };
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
  for (const [token, month] of Object.entries(aliases)) {
    if (new RegExp(`\\b${token}\\b`).test(lower)) {
      return month;
    }
  }
  return null;
}
