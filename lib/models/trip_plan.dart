import 'chat_message.dart';

class ItineraryDay {
  final int dayNumber;
  final String title;
  final String activity;
  final bool isSunny;

  const ItineraryDay({
    required this.dayNumber,
    required this.title,
    required this.activity,
    required this.isSunny,
  });

  Map<String, dynamic> toMap() {
    return {
      'dayNumber': dayNumber,
      'title': title,
      'activity': activity,
      'isSunny': isSunny,
    };
  }

  factory ItineraryDay.fromMap(Map<String, dynamic> map) {
    return ItineraryDay(
      dayNumber: (map['dayNumber'] as num?)?.toInt() ?? 1,
      title: map['title']?.toString() ?? 'Day plan',
      activity: map['activity']?.toString() ?? '',
      isSunny: map['isSunny'] != false,
    );
  }
}

class TripPlan {
  final String id;
  final String destinationId;
  final String destinationName;
  final String state;
  final String month;
  final int daysCount;
  final int budgetInr;
  final String travelStyle;
  final String dateRangeLabel;
  final String note;
  final List<ItineraryDay> days;
  final AiResponseSource source;
  final String? diagnosticMessage;

  const TripPlan({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.state,
    required this.month,
    required this.daysCount,
    required this.budgetInr,
    required this.travelStyle,
    required this.dateRangeLabel,
    required this.note,
    required this.days,
    this.source = AiResponseSource.demo,
    this.diagnosticMessage,
  });

  TripPlan copyWith({
    String? note,
    String? dateRangeLabel,
    AiResponseSource? source,
    String? diagnosticMessage,
  }) {
    return TripPlan(
      id: id,
      destinationId: destinationId,
      destinationName: destinationName,
      state: state,
      month: month,
      daysCount: daysCount,
      budgetInr: budgetInr,
      travelStyle: travelStyle,
      dateRangeLabel: dateRangeLabel ?? this.dateRangeLabel,
      note: note ?? this.note,
      days: days,
      source: source ?? this.source,
      diagnosticMessage: diagnosticMessage ?? this.diagnosticMessage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': '$destinationName ($daysCount d)',
      'destinationId': destinationId,
      'destinationName': destinationName,
      'state': state,
      'month': month,
      'daysCount': daysCount,
      'budgetInr': budgetInr,
      'travelStyle': travelStyle,
      'dates': dateRangeLabel,
      'notes': note,
      'days': days.map((d) => d.toMap()).toList(),
      'source': source.name,
    };
  }

  factory TripPlan.fromMap(Map<String, dynamic> map) {
    final rawDays = map['days'];
    final parsedDays = rawDays is List
        ? rawDays
            .whereType<Map<dynamic, dynamic>>()
            .map(
              (item) => ItineraryDay.fromMap(
                item.map((k, v) => MapEntry(k.toString(), v)),
              ),
            )
            .toList()
        : <ItineraryDay>[];

    final rawSource = map['source']?.toString();
    final parsedSource = AiResponseSource.values.firstWhere(
      (s) => s.name == rawSource,
      orElse: () => AiResponseSource.demo,
    );

    return TripPlan(
      id: map['id']?.toString() ??
          'trip_${DateTime.now().microsecondsSinceEpoch}',
      destinationId: map['destinationId']?.toString() ?? 'manali',
      destinationName: map['destinationName']?.toString() ?? 'Manali',
      state: map['state']?.toString() ?? 'Himachal Pradesh',
      month: map['month']?.toString() ?? 'Oct',
      daysCount: (map['daysCount'] as num?)?.toInt() ?? 4,
      budgetInr: (map['budgetInr'] as num?)?.toInt() ?? 12500,
      travelStyle: map['travelStyle']?.toString() ?? 'Friends',
      dateRangeLabel: map['dates']?.toString() ??
          map['dateRangeLabel']?.toString() ??
          'Oct 12 – Oct 15',
      note: map['notes']?.toString() ?? map['note']?.toString() ?? '',
      days: parsedDays,
      source: parsedSource,
    );
  }
}
