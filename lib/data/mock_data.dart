import '../models/chat_message.dart';
import '../models/destination.dart';
import '../models/trip_plan.dart';

class MockData {
  static const List<String> months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> filterCategories = [
    'All',
    'Mountains',
    'Beaches',
    'Heritage',
    'Weekend',
    'Adventure',
    'Monsoon-Safe',
  ];

  static const List<String> travelStyles = [
    'Solo',
    'Couple',
    'Family',
    'Friends',
  ];

  static const List<String> quickPrompts = [
    'Best hill station in October under ₹15k',
    '5-day Rajasthan weather-safe plan',
    'Low-crowd beach trip in Feb',
    'Weekend monsoon-safe getaway',
  ];

  static List<MonthlyWeatherPoint> _buildHistory(
    List<int> temps,
    List<int> rain,
  ) {
    return List.generate(
      12,
      (i) => MonthlyWeatherPoint(
        month: months[i],
        avgTempC: temps[i],
        rainfallMm: rain[i],
      ),
    );
  }

  static final List<Destination> destinations = [
    Destination(
      id: 'manali',
      name: 'Manali',
      state: 'Himachal Pradesh',
      tagline: 'Crisp mountain valleys & pine trails',
      description:
          'Post-monsoon skies clear out across Kullu Valley, giving crisp 22°C afternoons, apple orchards in harvest, and unobstructed Rohtang views.',
      baseScore: 92,
      avgTempC: 22,
      bestMonth: 'Oct',
      bestDatesWindow: 'Oct 10 – Oct 24',
      categories: ['Mountains', 'Adventure'],
      rainRisk: 'Low',
      crowdLevel: 'Moderate',
      idealBudgetInr: 12500,
      topEvent: 'Kullu Dussehra',
      festivals: [
        'Kullu Dussehra (Oct)',
        'Winter Carnival (Jan)',
        'Hadimba Devi Fair (May)',
      ],
      advisoryText:
          'Morning fog possible near Atal Tunnel approach before 8 AM.',
      mapX: 0.37,
      mapY: 0.21,
      monthlyHistory: _buildHistory(
        [10, 12, 16, 20, 24, 26, 24, 23, 22, 22, 16, 12],
        [45, 58, 70, 48, 42, 65, 195, 185, 95, 22, 18, 32],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 22, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Tue', tempC: 21, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Wed', tempC: 20, isSunny: false, condition: 'Breezy'),
        ForecastDay(dayLabel: 'Thu', tempC: 22, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Fri', tempC: 23, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Sat', tempC: 21, isSunny: false, condition: 'Cloudy'),
        ForecastDay(dayLabel: 'Sun', tempC: 22, isSunny: true, condition: 'Clear'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 95,
        crowdLevel: 84,
        eventActivity: 94,
        budgetFit: 92,
      ),
      scene: ArtworkScene.himalaya,
    ),
    Destination(
      id: 'udaipur',
      name: 'Udaipur',
      state: 'Rajasthan',
      tagline: 'Lakeside palaces & golden evenings',
      description:
          'Lake Pichola brims at peak water level after the rains while daytime heat softens into comfortable heritage walks and rooftop sunset dining.',
      baseScore: 88,
      avgTempC: 27,
      bestMonth: 'Nov',
      bestDatesWindow: 'Nov 04 – Nov 22',
      categories: ['Heritage', 'Weekend', 'Monsoon-Safe'],
      rainRisk: 'Low',
      crowdLevel: 'Low',
      idealBudgetInr: 14500,
      topEvent: 'Mewar Festival',
      festivals: [
        'Mewar Festival (Mar–Apr)',
        'Shilpgram Crafts Fair (Dec)',
        'Diwali Lake Lighting (Nov)',
      ],
      advisoryText:
          'Old City lanes restrict four-wheelers between 9 AM and 8 PM.',
      mapX: 0.25,
      mapY: 0.45,
      monthlyHistory: _buildHistory(
        [24, 27, 32, 37, 40, 37, 31, 29, 31, 32, 27, 25],
        [4, 3, 2, 4, 12, 78, 192, 168, 86, 14, 5, 2],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 27, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Tue', tempC: 28, isSunny: true, condition: 'Warm'),
        ForecastDay(dayLabel: 'Wed', tempC: 27, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Thu', tempC: 26, isSunny: true, condition: 'Pleasant'),
        ForecastDay(dayLabel: 'Fri', tempC: 27, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Sat', tempC: 28, isSunny: false, condition: 'Light haze'),
        ForecastDay(dayLabel: 'Sun', tempC: 26, isSunny: true, condition: 'Clear'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 89,
        crowdLevel: 88,
        eventActivity: 90,
        budgetFit: 85,
      ),
      scene: ArtworkScene.lakePalace,
    ),
    Destination(
      id: 'goa',
      name: 'Goa',
      state: 'Goa',
      tagline: 'Sun-washed beaches & coastal shacks',
      description:
          'Calm Arabian Sea currents, reopened coastal shacks, and lively music nights make winter weekends vibrant across North and South Goa.',
      baseScore: 79,
      avgTempC: 29,
      bestMonth: 'Dec',
      bestDatesWindow: 'Dec 01 – Dec 19',
      categories: ['Beaches', 'Weekend'],
      rainRisk: 'Moderate',
      crowdLevel: 'High',
      idealBudgetInr: 17500,
      topEvent: 'Goa Carnival',
      festivals: [
        'Serendipity Arts Festival (Dec)',
        'Sunburn Week (Dec)',
        'Goa Carnival (Feb)',
      ],
      advisoryText:
          'Peak coastal hotel tariffs apply around Dec 20 – Jan 3; book transfers early.',
      mapX: 0.31,
      mapY: 0.65,
      monthlyHistory: _buildHistory(
        [29, 30, 31, 33, 33, 30, 28, 28, 29, 31, 31, 29],
        [2, 1, 2, 15, 92, 620, 810, 520, 260, 115, 34, 8],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 29, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Tue', tempC: 30, isSunny: true, condition: 'Breezy'),
        ForecastDay(dayLabel: 'Wed', tempC: 29, isSunny: false, condition: 'Humid'),
        ForecastDay(dayLabel: 'Thu', tempC: 29, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Fri', tempC: 30, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Sat', tempC: 28, isSunny: false, condition: 'Clouds'),
        ForecastDay(dayLabel: 'Sun', tempC: 29, isSunny: true, condition: 'Sunny'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 84,
        crowdLevel: 64,
        eventActivity: 92,
        budgetFit: 74,
      ),
      scene: ArtworkScene.beachPalms,
    ),
    Destination(
      id: 'munnar',
      name: 'Munnar',
      state: 'Kerala',
      tagline: 'Misty tea ridges & cardamom hills',
      description:
          'Rolling emerald tea gardens wake up under gentle morning mist with cool 20°C breezes and cascading post-rain waterfalls.',
      baseScore: 86,
      avgTempC: 20,
      bestMonth: 'Sep',
      bestDatesWindow: 'Sep 14 – Oct 08',
      categories: ['Mountains', 'Adventure'],
      rainRisk: 'Moderate',
      crowdLevel: 'Low',
      idealBudgetInr: 11000,
      topEvent: 'Onam Celebrations',
      festivals: [
        'Onam Celebrations (Aug–Sep)',
        'Neelakurinji Bloom Trek',
        'Tea Harvest Showcase (Oct)',
      ],
      advisoryText:
          'Carry a light rain shell for afternoon mountain mist along Eravikulam ridge.',
      mapX: 0.50,
      mapY: 0.81,
      monthlyHistory: _buildHistory(
        [19, 21, 23, 24, 23, 20, 19, 19, 20, 20, 19, 19],
        [18, 22, 42, 95, 168, 410, 520, 340, 190, 210, 115, 38],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 20, isSunny: false, condition: 'Misty'),
        ForecastDay(dayLabel: 'Tue', tempC: 21, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Wed', tempC: 20, isSunny: false, condition: 'Shower'),
        ForecastDay(dayLabel: 'Thu', tempC: 19, isSunny: false, condition: 'Misty'),
        ForecastDay(dayLabel: 'Fri', tempC: 21, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Sat', tempC: 22, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Sun', tempC: 20, isSunny: true, condition: 'Cool'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 87,
        crowdLevel: 90,
        eventActivity: 80,
        budgetFit: 90,
      ),
      scene: ArtworkScene.teaHills,
    ),
    Destination(
      id: 'jaipur',
      name: 'Jaipur',
      state: 'Rajasthan',
      tagline: 'Sandstone forts & royal bazaars',
      description:
          'Amber Fort ramparts glow under crisp autumn skies, while Johari Bazaar stays lively for festive shopping without summer glare.',
      baseScore: 84,
      avgTempC: 28,
      bestMonth: 'Oct',
      bestDatesWindow: 'Oct 15 – Nov 10',
      categories: ['Heritage', 'Weekend', 'Monsoon-Safe'],
      rainRisk: 'Low',
      crowdLevel: 'Moderate',
      idealBudgetInr: 13000,
      topEvent: 'Diwali Markets',
      festivals: [
        'Diwali Markets & Lighting (Oct–Nov)',
        'Jaipur Literature Festival (Jan)',
        'Teej Procession (Aug)',
      ],
      advisoryText:
          'Visit Amber Fort before 9:30 AM to beat midday tour coach queues.',
      mapX: 0.36,
      mapY: 0.35,
      monthlyHistory: _buildHistory(
        [22, 25, 31, 37, 41, 39, 34, 32, 33, 28, 26, 23],
        [7, 10, 6, 7, 18, 62, 185, 175, 72, 14, 4, 5],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 28, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Tue', tempC: 29, isSunny: true, condition: 'Warm'),
        ForecastDay(dayLabel: 'Wed', tempC: 28, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Thu', tempC: 27, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Fri', tempC: 28, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Sat', tempC: 29, isSunny: false, condition: 'Breezy'),
        ForecastDay(dayLabel: 'Sun', tempC: 27, isSunny: true, condition: 'Clear'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 83,
        crowdLevel: 79,
        eventActivity: 91,
        budgetFit: 86,
      ),
      scene: ArtworkScene.pinkFort,
    ),
    Destination(
      id: 'leh',
      name: 'Leh',
      state: 'Ladakh',
      tagline: 'High-altitude passes & turquoise lakes',
      description:
          'Mountain highways are fully open under rain-shadow sunshine, bringing crystal-clear reflections at Pangong Tso and monastery festivals.',
      baseScore: 90,
      avgTempC: 16,
      bestMonth: 'Jul',
      bestDatesWindow: 'Jul 05 – Aug 20',
      categories: ['Mountains', 'Adventure', 'Monsoon-Safe'],
      rainRisk: 'Low',
      crowdLevel: 'Moderate',
      idealBudgetInr: 22000,
      topEvent: 'Hemis Festival',
      festivals: [
        'Hemis Monastery Festival (Jun–Jul)',
        'Ladakh Marathon (Sep)',
        'Sindhu Darshan (Jun)',
      ],
      advisoryText:
          'Reserve 48 hours in Leh town for altitude acclimatization before crossing Khardung La.',
      mapX: 0.44,
      mapY: 0.11,
      monthlyHistory: _buildHistory(
        [-3, 1, 6, 12, 16, 20, 16, 21, 18, 12, 6, 0],
        [10, 8, 9, 7, 8, 6, 14, 15, 10, 6, 4, 8],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 16, isSunny: true, condition: 'Crisp'),
        ForecastDay(dayLabel: 'Tue', tempC: 17, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Wed', tempC: 15, isSunny: true, condition: 'Breezy'),
        ForecastDay(dayLabel: 'Thu', tempC: 16, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Fri', tempC: 18, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Sat', tempC: 15, isSunny: false, condition: 'Windy'),
        ForecastDay(dayLabel: 'Sun', tempC: 16, isSunny: true, condition: 'Crisp'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 91,
        crowdLevel: 85,
        eventActivity: 92,
        budgetFit: 78,
      ),
      scene: ArtworkScene.ladakhPass,
    ),
    Destination(
      id: 'rishikesh',
      name: 'Rishikesh',
      state: 'Uttarakhand',
      tagline: 'Emerald Ganga rapids & yoga retreats',
      description:
          'Spring brings mild 24°C riverbanks, ideal white-water rafting flow, and serene evening Ganga Aarti along Laxman Jhula.',
      baseScore: 87,
      avgTempC: 24,
      bestMonth: 'Mar',
      bestDatesWindow: 'Mar 04 – Mar 26',
      categories: ['Adventure', 'Weekend'],
      rainRisk: 'Low',
      crowdLevel: 'Moderate',
      idealBudgetInr: 9500,
      topEvent: 'Yoga Festival',
      festivals: [
        'International Yoga Festival (Mar)',
        'Ganga Dussehra (May)',
        'Maha Shivaratri Aarti (Feb–Mar)',
      ],
      advisoryText:
          'White-water rafting camps pause during peak monsoon months (Jul–Aug).',
      mapX: 0.52,
      mapY: 0.26,
      monthlyHistory: _buildHistory(
        [18, 21, 24, 31, 35, 34, 31, 30, 29, 27, 23, 19],
        [32, 34, 24, 16, 28, 125, 420, 395, 160, 24, 8, 18],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 24, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Tue', tempC: 25, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Wed', tempC: 24, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Thu', tempC: 23, isSunny: false, condition: 'Breezy'),
        ForecastDay(dayLabel: 'Fri', tempC: 25, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Sat', tempC: 26, isSunny: true, condition: 'Warm'),
        ForecastDay(dayLabel: 'Sun', tempC: 24, isSunny: true, condition: 'Clear'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 89,
        crowdLevel: 82,
        eventActivity: 88,
        budgetFit: 94,
      ),
      scene: ArtworkScene.riverBridge,
    ),
    Destination(
      id: 'coorg',
      name: 'Coorg',
      state: 'Karnataka',
      tagline: 'Coffee estates & misty Kodava trails',
      description:
          'Cool mornings over Arabica coffee plantations pair with clear viewpoints at Raja Seat and roaring Abbey Falls.',
      baseScore: 85,
      avgTempC: 23,
      bestMonth: 'Nov',
      bestDatesWindow: 'Nov 02 – Dec 12',
      categories: ['Mountains', 'Weekend'],
      rainRisk: 'Low',
      crowdLevel: 'Low',
      idealBudgetInr: 12000,
      topEvent: 'Kaveri Sankramana',
      festivals: [
        'Kaveri Sankramana (Oct)',
        'Puttari Harvest Festival (Nov)',
        'Coffee Blossom Season (Mar)',
      ],
      advisoryText:
          'Estate roads near Mandalpatti require high-clearance jeeps after showers.',
      mapX: 0.39,
      mapY: 0.74,
      monthlyHistory: _buildHistory(
        [22, 24, 26, 27, 26, 22, 21, 21, 22, 23, 23, 22],
        [8, 12, 24, 72, 145, 490, 740, 510, 210, 165, 58, 18],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 23, isSunny: true, condition: 'Pleasant'),
        ForecastDay(dayLabel: 'Tue', tempC: 23, isSunny: false, condition: 'Mist'),
        ForecastDay(dayLabel: 'Wed', tempC: 24, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Thu', tempC: 22, isSunny: false, condition: 'Clouds'),
        ForecastDay(dayLabel: 'Fri', tempC: 23, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Sat', tempC: 24, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Sun', tempC: 23, isSunny: true, condition: 'Pleasant'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 86,
        crowdLevel: 89,
        eventActivity: 79,
        budgetFit: 88,
      ),
      scene: ArtworkScene.coffeeMist,
    ),
    Destination(
      id: 'darjeeling',
      name: 'Darjeeling',
      state: 'West Bengal',
      tagline: 'Kanchenjunga sunrises & heritage toy train',
      description:
          'Spring first-flush tea leaves scent the hills while clear dawn skies reveal snow-draped Kanchenjunga from Tiger Hill.',
      baseScore: 83,
      avgTempC: 18,
      bestMonth: 'Apr',
      bestDatesWindow: 'Apr 02 – Apr 25',
      categories: ['Mountains', 'Heritage'],
      rainRisk: 'Moderate',
      crowdLevel: 'Moderate',
      idealBudgetInr: 13500,
      topEvent: 'Spring Tea Harvest',
      festivals: [
        'First Flush Tea Festival (Apr)',
        'Darjeeling Carnival (Nov)',
        'Losar Tibetan New Year (Feb)',
      ],
      advisoryText:
          'Book Himalayan Railway joyride seats 2 weeks ahead during spring weekends.',
      mapX: 0.73,
      mapY: 0.33,
      monthlyHistory: _buildHistory(
        [10, 12, 16, 18, 20, 21, 21, 21, 20, 18, 15, 12],
        [20, 25, 48, 95, 185, 510, 720, 560, 380, 95, 18, 10],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 18, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Tue', tempC: 19, isSunny: true, condition: 'Crisp'),
        ForecastDay(dayLabel: 'Wed', tempC: 17, isSunny: false, condition: 'Foggy'),
        ForecastDay(dayLabel: 'Thu', tempC: 18, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Fri', tempC: 19, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Sat', tempC: 17, isSunny: false, condition: 'Breezy'),
        ForecastDay(dayLabel: 'Sun', tempC: 18, isSunny: true, condition: 'Clear'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 85,
        crowdLevel: 80,
        eventActivity: 84,
        budgetFit: 84,
      ),
      scene: ArtworkScene.toyTrainHills,
    ),
    Destination(
      id: 'andaman',
      name: 'Andaman',
      state: 'Andaman & Nicobar',
      tagline: 'Coral lagoons & Havelock white sands',
      description:
          'Glassy visibility across Radhanagar and Elephant beaches makes February peak season for snorkeling, diving, and island ferries.',
      baseScore: 91,
      avgTempC: 28,
      bestMonth: 'Feb',
      bestDatesWindow: 'Feb 03 – Feb 24',
      categories: ['Beaches', 'Adventure'],
      rainRisk: 'Low',
      crowdLevel: 'Low',
      idealBudgetInr: 26500,
      topEvent: 'Island Festival',
      festivals: [
        'Island Tourism Festival (Jan)',
        'Subhash Mela (Jan)',
        'Coral Reef Dive Week (Feb)',
      ],
      advisoryText:
          'Inter-island catamarans require morning check-in 45 minutes prior to departure.',
      mapX: 0.86,
      mapY: 0.82,
      monthlyHistory: _buildHistory(
        [27, 28, 29, 31, 30, 29, 28, 28, 28, 29, 28, 27],
        [45, 25, 30, 68, 320, 460, 410, 405, 430, 295, 210, 110],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 28, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Tue', tempC: 29, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Wed', tempC: 28, isSunny: true, condition: 'Calm sea'),
        ForecastDay(dayLabel: 'Thu', tempC: 28, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Fri', tempC: 29, isSunny: false, condition: 'Breezy'),
        ForecastDay(dayLabel: 'Sat', tempC: 28, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Sun', tempC: 28, isSunny: true, condition: 'Clear'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 93,
        crowdLevel: 90,
        eventActivity: 86,
        budgetFit: 79,
      ),
      scene: ArtworkScene.islandLagoon,
    ),
    Destination(
      id: 'alleppey',
      name: 'Alleppey',
      state: 'Kerala',
      tagline: 'Palm-fringed canals & wooden houseboats',
      description:
          'Serene Vembanad canals wind past paddy fields and village temples; winter evenings cool down gently across the backwaters.',
      baseScore: 69,
      avgTempC: 30,
      bestMonth: 'Jan',
      bestDatesWindow: 'Jan 06 – Jan 28',
      categories: ['Beaches', 'Weekend'],
      rainRisk: 'High',
      crowdLevel: 'Low',
      idealBudgetInr: 9500,
      topEvent: 'Nehru Boat Race',
      festivals: [
        'Nehru Trophy Boat Race (Aug)',
        'Champakulam Moolam (Jun)',
        'Mullakkal Chirappu (Dec)',
      ],
      advisoryText:
          'High tropical humidity outside winter; choose AC houseboats for midday cruising.',
      mapX: 0.37,
      mapY: 0.88,
      monthlyHistory: _buildHistory(
        [29, 30, 31, 32, 31, 28, 27, 27, 28, 29, 29, 29],
        [24, 32, 58, 125, 290, 610, 540, 360, 250, 295, 175, 55],
      ),
      forecast: const [
        ForecastDay(dayLabel: 'Today', tempC: 30, isSunny: false, condition: 'Humid'),
        ForecastDay(dayLabel: 'Tue', tempC: 30, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Wed', tempC: 29, isSunny: false, condition: 'Shower'),
        ForecastDay(dayLabel: 'Thu', tempC: 29, isSunny: false, condition: 'Cloudy'),
        ForecastDay(dayLabel: 'Fri', tempC: 30, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Sat', tempC: 31, isSunny: true, condition: 'Warm'),
        ForecastDay(dayLabel: 'Sun', tempC: 29, isSunny: false, condition: 'Breezy'),
      ],
      breakdown: const ScoreBreakdown(
        weatherComfort: 65,
        crowdLevel: 86,
        eventActivity: 72,
        budgetFit: 92,
      ),
      scene: ArtworkScene.backwaters,
    ),
  ];

  static const List<TravelAdvisory> advisories = [
    TravelAdvisory(
      id: 'adv1',
      category: 'Weather alert',
      title: 'Crisp evening chill in Himachal valleys',
      location: 'Manali & Rohtang Corridor',
      summary:
          'Night temperatures dip to 6°C after sunset. Carry layered fleece for Solang Valley outings.',
      isWarning: true,
      isWeatherType: true,
    ),
    TravelAdvisory(
      id: 'adv2',
      category: 'Road conditions',
      title: 'NH-3 & Atal Tunnel flowing smoothly',
      location: 'Himachal & Uttarakhand Routes',
      summary:
          'All major mountain highways report dry tarmac with morning traffic checks at Gulaba.',
      isWarning: false,
      isWeatherType: false,
    ),
    TravelAdvisory(
      id: 'adv3',
      category: 'Festival crowds',
      title: 'Higher footfall near Udaipur & Jaipur forts',
      location: 'Rajasthan Heritage Circuit',
      summary:
          'Weekend cultural performances extend evening lighting around Lake Pichola and Hawa Mahal.',
      isWarning: true,
      isWeatherType: false,
    ),
  ];

  static final List<TripPlan> initialTrips = [
    TripPlan(
      id: 'trip_initial_1',
      destinationId: 'manali',
      destinationName: 'Manali',
      state: 'Himachal Pradesh',
      month: 'Oct',
      daysCount: 4,
      budgetInr: 12500,
      travelStyle: 'Friends',
      dateRangeLabel: 'Oct 12 – Oct 15',
      note: 'Book Old Manali riverside cafe stay & Solang ropeway pass.',
      days: buildItineraryDays(destinations.first, 4, 'Friends'),
    ),
  ];

  static final List<ChatMessage> initialMessages = [
    const ChatMessage(
      id: 'msg_welcome',
      isUser: false,
      text:
          'Namaste! Ask me about any Indian destination, month, or budget. I analyze 8-year weather patterns, crowd curves, and local festivals.',
      timestampLabel: 'Now',
      recommendedDestinationIds: ['manali', 'udaipur'],
      recommendedWindow: 'Oct – Nov window',
      weatherReasoning:
          'Post-monsoon skies across North & West India offer crisp visibility and low rainfall risk.',
      source: AiResponseSource.demo,
    ),
  ];

  static String? inferMonthFromQuery(String query) {
    final lower = query.toLowerCase();
    const aliases = {
      'january': 'Jan',
      'jan': 'Jan',
      'february': 'Feb',
      'feb': 'Feb',
      'march': 'Mar',
      'mar': 'Mar',
      'april': 'Apr',
      'apr': 'Apr',
      'may': 'May',
      'june': 'Jun',
      'jun': 'Jun',
      'july': 'Jul',
      'jul': 'Jul',
      'august': 'Aug',
      'aug': 'Aug',
      'september': 'Sep',
      'sep': 'Sep',
      'october': 'Oct',
      'oct': 'Oct',
      'november': 'Nov',
      'nov': 'Nov',
      'december': 'Dec',
      'dec': 'Dec',
    };
    for (final entry in aliases.entries) {
      if (RegExp('\\b${entry.key}\\b').hasMatch(lower)) {
        return entry.value;
      }
    }
    return null;
  }

  static Destination _pickCatalogDestination(
    String id,
    List<Destination>? catalog,
  ) {
    if (catalog != null) {
      for (final d in catalog) {
        if (d.id == id) {
          return d;
        }
      }
    }
    for (final d in destinations) {
      if (d.id == id) {
        return d;
      }
    }
    return destinations.first;
  }

  static String _formatContextTemp(int tempC, bool useFahrenheit) {
    if (!useFahrenheit) {
      return '$tempC°C';
    }
    return '${(tempC * 9 / 5 + 32).round()}°F';
  }

  static String _formatInr(int inr) {
    final str = inr.toString();
    if (str.length <= 3) {
      return '₹$str';
    }
    final lastThree = str.substring(str.length - 3);
    final rest = str.substring(0, str.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) {
        buffer.write(',');
      }
      buffer.write(rest[i]);
    }
    return '₹${buffer.toString()},$lastThree';
  }

  static int _rainForMonth(Destination dest, String month) {
    for (final point in dest.monthlyHistory) {
      if (point.month == month) {
        return point.rainfallMm;
      }
    }
    return 20;
  }

  static ChatMessage buildAssistantReply(
    String query, {
    List<Destination>? catalog,
    String? selectedMonth,
    bool useFahrenheit = false,
  }) {
    final lower = query.toLowerCase();
    final queryMonth = inferMonthFromQuery(query) ?? selectedMonth;

    if (lower.contains('rajasthan') ||
        lower.contains('jaipur') ||
        lower.contains('udaipur') ||
        lower.contains('heritage')) {
      final udaipur = _pickCatalogDestination('udaipur', catalog);
      final jaipur = _pickCatalogDestination('jaipur', catalog);
      final month = queryMonth ?? udaipur.bestMonth;
      final uTemp = _formatContextTemp(udaipur.tempForMonth(month), useFahrenheit);
      final jTemp = _formatContextTemp(jaipur.tempForMonth(month), useFahrenheit);
      final uScore = udaipur.scoreForMonth(month);
      final jScore = jaipur.scoreForMonth(month);
      return ChatMessage(
        id: 'ai_rajasthan',
        isUser: false,
        text:
            'For a weather-safe Rajasthan circuit in $month, pair Udaipur ($uTemp, $uScore/100) and Jaipur ($jTemp, $jScore/100).',
        timestampLabel: 'Just now',
        recommendedDestinationIds: const ['udaipur', 'jaipur'],
        recommendedWindow: '$month heritage window',
        weatherReasoning:
            'Historical $month data shows ${_rainForMonth(udaipur, month)} mm rain in Udaipur and ${_rainForMonth(jaipur, month)} mm in Jaipur with ${udaipur.rainRisk.toLowerCase()} rain risk.',
        contextMonth: month,
        source: AiResponseSource.fallback,
      );
    }

    if (lower.contains('beach') ||
        lower.contains('goa') ||
        lower.contains('andaman') ||
        lower.contains('island') ||
        lower.contains('feb')) {
      final andaman = _pickCatalogDestination('andaman', catalog);
      final goa = _pickCatalogDestination('goa', catalog);
      final month = queryMonth ?? andaman.bestMonth;
      final aTemp = _formatContextTemp(andaman.tempForMonth(month), useFahrenheit);
      final gTemp = _formatContextTemp(goa.tempForMonth(month), useFahrenheit);
      return ChatMessage(
        id: 'ai_beach',
        isUser: false,
        text:
            'Andaman scores ${andaman.scoreForMonth(month)}/100 in $month ($aTemp) with calm turquoise lagoons, while Goa averages $gTemp (${goa.scoreForMonth(month)}/100).',
        timestampLabel: 'Just now',
        recommendedDestinationIds: const ['andaman', 'goa'],
        recommendedWindow: '$month coastal window',
        weatherReasoning:
            'Historical $month rainfall sits near ${_rainForMonth(andaman, month)} mm in Andaman and ${_rainForMonth(goa, month)} mm in Goa.',
        contextMonth: month,
        source: AiResponseSource.fallback,
      );
    }

    if (lower.contains('monsoon') ||
        lower.contains('rain') ||
        lower.contains('leh') ||
        lower.contains('ladakh')) {
      final leh = _pickCatalogDestination('leh', catalog);
      final udaipur = _pickCatalogDestination('udaipur', catalog);
      final month = queryMonth ?? leh.bestMonth;
      final lTemp = _formatContextTemp(leh.tempForMonth(month), useFahrenheit);
      final uTemp = _formatContextTemp(udaipur.tempForMonth(month), useFahrenheit);
      return ChatMessage(
        id: 'ai_monsoon',
        isUser: false,
        text:
            'Leh sits in the Himalayan rain shadow around $lTemp (${leh.scoreForMonth(month)}/100 in $month) with ${_rainForMonth(leh, month)} mm historical rain. Udaipur averages $uTemp (${udaipur.scoreForMonth(month)}/100).',
        timestampLabel: 'Just now',
        recommendedDestinationIds: const ['leh', 'udaipur'],
        recommendedWindow: '$month rain-safe window',
        weatherReasoning:
            'High-altitude dry air keeps mountain passes clear around Leh (${leh.rainRisk.toLowerCase()} rain risk).',
        contextMonth: month,
        source: AiResponseSource.fallback,
      );
    }

    if (lower.contains('hill') ||
        lower.contains('manali') ||
        lower.contains('munnar') ||
        lower.contains('oct') ||
        lower.contains('15k') ||
        lower.contains('budget')) {
      final manali = _pickCatalogDestination('manali', catalog);
      final munnar = _pickCatalogDestination('munnar', catalog);
      final month = queryMonth ?? 'Oct';
      final mTemp = _formatContextTemp(manali.tempForMonth(month), useFahrenheit);
      final muTemp = _formatContextTemp(munnar.tempForMonth(month), useFahrenheit);
      final mScore = manali.scoreForMonth(month);
      final muScore = munnar.scoreForMonth(month);
      return ChatMessage(
        id: 'ai_hills',
        isUser: false,
        text:
            'Manali (${_formatInr(manali.idealBudgetInr)}) and Munnar (${_formatInr(munnar.idealBudgetInr)}) both fit under ₹15k for $month ($mTemp, $mScore/100 and $muTemp, $muScore/100).',
        timestampLabel: 'Just now',
        recommendedDestinationIds: const ['manali', 'munnar'],
        recommendedWindow: '$month mountain window',
        weatherReasoning:
            'In $month, Manali averages $mTemp (${_rainForMonth(manali, month)} mm rain) during ${manali.topEvent}, while Munnar averages $muTemp.',
        contextMonth: month,
        source: AiResponseSource.fallback,
      );
    }

    final manali = _pickCatalogDestination('manali', catalog);
    final rishikesh = _pickCatalogDestination('rishikesh', catalog);
    final coorg = _pickCatalogDestination('coorg', catalog);
    final month = queryMonth ?? selectedMonth;
    final mTemp = _formatContextTemp(manali.tempForMonth(month), useFahrenheit);
    final rTemp = _formatContextTemp(rishikesh.tempForMonth(month), useFahrenheit);
    final cTemp = _formatContextTemp(coorg.tempForMonth(month), useFahrenheit);
    final windowLabel = month ?? 'Best seasonal';
    return ChatMessage(
      id: 'ai_general',
      isUser: false,
      text:
          'For $windowLabel travel, Manali ($mTemp, ${manali.scoreForMonth(month)}/100), Rishikesh ($rTemp, ${rishikesh.scoreForMonth(month)}/100), and Coorg ($cTemp, ${coorg.scoreForMonth(month)}/100) offer distinct climate and budget options.',
      timestampLabel: 'Just now',
      recommendedDestinationIds: const ['manali', 'rishikesh', 'coorg'],
      recommendedWindow: month == null ? 'Best seasonal window' : '$month window',
      weatherReasoning:
          'Temperatures above reflect the active ${month ?? 'peak'} monthly weather profile across each destination.',
      contextMonth: month,
      source: AiResponseSource.fallback,
    );
  }

  static List<ItineraryDay> buildItineraryDays(
    Destination destination,
    int daysCount,
    String style, {
    String? month,
    int? budgetInr,
  }) {
    final activeMonth = month ?? destination.bestMonth;
    final budget = budgetInr ?? destination.idealBudgetInr;
    final budgetTier = budget <= 12000
        ? 'value'
        : budget <= 28000
            ? 'comfort'
            : 'premium';
    final stayPhrase = switch (budgetTier) {
      'value' => 'budget homestay or guesthouse',
      'premium' => 'boutique heritage or luxury resort',
      _ => 'handpicked mid-range boutique stay',
    };
    final diningPhrase = switch (budgetTier) {
      'value' => 'authentic local dhabas and street markets',
      'premium' => 'curated chef-led regional dining',
      _ => 'popular neighborhood kitchens',
    };
    final styleAngle = switch (style) {
      'Solo' => 'flexible walking pace and photo stops',
      'Couple' => 'unhurried sunset viewpoints and scenic dining',
      'Family' => 'relaxed morning starts and easy transfers',
      _ => 'energetic group trails and lively hangout spots',
    };

    var monthRainMm = 20;
    for (final point in destination.monthlyHistory) {
      if (point.month == activeMonth) {
        monthRainMm = point.rainfallMm;
        break;
      }
    }
    final isWetMonth = monthRainMm >= 160;
    final tempC = destination.tempForMonth(activeMonth);
    final weatherNote = isWetMonth
        ? 'Carry light rain gear for $activeMonth showers (${monthRainMm}mm avg).'
        : tempC <= 10
            ? 'Layer up for crisp $activeMonth air (~$tempC°C).'
            : tempC >= 32
                ? 'Start early to beat midday $activeMonth warmth (~$tempC°C).'
                : 'Ideal $activeMonth skies (~$tempC°C).';

    final destinationSeeds = _destinationDaySeeds[destination.id];
    if (destinationSeeds != null && destinationSeeds.isNotEmpty) {
      return List.generate(daysCount, (index) {
        if (index < destinationSeeds.length) {
          final seed = destinationSeeds[index];
          final isSunny = isWetMonth ? index == 0 : seed.isSunny;
          final suffix = index == 0
              ? ' Check into your $stayPhrase and unwind with $diningPhrase. $weatherNote'
              : index == 1
                  ? ' Tailored for $style travelers ($styleAngle).'
                  : ' $weatherNote';
          return ItineraryDay(
            dayNumber: index + 1,
            title: seed.title,
            activity: '${seed.activity}$suffix',
            isSunny: isSunny,
          );
        }
        return ItineraryDay(
          dayNumber: index + 1,
          title: '${destination.name} Leisure & Local Markets',
          activity:
              'Flexible Day ${index + 1} in ${destination.name} for $style exploration ($styleAngle) with $diningPhrase. $weatherNote',
          isSunny: !isWetMonth && index.isEven,
        );
      });
    }

    final isCoastal = destination.categories.contains('Beaches');
    final isMountain = destination.categories.contains('Mountains');
    final terrainActivity = isCoastal
        ? 'shoreline walks, lagoon viewpoints, and coastal seafood stops'
        : isMountain
            ? 'pine-lined valley viewpoints and local hillside cafes'
            : 'historic quarters, local stepwells or palaces, and bazaar walks';

    return List.generate(daysCount, (index) {
      return switch (index) {
        0 => ItineraryDay(
            dayNumber: 1,
            title: 'Arrival in ${destination.name}',
            activity:
                'Settle into your $stayPhrase in ${destination.name} and enjoy an evening orientation around $terrainActivity with $diningPhrase. $weatherNote',
            isSunny: !isWetMonth,
          ),
        1 => ItineraryDay(
            dayNumber: 2,
            title: '${destination.name} Heritage & Views',
            activity:
                'Morning exploration of ${destination.name}, ${destination.state} highlights designed for $style travelers ($styleAngle).',
            isSunny: !isWetMonth,
          ),
        2 => ItineraryDay(
            dayNumber: 3,
            title: '${destination.topEvent} & Craft Trails',
            activity:
                'Experience ${destination.topEvent} highlights, browse regional artisan stalls, and sample $diningPhrase.',
            isSunny: !isWetMonth,
          ),
        3 => ItineraryDay(
            dayNumber: 4,
            title: 'Day Excursion & Hidden Gems',
            activity:
                'Half-day excursion around ${destination.name} focusing on $terrainActivity tailored for a $budgetTier budget.',
            isSunny: true,
          ),
        _ => ItineraryDay(
            dayNumber: index + 1,
            title: '${destination.name} Slow Departure',
            activity:
                'Unhurried $style morning in ${destination.name}, souvenir pick-up, and afternoon return transfer. $weatherNote',
            isSunny: !isWetMonth || index.isEven,
          ),
      };
    });
  }

  static const Map<String, List<_DaySeed>> _destinationDaySeeds = {
    'andaman': [
      _DaySeed(
        title: 'Port Blair & Cellular Jail',
        activity:
            'Arrive in Port Blair, stroll along Corbyn\'s Cove palm shoreline, and attend the evening Cellular Jail light-and-sound show.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Havelock Ferry & Radhanagar',
        activity:
            'Board a morning catamaran to Swaraj Dweep (Havelock) and spend late afternoon at Radhanagar Beach watching turquoise waves.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Elephant Beach Coral Reefs',
        activity:
            'Take a boat ride to Elephant Beach for coral reef snorkeling and shallow-water kayaking, followed by beachfront seafood.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Neil Island & Natural Bridge',
        activity:
            'Hop over to Shaheed Dweep (Neil Island) to explore Howrah Natural Bridge, Bharatpur Beach lagoons, and relaxed island cycling.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Chidiya Tapu & Departure',
        activity:
            'Visit Ross Island ruins or Chidiya Tapu mangrove coves before heading to Veer Savarkar Airport for your flight home.',
        isSunny: true,
      ),
    ],
    'jaipur': [
      _DaySeed(
        title: 'Hawa Mahal & Pink City Bazaars',
        activity:
            'Admire Hawa Mahal\'s sandstone latticework, walk through Johari and Bapu Bazaars, and dine overlooking the illuminated Pink City.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Amber Fort & Jal Mahal Morning',
        activity:
            'Climb Amber Fort and Maota Lake ramparts before tour crowds arrive, stop at Panna Meena Kund stepwell, and pause by Jal Mahal.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'City Palace & Jantar Mantar',
        activity:
            'Tour the royal City Palace courtyards, astronomical instruments at Jantar Mantar, and evening cultural folk shows near Albert Hall.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Nahargarh Sunset & Patrika Gate',
        activity:
            'Browse Patrika Gate and Jawahar Circle gardens, then drive up to Nahargarh Fort ramparts for panoramic Aravalli sunset views.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Galtaji Temple & Departure',
        activity:
            'Morning visit to Galtaji\'s heritage water tanks and blue pottery workshops in Sanganer before your evening train or flight.',
        isSunny: true,
      ),
    ],
    'manali': [
      _DaySeed(
        title: 'Old Manali & Hadimba Temple',
        activity:
            'Walk beneath cedar groves to Hadimba Devi Temple, cross the Manalsu footbridge into Old Manali, and browse Mall Road.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Solang Valley & Atal Tunnel',
        activity:
            'Drive up to Solang Valley for ropeway views and mountain trails, continuing through Atal Tunnel toward Sissu waterfall.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Naggar Castle & Jana Falls',
        activity:
            'Explore timber-and-stone Naggar Castle, Roerich Art Gallery, and pine trails leading to Jana Waterfall across Kullu Valley.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Vashisht Springs & Jogini Trail',
        activity:
            'Take an early hike past apple orchards to Jogini Falls and warm up at Vashisht\'s natural geothermal springs.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Van Vihar & Valley Departure',
        activity:
            'Relax under deodar trees at Van Vihar, pick up Kullu woollens, and catch your afternoon Volvo or Bhuntar transfer.',
        isSunny: true,
      ),
    ],
    'udaipur': [
      _DaySeed(
        title: 'Lake Pichola & Ambrai Ghat',
        activity:
            'Stroll along Gangaur and Ambrai Ghats as Lake Palace lights reflect on Lake Pichola, followed by rooftop Rajasthani thali.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'City Palace & Jagdish Temple',
        activity:
            'Explore Udaipur City Palace\'s Peacock Courtyard and crystal gallery, Jagdish Temple steps, and Bagore Ki Haveli folk dance.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Sajjangarh & Fateh Sagar Lake',
        activity:
            'Drive up to Sajjangarh Monsoon Palace overlooking the Aravalli hills, then take a breezy promenade walk along Fateh Sagar.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Shilpgram & Badi Lake Drive',
        activity:
            'Visit Shilpgram craft village, hike Bahubali Hill over Badi Lake, and browse miniature painting studios in the Old City.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Saheliyon-ki-Bari & Departure',
        activity:
            'Morning fountain walk through Saheliyon-ki-Bari gardens and Hathi Pol spice market before your afternoon departure.',
        isSunny: true,
      ),
    ],
    'goa': [
      _DaySeed(
        title: 'Fontainhas Quarter & Miramar',
        activity:
            'Wander Panjim\'s pastel Portuguese lanes in Fontainhas, visit Our Lady of the Immaculate Conception, and catch sunset along Miramar.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Fort Aguada & North Beaches',
        activity:
            'Explore 17th-century Fort Aguada overlooking Sinquerim, then hop between Candolim, Vagator red cliffs, and Chapora.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Old Goa & Spice Plantation',
        activity:
            'Visit Basilica of Bom Jesus and Se Cathedral in Old Goa, followed by a shaded Ponda spice farm lunch and river ferry.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'South Goa Lagoons & Palolem',
        activity:
            'Head south to quieter palm crescents at Cabo de Rama Fort, Cola Lagoon, and crescent-shaped Palolem Beach.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Divar Island & Departure',
        activity:
            'Take a quiet morning ferry to Divar Island for village views and bakery stops before heading to the airport or station.',
        isSunny: true,
      ),
    ],
    'munnar': [
      _DaySeed(
        title: 'Tea Museum & Blossom Park',
        activity:
            'Tour Tata Tea Museum to see orthodox tea processing, then stroll through misty eucalyptus paths near Blossom Hydel Park.',
        isSunny: false,
      ),
      _DaySeed(
        title: 'Eravikulam & Anamudi Views',
        activity:
            'Early shuttle into Eravikulam National Park to spot Nilgiri Tahr along high shola grasslands below Anamudi peak.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Mattupetty Dam & Top Station',
        activity:
            'Follow the winding ridge past Mattupetty Reservoir, Echo Point, and Kundala Lake to panoramic Tamil Nadu valley views at Top Station.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Lockhart Gap & Cardamom Trails',
        activity:
            'Walk through fragrant cardamom and pepper estates near Lockhart Gap and stop by Attukad and Lakkam Waterfalls.',
        isSunny: false,
      ),
      _DaySeed(
        title: 'Kolukkumalai Dawn & Departure',
        activity:
            'Optional sunrise jeep ride to high-altitude tea ridges, fresh estate tea shopping, and downhill drive toward Kochi.',
        isSunny: true,
      ),
    ],
    'leh': [
      _DaySeed(
        title: 'Leh Acclimatization & Shanti Stupa',
        activity:
            'Rest and hydrate at 3,500m, take a gentle evening walk through Leh Main Bazaar, and watch sunset from Shanti Stupa.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Sangam, Magnetic Hill & Monasteries',
        activity:
            'Visit Hall of Fame, watch the Indus-Zanskar confluence at Sangam, and explore cliffside Alchi or Spituk monasteries.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Khardung La to Nubra Valley',
        activity:
            'Cross Khardung La pass into Shyok and Nubra valleys, visiting Diskit Monastery and Bactrian camels on Hunder sand dunes.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Pangong Tso Turquoise Lake',
        activity:
            'Drive via Shyok Valley or Chang La to shimmering Pangong Tso, enjoying high-altitude lakeshore walks and crisp stargazing.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Thiksey Dawn & Departure',
        activity:
            'Catch morning prayers at Thiksey Monastery and visit Rancho\'s School in Shey before your morning flight out of Kushok Bakula.',
        isSunny: true,
      ),
    ],
    'rishikesh': [
      _DaySeed(
        title: 'Triveni Ghat Aarti & Ram Jhula',
        activity:
            'Walk across Ram Jhula and Janaki Setu suspension bridges, browse riverbank bookshops, and witness evening Ganga Aarti at Triveni Ghat.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Shivpuri Rapids & Beach Camp',
        activity:
            'Morning white-water rafting run from Shivpuri down Grade II–III Ganga rapids, followed by riverside boulder relaxation.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Beatles Ashram & Neer Garh Falls',
        activity:
            'Explore Chaurasi Kutia (Beatles Ashram) murals inside Rajaji buffer forest and trek up to Neer Garh Waterfall pools.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Kunjapuri Sunrise & Yoga Session',
        activity:
            'Pre-dawn drive to Kunjapuri Devi Temple for Himalayan peak views, followed by a guided riverside breathwork and yoga class.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Parmarth Niketan & Departure',
        activity:
            'Slow riverside breakfast in Tapovan, temple bell walk around Parmarth Niketan, and transfer toward Haridwar or Dehradun.',
        isSunny: true,
      ),
    ],
    'coorg': [
      _DaySeed(
        title: 'Madikeri Fort & Raja\'s Seat',
        activity:
            'Explore historic Madikeri Fort and Omkareshwara Temple before watching mist drift over Western Ghats valleys at Raja\'s Seat.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Abbey Falls & Coffee Estate Walk',
        activity:
            'Visit cascading Abbey Falls framed by spice vines, then take a guided Arabica coffee and pepper plantation tour.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Dubare & Golden Temple Bylakuppe',
        activity:
            'Cross the Kaveri river at Dubare Camp and marvel at Namdroling Monastery\'s golden statues in Bylakuppe.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Mandalpatti or Talacauvery',
        activity:
            'Take an early jeep ride up Mandalpatti grasslands or visit the sacred Kaveri origin shrine at Talacauvery and Bhagamandala.',
        isSunny: false,
      ),
      _DaySeed(
        title: 'Nisargadhama Bamboo & Departure',
        activity:
            'Stroll through Kaveri Nisargadhama bamboo groves, pick up Kodagu honey and dark roast beans, and depart.',
        isSunny: true,
      ),
    ],
    'darjeeling': [
      _DaySeed(
        title: 'Chowrasta & Mall Road Stroll',
        activity:
            'Arrive in Darjeeling, walk Observatory Hill and Chowrasta Mall Road, and warm up with momos and first-flush tea.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Tiger Hill & Batasia Loop',
        activity:
            'Rise before dawn for golden Kanchenjunga light at Tiger Hill, stop at Ghoom Monastery, and loop past Batasia War Memorial.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Himalayan Toy Train & Zoo',
        activity:
            'Ride the UNESCO Darjeeling Himalayan Railway steam joyride, then visit Padmaja Naidu Himalayan Zoo and Mountaineering Institute.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Happy Valley Tea & Rock Garden',
        activity:
            'Walk terraced tea bushes at Happy Valley Tea Estate, visit Peace Pagoda, and descend to Barbotey Rock Garden.',
        isSunny: false,
      ),
      _DaySeed(
        title: 'Mirik Lake Drive & Departure',
        activity:
            'Scenic pine-forest drive past Simana viewpoint and Sumendu Lake in Mirik on your way down to Bagdogra or NJP.',
        isSunny: true,
      ),
    ],
    'alleppey': [
      _DaySeed(
        title: 'Alappuzha Lighthouse & Canal Walk',
        activity:
            'Climb the historic red-and-white Alappuzha Lighthouse, watch Arabian Sea waves at the pier, and stroll shaded town canals.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Vembanad Houseboat Cruise',
        activity:
            'Board a traditional kettuvallam houseboat gliding through Vembanad Lake and palm-lined Punnamada channels with Kerala sadya.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Kuttanad Paddy Canoes',
        activity:
            'Take a quiet shikara or country canoe through narrow Kuttanad canals below sea-level rice paddies and coir-making villages.',
        isSunny: false,
      ),
      _DaySeed(
        title: 'Marari Beach & Krishnapuram',
        activity:
            'Spend the morning along peaceful Marari Beach sands and visit Krishnapuram Palace\'s mural gallery and Ambalapuzha Temple.',
        isSunny: true,
      ),
      _DaySeed(
        title: 'Coir Market & Departure',
        activity:
            'Browse local spice and coir craft shops near Mullakkal before catching your afternoon train or Kochi Airport transfer.',
        isSunny: true,
      ),
    ],
  };
}

class _DaySeed {
  final String title;
  final String activity;
  final bool isSunny;

  const _DaySeed({
    required this.title,
    required this.activity,
    required this.isSunny,
  });
}
