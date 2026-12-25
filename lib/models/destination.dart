class RemoteMonthlyWeather {
  final int month;
  final String monthName;
  final double avgTempC;
  final double minTempC;
  final double maxTempC;
  final double avgRainfallMm;
  final double rainyDaysRatio;
  final double avgWindKmh;
  final double tempSpreadC;
  final double suitabilityScore;
  final String label;

  const RemoteMonthlyWeather({
    required this.month,
    required this.monthName,
    required this.avgTempC,
    required this.minTempC,
    required this.maxTempC,
    required this.avgRainfallMm,
    required this.rainyDaysRatio,
    required this.avgWindKmh,
    required this.tempSpreadC,
    required this.suitabilityScore,
    required this.label,
  });

  factory RemoteMonthlyWeather.fromMap(Map<String, dynamic> map) {
    return RemoteMonthlyWeather(
      month: (map['month'] as num?)?.toInt() ?? 1,
      monthName: map['monthName']?.toString() ?? 'Jan',
      avgTempC: (map['avgTempC'] as num?)?.toDouble() ?? 22.0,
      minTempC: (map['minTempC'] as num?)?.toDouble() ?? 16.0,
      maxTempC: (map['maxTempC'] as num?)?.toDouble() ?? 28.0,
      avgRainfallMm: (map['avgRainfallMm'] as num?)?.toDouble() ?? 0.0,
      rainyDaysRatio: (map['rainyDaysRatio'] as num?)?.toDouble() ?? 0.0,
      avgWindKmh: (map['avgWindKmh'] as num?)?.toDouble() ?? 10.0,
      tempSpreadC: (map['tempSpreadC'] as num?)?.toDouble() ?? 10.0,
      suitabilityScore: (map['suitabilityScore'] as num?)?.toDouble() ?? 70.0,
      label: map['label']?.toString() ?? 'Moderate',
    );
  }
}

class FirestoreWeatherProfile {
  final String id;
  final String districtId;
  final String name;
  final String state;
  final String district;
  final String terrainType;
  final double latitude;
  final double longitude;
  final String bestMonth;
  final double bestScore;
  final double avgTempC;
  final String rainRisk;
  final List<RemoteMonthlyWeather> monthlyScores;

  const FirestoreWeatherProfile({
    required this.id,
    required this.districtId,
    required this.name,
    required this.state,
    required this.district,
    required this.terrainType,
    required this.latitude,
    required this.longitude,
    required this.bestMonth,
    required this.bestScore,
    required this.avgTempC,
    required this.rainRisk,
    required this.monthlyScores,
  });

  factory FirestoreWeatherProfile.fromMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    final rawMonths = map['monthlyScores'];
    final months = rawMonths is List
        ? rawMonths
            .whereType<Map<dynamic, dynamic>>()
            .map(
              (item) => RemoteMonthlyWeather.fromMap(
                item.map((k, v) => MapEntry(k.toString(), v)),
              ),
            )
            .toList()
        : <RemoteMonthlyWeather>[];
    months.sort((a, b) => a.month.compareTo(b.month));

    final districtName = map['district']?.toString() ?? docId;
    return FirestoreWeatherProfile(
      id: map['destinationId']?.toString() ?? docId,
      districtId: map['districtId']?.toString() ?? docId,
      name: map['name']?.toString() ?? districtName,
      state: map['state']?.toString() ?? 'India',
      district: districtName,
      terrainType: map['terrainType']?.toString() ?? 'plains',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 22.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 79.0,
      bestMonth: map['bestMonth']?.toString() ?? 'Nov',
      bestScore: (map['bestScore'] as num?)?.toDouble() ?? 75.0,
      avgTempC: (map['avgTempC'] as num?)?.toDouble() ?? 22.0,
      rainRisk: map['rainRisk']?.toString() ?? 'Moderate',
      monthlyScores: months,
    );
  }
}

class MonthlyWeatherPoint {
  final String month;
  final int avgTempC;
  final int rainfallMm;

  const MonthlyWeatherPoint({
    required this.month,
    required this.avgTempC,
    required this.rainfallMm,
  });
}

class ForecastDay {
  final String dayLabel;
  final int tempC;
  final bool isSunny;
  final String condition;

  const ForecastDay({
    required this.dayLabel,
    required this.tempC,
    required this.isSunny,
    required this.condition,
  });
}

class ScoreBreakdown {
  final int weatherComfort;
  final int crowdLevel;
  final int eventActivity;
  final int budgetFit;

  const ScoreBreakdown({
    required this.weatherComfort,
    required this.crowdLevel,
    required this.eventActivity,
    required this.budgetFit,
  });
}

enum ArtworkScene {
  himalaya,
  lakePalace,
  beachPalms,
  teaHills,
  pinkFort,
  ladakhPass,
  riverBridge,
  coffeeMist,
  toyTrainHills,
  islandLagoon,
  backwaters,
}

class Destination {
  final String id;
  final String name;
  final String state;
  final String tagline;
  final String description;
  final int baseScore;
  final int avgTempC;
  final String bestMonth;
  final String bestDatesWindow;
  final List<String> categories;
  final String rainRisk;
  final String crowdLevel;
  final int idealBudgetInr;
  final String topEvent;
  final List<String> festivals;
  final String advisoryText;
  final double mapX;
  final double mapY;
  final List<MonthlyWeatherPoint> monthlyHistory;
  final Map<String, int> monthlyScores;
  final Map<String, String> monthlyLabels;
  final List<ForecastDay> forecast;
  final ScoreBreakdown breakdown;
  final ArtworkScene scene;
  final String? imageUrl;
  final Map<String, String> weatherImageUrls;

  const Destination({
    required this.id,
    required this.name,
    required this.state,
    required this.tagline,
    required this.description,
    required this.baseScore,
    required this.avgTempC,
    required this.bestMonth,
    required this.bestDatesWindow,
    required this.categories,
    required this.rainRisk,
    required this.crowdLevel,
    required this.idealBudgetInr,
    required this.topEvent,
    required this.festivals,
    required this.advisoryText,
    required this.mapX,
    required this.mapY,
    required this.monthlyHistory,
    this.monthlyScores = const {},
    this.monthlyLabels = const {},
    required this.forecast,
    required this.breakdown,
    required this.scene,
    this.imageUrl,
    this.weatherImageUrls = const {},
  });

  Destination withImageUrl(String? nextImageUrl) {
    if (nextImageUrl == null || nextImageUrl.isEmpty || nextImageUrl == imageUrl) {
      return this;
    }
    return Destination(
      id: id,
      name: name,
      state: state,
      tagline: tagline,
      description: description,
      baseScore: baseScore,
      avgTempC: avgTempC,
      bestMonth: bestMonth,
      bestDatesWindow: bestDatesWindow,
      categories: categories,
      rainRisk: rainRisk,
      crowdLevel: crowdLevel,
      idealBudgetInr: idealBudgetInr,
      topEvent: topEvent,
      festivals: festivals,
      advisoryText: advisoryText,
      mapX: mapX,
      mapY: mapY,
      monthlyHistory: monthlyHistory,
      monthlyScores: monthlyScores,
      monthlyLabels: monthlyLabels,
      forecast: forecast,
      breakdown: breakdown,
      scene: scene,
      imageUrl: nextImageUrl,
      weatherImageUrls: weatherImageUrls,
    );
  }

  Destination withWeatherImageUrl(String key, String? nextUrl) {
    if (nextUrl == null || nextUrl.isEmpty) {
      return this;
    }
    if (weatherImageUrls[key] == nextUrl) {
      return this;
    }
    final nextMap = Map<String, String>.from(weatherImageUrls)..[key] = nextUrl;
    return Destination(
      id: id,
      name: name,
      state: state,
      tagline: tagline,
      description: description,
      baseScore: baseScore,
      avgTempC: avgTempC,
      bestMonth: bestMonth,
      bestDatesWindow: bestDatesWindow,
      categories: categories,
      rainRisk: rainRisk,
      crowdLevel: crowdLevel,
      idealBudgetInr: idealBudgetInr,
      topEvent: topEvent,
      festivals: festivals,
      advisoryText: advisoryText,
      mapX: mapX,
      mapY: mapY,
      monthlyHistory: monthlyHistory,
      monthlyScores: monthlyScores,
      monthlyLabels: monthlyLabels,
      forecast: forecast,
      breakdown: breakdown,
      scene: scene,
      imageUrl: imageUrl ?? nextUrl,
      weatherImageUrls: Map.unmodifiable(nextMap),
    );
  }

  String weatherBucketForMonth(String? month) {
    if (month == null || month.isEmpty) {
      return 'default';
    }
    MonthlyWeatherPoint? point;
    for (final item in monthlyHistory) {
      if (item.month == month) {
        point = item;
        break;
      }
    }
    final temp = point?.avgTempC ?? avgTempC;
    final rain = point?.rainfallMm ?? 0;
    if (temp <= 5 ||
        (categories.contains('Mountains') &&
            const {'Dec', 'Jan', 'Feb'}.contains(month) &&
            temp <= 14)) {
      return 'snow';
    }
    if (rain >= 140) {
      return 'rain';
    }
    if (rain >= 60 && temp <= 21) {
      return 'fog';
    }
    return 'clear';
  }

  String? imageUrlForMonth(String? month) {
    if (month != null && month.isNotEmpty) {
      final byMonth = weatherImageUrls[month];
      if (byMonth != null && byMonth.isNotEmpty) {
        return byMonth;
      }
      final bucket = weatherBucketForMonth(month);
      final byBucket = weatherImageUrls[bucket];
      if (byBucket != null && byBucket.isNotEmpty) {
        return byBucket;
      }
    }
    return imageUrl;
  }

  Destination mergeRemoteWeather(FirestoreWeatherProfile profile) {
    if (profile.monthlyScores.isEmpty) {
      return this;
    }
    final nextHistory = profile.monthlyScores
        .map(
          (m) => MonthlyWeatherPoint(
            month: m.monthName,
            avgTempC: m.avgTempC.round(),
            rainfallMm: m.avgRainfallMm.round(),
          ),
        )
        .toList();
    final nextScores = <String, int>{
      for (final m in profile.monthlyScores)
        m.monthName: m.suitabilityScore.round().clamp(0, 100),
    };
    final nextLabels = <String, String>{
      for (final m in profile.monthlyScores) m.monthName: m.label,
    };
    final peakScore = profile.bestScore.round().clamp(0, 100);
    final updatedBestWindow = profile.bestMonth == bestMonth
        ? bestDatesWindow
        : '${profile.bestMonth} 08 – ${profile.bestMonth} 24';

    return Destination(
      id: id,
      name: name,
      state: state,
      tagline: tagline,
      description: description,
      baseScore: peakScore,
      avgTempC: profile.avgTempC.round(),
      bestMonth: profile.bestMonth,
      bestDatesWindow: updatedBestWindow,
      categories: categories,
      rainRisk: profile.rainRisk,
      crowdLevel: crowdLevel,
      idealBudgetInr: idealBudgetInr,
      topEvent: topEvent,
      festivals: festivals,
      advisoryText: advisoryText,
      mapX: mapX,
      mapY: mapY,
      monthlyHistory: nextHistory,
      monthlyScores: nextScores,
      monthlyLabels: nextLabels,
      forecast: forecast,
      breakdown: ScoreBreakdown(
        weatherComfort: peakScore,
        crowdLevel: breakdown.crowdLevel,
        eventActivity: breakdown.eventActivity,
        budgetFit: breakdown.budgetFit,
      ),
      scene: scene,
      imageUrl: imageUrl,
      weatherImageUrls: weatherImageUrls,
    );
  }

  factory Destination.fromDistrictProfile(FirestoreWeatherProfile profile) {
    final history = profile.monthlyScores
        .map(
          (m) => MonthlyWeatherPoint(
            month: m.monthName,
            avgTempC: m.avgTempC.round(),
            rainfallMm: m.avgRainfallMm.round(),
          ),
        )
        .toList();
    final scores = <String, int>{
      for (final m in profile.monthlyScores)
        m.monthName: m.suitabilityScore.round().clamp(0, 100),
    };
    final labels = <String, String>{
      for (final m in profile.monthlyScores) m.monthName: m.label,
    };
    final peakScore = profile.bestScore.round().clamp(0, 100);
    final peakTemp = profile.avgTempC.round();
    final categories = switch (profile.terrainType) {
      'mountain' => const ['Mountains', 'Adventure'],
      'coastal' => const ['Beaches', 'Weekend'],
      'desert' => const ['Heritage', 'Monsoon-Safe'],
      'plateau' => const ['Weekend', 'Heritage'],
      _ => const ['Heritage', 'Weekend'],
    };
    final scene = switch (profile.terrainType) {
      'mountain' => ArtworkScene.himalaya,
      'coastal' => ArtworkScene.beachPalms,
      'desert' => ArtworkScene.pinkFort,
      'plateau' => ArtworkScene.teaHills,
      _ => ArtworkScene.riverBridge,
    };
    final terrainTagline = switch (profile.terrainType) {
      'mountain' => 'Scenic hill district in ${profile.state}',
      'coastal' => 'Coastal breezes & shoreline in ${profile.state}',
      'desert' => 'Heritage desert sands in ${profile.state}',
      'plateau' => 'Elevated plateau trails in ${profile.state}',
      _ => 'Cultural plains getaway in ${profile.state}',
    };
    final normX = ((profile.longitude - 68.0) / 29.5 * 0.74 + 0.14).clamp(
      0.12,
      0.88,
    );
    final normY = ((37.0 - profile.latitude) / 29.5 * 0.80 + 0.08).clamp(
      0.08,
      0.90,
    );

    return Destination(
      id: 'district_${profile.districtId}',
      name: profile.district,
      state: profile.state,
      tagline: terrainTagline,
      description:
          '5-year Open-Meteo climate profile for ${profile.district}, ${profile.state}. Peak travel comfort occurs in ${profile.bestMonth} around $peakTemp°C.',
      baseScore: peakScore,
      avgTempC: peakTemp,
      bestMonth: profile.bestMonth,
      bestDatesWindow: '${profile.bestMonth} 08 – ${profile.bestMonth} 24',
      categories: categories,
      rainRisk: profile.rainRisk,
      crowdLevel: 'Low',
      idealBudgetInr: 11500,
      topEvent: '${profile.district} Local Fair',
      festivals: [
        '${profile.bestMonth} Peak Weather Window',
        '${profile.state} Regional Harvest Fair',
      ],
      advisoryText:
          'Offbeat district profile powered by 5-year historical rainfall and temperature models.',
      mapX: normX,
      mapY: normY,
      monthlyHistory: history,
      monthlyScores: scores,
      monthlyLabels: labels,
      forecast: [
        ForecastDay(
          dayLabel: 'Today',
          tempC: peakTemp,
          isSunny: profile.rainRisk != 'High',
          condition: profile.rainRisk == 'High' ? 'Humid' : 'Clear',
        ),
        ForecastDay(dayLabel: 'Tue', tempC: peakTemp + 1, isSunny: true, condition: 'Sunny'),
        ForecastDay(dayLabel: 'Wed', tempC: peakTemp, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Thu', tempC: peakTemp - 1, isSunny: true, condition: 'Pleasant'),
        ForecastDay(dayLabel: 'Fri', tempC: peakTemp + 1, isSunny: true, condition: 'Clear'),
        ForecastDay(dayLabel: 'Sat', tempC: peakTemp, isSunny: false, condition: 'Breezy'),
        ForecastDay(dayLabel: 'Sun', tempC: peakTemp, isSunny: true, condition: 'Sunny'),
      ],
      breakdown: ScoreBreakdown(
        weatherComfort: peakScore,
        crowdLevel: 88,
        eventActivity: 74,
        budgetFit: 86,
      ),
      scene: scene,
    );
  }

  int scoreForMonth(String? month) {
    if (month == null || month.isEmpty) {
      return baseScore;
    }
    final exact = monthlyScores[month];
    if (exact != null) {
      return exact.clamp(0, 100);
    }
    if (month == bestMonth) {
      return baseScore.clamp(45, 98);
    }
    const monsoonMonths = {'Jun', 'Jul', 'Aug'};
    final isMonsoonSafe = categories.contains('Monsoon-Safe');
    final delta = monsoonMonths.contains(month) && !isMonsoonSafe ? -10 : -4;
    return (baseScore + delta).clamp(45, 98);
  }

  int tempForMonth(String? month) {
    if (month == null || month.isEmpty) {
      return avgTempC;
    }
    for (final point in monthlyHistory) {
      if (point.month == month) {
        return point.avgTempC;
      }
    }
    return avgTempC;
  }
}

class TravelAdvisory {
  final String id;
  final String category;
  final String title;
  final String location;
  final String summary;
  final bool isWarning;
  final bool isWeatherType;

  const TravelAdvisory({
    required this.id,
    required this.category,
    required this.title,
    required this.location,
    required this.summary,
    required this.isWarning,
    required this.isWeatherType,
  });
}
