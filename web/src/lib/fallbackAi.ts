import {
  CORE_DESTINATIONS,
  formatBudget,
  formatTemp,
  inferMonthFromQuery,
  rainForMonth,
  scoreForMonth,
  tempForMonth,
} from "@/lib/catalog";
import {
  ChatMessage,
  Destination,
  ItineraryDay,
  MonthCode,
  TravelStyle,
  TripPlan,
} from "@/types/smarttrip";

interface DaySeed {
  title: string;
  activity: string;
  isSunny: boolean;
}

const DESTINATION_DAY_SEEDS: Record<string, DaySeed[]> = {
  andaman: [
    {
      title: "Port Blair & Cellular Jail",
      activity:
        "Arrive in Port Blair, stroll along Corbyn's Cove palm shoreline, and attend the evening Cellular Jail light-and-sound show.",
      isSunny: true,
    },
    {
      title: "Havelock Ferry & Radhanagar",
      activity:
        "Board a morning catamaran to Swaraj Dweep (Havelock) and spend late afternoon at Radhanagar Beach watching turquoise waves.",
      isSunny: true,
    },
    {
      title: "Elephant Beach Coral Reefs",
      activity:
        "Take a boat ride to Elephant Beach for coral reef snorkeling and shallow-water kayaking, followed by beachfront seafood.",
      isSunny: true,
    },
    {
      title: "Neil Island & Natural Bridge",
      activity:
        "Hop over to Shaheed Dweep (Neil Island) to explore Howrah Natural Bridge, Bharatpur Beach lagoons, and relaxed island cycling.",
      isSunny: true,
    },
    {
      title: "Chidiya Tapu & Departure",
      activity:
        "Visit Ross Island ruins or Chidiya Tapu mangrove coves before heading to Veer Savarkar Airport for your flight home.",
      isSunny: true,
    },
  ],
  jaipur: [
    {
      title: "Hawa Mahal & Pink City Bazaars",
      activity:
        "Admire Hawa Mahal's sandstone latticework, walk through Johari and Bapu Bazaars, and dine overlooking the illuminated Pink City.",
      isSunny: true,
    },
    {
      title: "Amber Fort & Jal Mahal Morning",
      activity:
        "Climb Amber Fort and Maota Lake ramparts before tour crowds arrive, stop at Panna Meena Kund stepwell, and pause by Jal Mahal.",
      isSunny: true,
    },
    {
      title: "City Palace & Jantar Mantar",
      activity:
        "Tour the royal City Palace courtyards, astronomical instruments at Jantar Mantar, and evening cultural folk shows near Albert Hall.",
      isSunny: true,
    },
    {
      title: "Nahargarh Sunset & Patrika Gate",
      activity:
        "Browse Patrika Gate and Jawahar Circle gardens, then drive up to Nahargarh Fort ramparts for panoramic Aravalli sunset views.",
      isSunny: true,
    },
    {
      title: "Galtaji Temple & Departure",
      activity:
        "Morning visit to Galtaji's heritage water tanks and blue pottery workshops in Sanganer before your evening train or flight.",
      isSunny: true,
    },
  ],
  manali: [
    {
      title: "Old Manali & Hadimba Temple",
      activity:
        "Walk beneath cedar groves to Hadimba Devi Temple, cross the Manalsu footbridge into Old Manali, and browse Mall Road.",
      isSunny: true,
    },
    {
      title: "Solang Valley & Atal Tunnel",
      activity:
        "Drive up to Solang Valley for ropeway views and mountain trails, continuing through Atal Tunnel toward Sissu waterfall.",
      isSunny: true,
    },
    {
      title: "Naggar Castle & Jana Falls",
      activity:
        "Explore timber-and-stone Naggar Castle, Roerich Art Gallery, and pine trails leading to Jana Waterfall across Kullu Valley.",
      isSunny: true,
    },
    {
      title: "Vashisht Springs & Jogini Trail",
      activity:
        "Take an early hike past apple orchards to Jogini Falls and warm up at Vashisht's natural geothermal springs.",
      isSunny: true,
    },
    {
      title: "Van Vihar & Valley Departure",
      activity:
        "Relax under deodar trees at Van Vihar, pick up Kullu woollens, and catch your afternoon Volvo or Bhuntar transfer.",
      isSunny: true,
    },
  ],
  udaipur: [
    {
      title: "Lake Pichola & Ambrai Ghat",
      activity:
        "Stroll along Gangaur and Ambrai Ghats as Lake Palace lights reflect on Lake Pichola, followed by rooftop Rajasthani thali.",
      isSunny: true,
    },
    {
      title: "City Palace & Jagdish Temple",
      activity:
        "Explore Udaipur City Palace's Peacock Courtyard and crystal gallery, Jagdish Temple steps, and Bagore Ki Haveli folk dance.",
      isSunny: true,
    },
    {
      title: "Sajjangarh & Fateh Sagar Lake",
      activity:
        "Drive up to Sajjangarh Monsoon Palace overlooking the Aravalli hills, then take a breezy promenade walk along Fateh Sagar.",
      isSunny: true,
    },
    {
      title: "Shilpgram & Badi Lake Drive",
      activity:
        "Visit Shilpgram craft village, hike Bahubali Hill over Badi Lake, and browse miniature painting studios in the Old City.",
      isSunny: true,
    },
    {
      title: "Saheliyon-ki-Bari & Departure",
      activity:
        "Morning fountain walk through Saheliyon-ki-Bari gardens and Hathi Pol spice market before your afternoon departure.",
      isSunny: true,
    },
  ],
  goa: [
    {
      title: "Fontainhas Quarter & Miramar",
      activity:
        "Wander Panjim's pastel Portuguese lanes in Fontainhas, visit Our Lady of the Immaculate Conception, and catch sunset along Miramar.",
      isSunny: true,
    },
    {
      title: "Fort Aguada & North Beaches",
      activity:
        "Explore 17th-century Fort Aguada overlooking Sinquerim, then hop between Candolim, Vagator red cliffs, and Chapora.",
      isSunny: true,
    },
    {
      title: "Old Goa & Spice Plantation",
      activity:
        "Visit Basilica of Bom Jesus and Se Cathedral in Old Goa, followed by a shaded Ponda spice farm lunch and river ferry.",
      isSunny: true,
    },
    {
      title: "South Goa Lagoons & Palolem",
      activity:
        "Head south to quieter palm crescents at Cabo de Rama Fort, Cola Lagoon, and crescent-shaped Palolem Beach.",
      isSunny: true,
    },
    {
      title: "Divar Island & Departure",
      activity:
        "Take a quiet morning ferry to Divar Island for village views and bakery stops before heading to the airport or station.",
      isSunny: true,
    },
  ],
  munnar: [
    {
      title: "Tea Museum & Blossom Park",
      activity:
        "Tour Tata Tea Museum to see orthodox tea processing, then stroll through misty eucalyptus paths near Blossom Hydel Park.",
      isSunny: false,
    },
    {
      title: "Eravikulam & Anamudi Views",
      activity:
        "Early shuttle into Eravikulam National Park to spot Nilgiri Tahr along high shola grasslands below Anamudi peak.",
      isSunny: true,
    },
    {
      title: "Mattupetty Dam & Top Station",
      activity:
        "Follow the winding ridge past Mattupetty Reservoir, Echo Point, and Kundala Lake to panoramic Tamil Nadu valley views at Top Station.",
      isSunny: true,
    },
    {
      title: "Lockhart Gap & Cardamom Trails",
      activity:
        "Walk through fragrant cardamom and pepper estates near Lockhart Gap and stop by Attukad and Lakkam Waterfalls.",
      isSunny: false,
    },
    {
      title: "Kolukkumalai Dawn & Departure",
      activity:
        "Optional sunrise jeep ride to high-altitude tea ridges, fresh estate tea shopping, and downhill drive toward Kochi.",
      isSunny: true,
    },
  ],
  leh: [
    {
      title: "Leh Acclimatization & Shanti Stupa",
      activity:
        "Rest and hydrate at 3,500m, take a gentle evening walk through Leh Main Bazaar, and watch sunset from Shanti Stupa.",
      isSunny: true,
    },
    {
      title: "Sangam, Magnetic Hill & Monasteries",
      activity:
        "Visit Hall of Fame, watch the Indus-Zanskar confluence at Sangam, and explore cliffside Alchi or Spituk monasteries.",
      isSunny: true,
    },
    {
      title: "Khardung La to Nubra Valley",
      activity:
        "Cross Khardung La pass into Shyok and Nubra valleys, visiting Diskit Monastery and Bactrian camels on Hunder sand dunes.",
      isSunny: true,
    },
    {
      title: "Pangong Tso Turquoise Lake",
      activity:
        "Drive via Shyok Valley or Chang La to shimmering Pangong Tso, enjoying high-altitude lakeshore walks and crisp stargazing.",
      isSunny: true,
    },
    {
      title: "Thiksey Dawn & Departure",
      activity:
        "Catch morning prayers at Thiksey Monastery and visit Rancho's School in Shey before your morning flight out of Kushok Bakula.",
      isSunny: true,
    },
  ],
  rishikesh: [
    {
      title: "Triveni Ghat Aarti & Ram Jhula",
      activity:
        "Walk across Ram Jhula and Janaki Setu suspension bridges, browse riverbank bookshops, and witness evening Ganga Aarti at Triveni Ghat.",
      isSunny: true,
    },
    {
      title: "Shivpuri Rapids & Beach Camp",
      activity:
        "Morning white-water rafting run from Shivpuri down Grade II–III Ganga rapids, followed by riverside boulder relaxation.",
      isSunny: true,
    },
    {
      title: "Beatles Ashram & Neer Garh Falls",
      activity:
        "Explore Chaurasi Kutia (Beatles Ashram) murals inside Rajaji buffer forest and trek up to Neer Garh Waterfall pools.",
      isSunny: true,
    },
    {
      title: "Kunjapuri Sunrise & Yoga Session",
      activity:
        "Pre-dawn drive to Kunjapuri Devi Temple for Himalayan peak views, followed by a guided riverside breathwork and yoga class.",
      isSunny: true,
    },
    {
      title: "Parmarth Niketan & Departure",
      activity:
        "Slow riverside breakfast in Tapovan, temple bell walk around Parmarth Niketan, and transfer toward Haridwar or Dehradun.",
      isSunny: true,
    },
  ],
  coorg: [
    {
      title: "Madikeri Fort & Raja's Seat",
      activity:
        "Explore historic Madikeri Fort and Omkareshwara Temple before watching mist drift over Western Ghats valleys at Raja's Seat.",
      isSunny: true,
    },
    {
      title: "Abbey Falls & Coffee Estate Walk",
      activity:
        "Visit cascading Abbey Falls framed by spice vines, then take a guided Arabica coffee and pepper plantation tour.",
      isSunny: true,
    },
    {
      title: "Dubare & Golden Temple Bylakuppe",
      activity:
        "Cross the Kaveri river at Dubare Camp and marvel at Namdroling Monastery's golden statues in Bylakuppe.",
      isSunny: true,
    },
    {
      title: "Mandalpatti or Talacauvery",
      activity:
        "Take an early jeep ride up Mandalpatti grasslands or visit the sacred Kaveri origin shrine at Talacauvery and Bhagamandala.",
      isSunny: false,
    },
    {
      title: "Nisargadhama Bamboo & Departure",
      activity:
        "Stroll through Kaveri Nisargadhama bamboo groves, pick up Kodagu honey and dark roast beans, and depart.",
      isSunny: true,
    },
  ],
  darjeeling: [
    {
      title: "Chowrasta & Mall Road Stroll",
      activity:
        "Arrive in Darjeeling, walk Observatory Hill and Chowrasta Mall Road, and warm up with momos and first-flush tea.",
      isSunny: true,
    },
    {
      title: "Tiger Hill & Batasia Loop",
      activity:
        "Rise before dawn for golden Kanchenjunga light at Tiger Hill, stop at Ghoom Monastery, and loop past Batasia War Memorial.",
      isSunny: true,
    },
    {
      title: "Himalayan Toy Train & Zoo",
      activity:
        "Ride the UNESCO Darjeeling Himalayan Railway steam joyride, then visit Padmaja Naidu Himalayan Zoo and Mountaineering Institute.",
      isSunny: true,
    },
    {
      title: "Happy Valley Tea & Rock Garden",
      activity:
        "Walk terraced tea bushes at Happy Valley Tea Estate, visit Peace Pagoda, and descend to Barbotey Rock Garden.",
      isSunny: false,
    },
    {
      title: "Mirik Lake Drive & Departure",
      activity:
        "Scenic pine-forest drive past Simana viewpoint and Sumendu Lake in Mirik on your way down to Bagdogra or NJP.",
      isSunny: true,
    },
  ],
  alleppey: [
    {
      title: "Alappuzha Lighthouse & Canal Walk",
      activity:
        "Climb the historic red-and-white Alappuzha Lighthouse, watch Arabian Sea waves at the pier, and stroll shaded town canals.",
      isSunny: true,
    },
    {
      title: "Vembanad Houseboat Cruise",
      activity:
        "Board a traditional kettuvallam houseboat gliding through Vembanad Lake and palm-lined Punnamada channels with Kerala sadya.",
      isSunny: true,
    },
    {
      title: "Kuttanad Paddy Canoes",
      activity:
        "Take a quiet shikara or country canoe through narrow Kuttanad canals below sea-level rice paddies and coir-making villages.",
      isSunny: false,
    },
    {
      title: "Marari Beach & Krishnapuram",
      activity:
        "Spend the morning along peaceful Marari Beach sands and visit Krishnapuram Palace's mural gallery and Ambalapuzha Temple.",
      isSunny: true,
    },
    {
      title: "Coir Market & Departure",
      activity:
        "Browse local spice and coir craft shops near Mullakkal before catching your afternoon train or Kochi Airport transfer.",
      isSunny: true,
    },
  ],
};

function pickDestination(id: string, catalog: Destination[]): Destination {
  return (
    catalog.find((d) => d.id === id) ||
    CORE_DESTINATIONS.find((d) => d.id === id) ||
    CORE_DESTINATIONS[0]
  );
}

export function buildFallbackChatReply(
  query: string,
  catalog: Destination[],
  selectedMonth: MonthCode | null,
  useFahrenheit: boolean,
  diagnosticMessage = "Offline travel intelligence active (fallback mode)."
): ChatMessage {
  const lower = query.toLowerCase();
  const queryMonth = inferMonthFromQuery(query) ?? selectedMonth;
  const nowId = `bot_${Date.now()}`;

  if (
    lower.includes("rajasthan") ||
    lower.includes("jaipur") ||
    lower.includes("udaipur") ||
    lower.includes("heritage")
  ) {
    const udaipur = pickDestination("udaipur", catalog);
    const jaipur = pickDestination("jaipur", catalog);
    const month = queryMonth ?? udaipur.bestMonth;
    const uTemp = formatTemp(tempForMonth(udaipur, month), useFahrenheit);
    const jTemp = formatTemp(tempForMonth(jaipur, month), useFahrenheit);
    const uScore = scoreForMonth(udaipur, month);
    const jScore = scoreForMonth(jaipur, month);
    return {
      id: nowId,
      isUser: false,
      text: `For a weather-safe Rajasthan circuit in ${month}, pair Udaipur (${uTemp}, ${uScore}/100) and Jaipur (${jTemp}, ${jScore}/100).`,
      timestampLabel: "Just now",
      recommendedDestinationIds: ["udaipur", "jaipur"],
      recommendedWindow: `${month} heritage window`,
      weatherReasoning: `Historical ${month} data shows ${rainForMonth(udaipur, month)} mm rain in Udaipur and ${rainForMonth(jaipur, month)} mm in Jaipur with ${udaipur.rainRisk.toLowerCase()} rain risk.`,
      contextMonth: month,
      source: "fallback",
      diagnosticMessage,
    };
  }

  if (
    lower.includes("beach") ||
    lower.includes("goa") ||
    lower.includes("andaman") ||
    lower.includes("island") ||
    lower.includes("feb")
  ) {
    const andaman = pickDestination("andaman", catalog);
    const goa = pickDestination("goa", catalog);
    const month = queryMonth ?? andaman.bestMonth;
    const aTemp = formatTemp(tempForMonth(andaman, month), useFahrenheit);
    const gTemp = formatTemp(tempForMonth(goa, month), useFahrenheit);
    return {
      id: nowId,
      isUser: false,
      text: `Andaman scores ${scoreForMonth(andaman, month)}/100 in ${month} (${aTemp}) with calm turquoise lagoons, while Goa averages ${gTemp} (${scoreForMonth(goa, month)}/100).`,
      timestampLabel: "Just now",
      recommendedDestinationIds: ["andaman", "goa"],
      recommendedWindow: `${month} coastal window`,
      weatherReasoning: `Historical ${month} rainfall sits near ${rainForMonth(andaman, month)} mm in Andaman and ${rainForMonth(goa, month)} mm in Goa.`,
      contextMonth: month,
      source: "fallback",
      diagnosticMessage,
    };
  }

  if (
    lower.includes("monsoon") ||
    lower.includes("rain") ||
    lower.includes("leh") ||
    lower.includes("ladakh")
  ) {
    const leh = pickDestination("leh", catalog);
    const udaipur = pickDestination("udaipur", catalog);
    const month = queryMonth ?? leh.bestMonth;
    const lTemp = formatTemp(tempForMonth(leh, month), useFahrenheit);
    const uTemp = formatTemp(tempForMonth(udaipur, month), useFahrenheit);
    return {
      id: nowId,
      isUser: false,
      text: `Leh sits in the Himalayan rain shadow around ${lTemp} (${scoreForMonth(leh, month)}/100 in ${month}) with ${rainForMonth(leh, month)} mm historical rain. Udaipur averages ${uTemp} (${scoreForMonth(udaipur, month)}/100).`,
      timestampLabel: "Just now",
      recommendedDestinationIds: ["leh", "udaipur"],
      recommendedWindow: `${month} rain-safe window`,
      weatherReasoning: `High-altitude dry air keeps mountain passes clear around Leh (${leh.rainRisk.toLowerCase()} rain risk).`,
      contextMonth: month,
      source: "fallback",
      diagnosticMessage,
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
    const manali = pickDestination("manali", catalog);
    const munnar = pickDestination("munnar", catalog);
    const month = queryMonth ?? "Oct";
    const mTemp = formatTemp(tempForMonth(manali, month), useFahrenheit);
    const muTemp = formatTemp(tempForMonth(munnar, month), useFahrenheit);
    const mScore = scoreForMonth(manali, month);
    const muScore = scoreForMonth(munnar, month);
    return {
      id: nowId,
      isUser: false,
      text: `Manali (${formatBudget(manali.idealBudgetInr)}) and Munnar (${formatBudget(munnar.idealBudgetInr)}) both fit under ₹15k for ${month} (${mTemp}, ${mScore}/100 and ${muTemp}, ${muScore}/100).`,
      timestampLabel: "Just now",
      recommendedDestinationIds: ["manali", "munnar"],
      recommendedWindow: `${month} mountain window`,
      weatherReasoning: `In ${month}, Manali averages ${mTemp} (${rainForMonth(manali, month)} mm rain) during ${manali.topEvent}, while Munnar averages ${muTemp}.`,
      contextMonth: month,
      source: "fallback",
      diagnosticMessage,
    };
  }

  const manali = pickDestination("manali", catalog);
  const rishikesh = pickDestination("rishikesh", catalog);
  const coorg = pickDestination("coorg", catalog);
  const month = queryMonth ?? selectedMonth;
  const mTemp = formatTemp(tempForMonth(manali, month), useFahrenheit);
  const rTemp = formatTemp(tempForMonth(rishikesh, month), useFahrenheit);
  const cTemp = formatTemp(tempForMonth(coorg, month), useFahrenheit);
  const windowLabel = month ?? "the best seasonal";
  return {
    id: nowId,
    isUser: false,
    text: `For ${windowLabel} travel, Manali (${mTemp}, ${scoreForMonth(manali, month)}/100), Rishikesh (${rTemp}, ${scoreForMonth(rishikesh, month)}/100), and Coorg (${cTemp}, ${scoreForMonth(coorg, month)}/100) offer distinct climate and budget options.`,
    timestampLabel: "Just now",
    recommendedDestinationIds: ["manali", "rishikesh", "coorg"],
    recommendedWindow: month ? `${month} window` : "Best seasonal window",
    weatherReasoning: `Temperatures above reflect the active ${month ?? "peak"} monthly weather profile across each destination.`,
    contextMonth: month,
    source: "fallback",
    diagnosticMessage,
  };
}

export function buildFallbackItineraryDays(
  destination: Destination,
  daysCount: number,
  style: TravelStyle,
  month?: MonthCode,
  budgetInr?: number
): ItineraryDay[] {
  const activeMonth = month ?? destination.bestMonth;
  const budget = budgetInr ?? destination.idealBudgetInr;
  const budgetTier =
    budget <= 12000 ? "value" : budget <= 28000 ? "comfort" : "premium";
  const stayPhrase =
    budgetTier === "value"
      ? "budget homestay or guesthouse"
      : budgetTier === "premium"
      ? "boutique heritage or luxury resort"
      : "handpicked mid-range boutique stay";
  const diningPhrase =
    budgetTier === "value"
      ? "authentic local dhabas and street markets"
      : budgetTier === "premium"
      ? "curated chef-led regional dining"
      : "popular neighborhood kitchens";
  const styleAngle =
    style === "Solo"
      ? "flexible walking pace and photo stops"
      : style === "Couple"
      ? "unhurried sunset viewpoints and scenic dining"
      : style === "Family"
      ? "relaxed morning starts and easy transfers"
      : "energetic group trails and lively hangout spots";

  const monthRainMm = rainForMonth(destination, activeMonth);
  const isWetMonth = monthRainMm >= 160;
  const tempC = tempForMonth(destination, activeMonth);
  const weatherNote = isWetMonth
    ? `Carry light rain gear for ${activeMonth} showers (${monthRainMm}mm avg).`
    : tempC <= 10
    ? `Layer up for crisp ${activeMonth} air (~${tempC}°C).`
    : tempC >= 32
    ? `Start early to beat midday ${activeMonth} warmth (~${tempC}°C).`
    : `Ideal ${activeMonth} skies (~${tempC}°C).`;

  const seeds = DESTINATION_DAY_SEEDS[destination.id];
  if (seeds && seeds.length > 0) {
    return Array.from({ length: daysCount }, (_, index) => {
      if (index < seeds.length) {
        const seed = seeds[index];
        const isSunny = isWetMonth ? index === 0 : seed.isSunny;
        const suffix =
          index === 0
            ? ` Check into your ${stayPhrase} and unwind with ${diningPhrase}. ${weatherNote}`
            : index === 1
            ? ` Tailored for ${style} travelers (${styleAngle}).`
            : ` ${weatherNote}`;
        return {
          dayNumber: index + 1,
          title: seed.title,
          activity: `${seed.activity}${suffix}`,
          isSunny,
        };
      }
      return {
        dayNumber: index + 1,
        title: `${destination.name} Leisure & Local Markets`,
        activity: `Flexible Day ${index + 1} in ${destination.name} for ${style} exploration (${styleAngle}) with ${diningPhrase}. ${weatherNote}`,
        isSunny: !isWetMonth && index % 2 === 0,
      };
    });
  }

  const isCoastal = destination.categories.includes("Beaches");
  const isMountain = destination.categories.includes("Mountains");
  const terrainActivity = isCoastal
    ? "shoreline walks, lagoon viewpoints, and coastal seafood stops"
    : isMountain
    ? "pine-lined valley viewpoints and local hillside cafes"
    : "historic quarters, local stepwells or palaces, and bazaar walks";

  return Array.from({ length: daysCount }, (_, index) => {
    switch (index) {
      case 0:
        return {
          dayNumber: 1,
          title: `Arrival in ${destination.name}`,
          activity: `Settle into your ${stayPhrase} in ${destination.name} and enjoy an evening orientation around ${terrainActivity} with ${diningPhrase}. ${weatherNote}`,
          isSunny: !isWetMonth,
        };
      case 1:
        return {
          dayNumber: 2,
          title: `${destination.name} Heritage & Views`,
          activity: `Morning exploration of ${destination.name}, ${destination.state} highlights designed for ${style} travelers (${styleAngle}).`,
          isSunny: !isWetMonth,
        };
      case 2:
        return {
          dayNumber: 3,
          title: `${destination.topEvent} & Craft Trails`,
          activity: `Experience ${destination.topEvent} highlights, browse regional artisan stalls, and sample ${diningPhrase}.`,
          isSunny: !isWetMonth,
        };
      case 3:
        return {
          dayNumber: 4,
          title: "Day Excursion & Hidden Gems",
          activity: `Half-day excursion around ${destination.name} focusing on ${terrainActivity} tailored for a ${budgetTier} budget.`,
          isSunny: true,
        };
      default:
        return {
          dayNumber: index + 1,
          title: `${destination.name} Slow Departure`,
          activity: `Unhurried ${style} morning in ${destination.name}, souvenir pick-up, and afternoon return transfer. ${weatherNote}`,
          isSunny: !isWetMonth || index % 2 === 0,
        };
    }
  });
}

export function buildFallbackTripPlan(params: {
  destination: Destination;
  month: MonthCode;
  daysCount: number;
  budgetInr: number;
  travelStyle: TravelStyle;
  diagnosticMessage?: string;
}): TripPlan {
  const endDay = 11 + params.daysCount;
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
    days: buildFallbackItineraryDays(
      params.destination,
      params.daysCount,
      params.travelStyle,
      params.month,
      params.budgetInr
    ),
    source: "fallback",
    diagnosticMessage:
      params.diagnosticMessage ??
      "Offline itinerary intelligence active (fallback mode).",
  };
}

export const INITIAL_TRIPS: TripPlan[] = [
  {
    id: "trip_initial_1",
    destinationId: "manali",
    destinationName: "Manali",
    state: "Himachal Pradesh",
    month: "Oct",
    daysCount: 4,
    budgetInr: 12500,
    travelStyle: "Friends",
    dateRangeLabel: "Oct 12 – Oct 15",
    note: "Book Old Manali riverside cafe stay & Solang ropeway pass.",
    days: buildFallbackItineraryDays(
      CORE_DESTINATIONS[0],
      4,
      "Friends",
      "Oct",
      12500
    ),
    source: "demo",
  },
];

export const INITIAL_MESSAGES: ChatMessage[] = [
  {
    id: "msg_welcome",
    isUser: false,
    text: "Namaste! Ask me about any Indian destination, month, or budget. I analyze 8-year weather patterns, crowd curves, and local festivals.",
    timestampLabel: "Now",
    recommendedDestinationIds: ["manali", "udaipur"],
    recommendedWindow: "Oct – Nov window",
    weatherReasoning:
      "Post-monsoon skies across North & West India offer crisp visibility and low rainfall risk.",
    contextMonth: "Oct",
    source: "demo",
  },
];
