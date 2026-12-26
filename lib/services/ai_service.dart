import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../data/mock_data.dart';
import '../models/chat_message.dart';
import '../models/destination.dart';
import '../models/trip_plan.dart';

class AiPlannerContext {
  final String? selectedMonth;
  final bool useFahrenheit;
  final Set<String> travelPreferences;
  final List<Destination> destinations;

  const AiPlannerContext({
    required this.selectedMonth,
    required this.useFahrenheit,
    required this.travelPreferences,
    required this.destinations,
  });

  String formatTemp(int tempC) {
    if (!useFahrenheit) {
      return '$tempC°C';
    }
    final tempF = (tempC * 9 / 5 + 32).round();
    return '$tempF°F';
  }
}

abstract class AiService {
  Future<ChatMessage> sendTravelQuery({
    required String query,
    required AiPlannerContext context,
    List<ChatMessage> history = const [],
  });

  Future<TripPlan> buildItinerary({
    required Destination destination,
    required String month,
    required int daysCount,
    required int budgetInr,
    required String travelStyle,
    required bool useFahrenheit,
  });
}

class MockAiService implements AiService {
  final String reason;

  const MockAiService({
    this.reason = 'Offline travel intelligence active (demo mode).',
  });

  @override
  Future<ChatMessage> sendTravelQuery({
    required String query,
    required AiPlannerContext context,
    List<ChatMessage> history = const [],
  }) async {
    return MockData.buildAssistantReply(
      query,
      catalog: context.destinations,
      selectedMonth: context.selectedMonth,
      useFahrenheit: context.useFahrenheit,
    ).copyWith(
      source: AiResponseSource.fallback,
      diagnosticMessage: reason,
    );
  }

  @override
  Future<TripPlan> buildItinerary({
    required Destination destination,
    required String month,
    required int daysCount,
    required int budgetInr,
    required String travelStyle,
    required bool useFahrenheit,
  }) async {
    final endDay = 11 + daysCount;
    return TripPlan(
      id: 'gen_${DateTime.now().microsecondsSinceEpoch}',
      destinationId: destination.id,
      destinationName: destination.name,
      state: destination.state,
      month: month,
      daysCount: daysCount,
      budgetInr: budgetInr,
      travelStyle: travelStyle,
      dateRangeLabel: '$month 12 – $month $endDay',
      note: '$travelStyle itinerary crafted for $month weather.',
      days: MockData.buildItineraryDays(
        destination,
        daysCount,
        travelStyle,
        month: month,
        budgetInr: budgetInr,
      ),
      source: AiResponseSource.fallback,
      diagnosticMessage: reason,
    );
  }
}

class GeminiAiService implements AiService {
  static const String primaryModel = 'gemini-3.5-flash-lite';
  static const String secondaryModel = 'gemini-2.5-flash';

  final MockAiService _fallback = const MockAiService();
  final Duration timeout;
  final String modelName;

  GeminiAiService({
    this.timeout = const Duration(seconds: 20),
    this.modelName = primaryModel,
  });

  static String classifyError(Object error, {
    Duration timeout = const Duration(seconds: 20),
    String modelName = primaryModel,
  }) {
    final raw = error.toString();
    final lower = raw.toLowerCase();
    if (error is TimeoutException || lower.contains('timeout')) {
      return 'Gemini request timed out after ${timeout.inSeconds}s.';
    }
    if (lower.contains('integrity') ||
        lower.contains('playcore') ||
        lower.contains('unrecognized_version') ||
        lower.contains('play_store_not_found')) {
      return 'Play Integrity attestation rejected (sideloaded install or unlinked SHA-256).';
    }
    if (lower.contains('appcheck') ||
        lower.contains('app check') ||
        lower.contains('attestation')) {
      return 'Firebase App Check rejected request (verify Play Integrity or debug token).';
    }
    if (error is ServiceApiNotEnabled ||
        lower.contains('firebasevertexai.googleapis.com') ||
        lower.contains('permission_denied')) {
      return 'Firebase AI Logic API is not enabled or lacks permission.';
    }
    if (error is InvalidApiKey || lower.contains('api_key_invalid')) {
      return 'Firebase API key was rejected for Gemini.';
    }
    if (error is QuotaExceeded ||
        lower.contains('quota') ||
        lower.contains('429') ||
        lower.contains('resource_exhausted')) {
      return 'Gemini API quota exceeded. Please try again shortly.';
    }
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('unable to resolve host') ||
        lower.contains('network')) {
      return 'Network unavailable while contacting Gemini.';
    }
    if (lower.contains('not found') || lower.contains('404')) {
      return 'Configured Gemini model ($modelName) was not found.';
    }
    final compact = raw.replaceAll('\n', ' ').trim();
    if (compact.length > 110) {
      return 'Gemini error: ${compact.substring(0, 110)}…';
    }
    return 'Gemini error: $compact';
  }

  String _summarizeError(Object error) {
    return classifyError(error, timeout: timeout, modelName: modelName);
  }

  bool _shouldRetryWithSecondary(Object error) {
    final lower = error.toString().toLowerCase();
    return modelName != secondaryModel &&
        (lower.contains('not found') ||
            lower.contains('404') ||
            lower.contains('unsupported') ||
            lower.contains('model'));
  }

  Future<GenerateContentResponse> _generateWithSchema({
    required String systemInstruction,
    required Schema responseSchema,
    required String prompt,
  }) async {
    Future<GenerateContentResponse> runModel(String activeModel) {
      final model = FirebaseAI.googleAI().generativeModel(
        model: activeModel,
        systemInstruction: Content.system(systemInstruction),
        generationConfig: GenerationConfig(
          temperature: 0.4,
          responseMimeType: 'application/json',
          responseSchema: responseSchema,
        ),
      );
      return model
          .generateContent([Content.text(prompt)]).timeout(timeout);
    }

    try {
      return await runModel(modelName);
    } catch (e) {
      if (_shouldRetryWithSecondary(e)) {
        debugPrint(
          'GeminiAiService: primary model $modelName failed ($e); retrying with $secondaryModel',
        );
        return await runModel(secondaryModel);
      }
      rethrow;
    }
  }

  @override
  Future<ChatMessage> sendTravelQuery({
    required String query,
    required AiPlannerContext context,
    List<ChatMessage> history = const [],
  }) async {
    try {
      final chatSchema = Schema.object(
        properties: {
          'reply': Schema.string(
            description:
                'Concise 2-4 sentence Indian travel answer grounded in the supplied weather data and budgets.',
          ),
          'recommendedWindow': Schema.string(
            description:
                'Recommended date window such as Oct 12 – Oct 24 or Nov – Feb.',
          ),
          'weatherReasoning': Schema.string(
            description:
                'Short 1-2 sentence climate summary referencing score, temperature, and rain risk.',
          ),
          'recommendedDestinationIds': Schema.array(
            items: Schema.string(),
            description:
                '1 to 3 exact destination ids chosen strictly from the provided catalog.',
          ),
        },
      );

      final recentHistory = history.length > 6
          ? history.sublist(history.length - 6)
          : history;
      final promptBuffer = StringBuffer();
      if (recentHistory.isNotEmpty) {
        promptBuffer.writeln('Recent conversation:');
        for (final msg in recentHistory) {
          final speaker = msg.isUser ? 'User' : 'Assistant';
          promptBuffer.writeln('$speaker: ${msg.text}');
        }
        promptBuffer.writeln();
      }
      promptBuffer.writeln('Current user question: $query');

      final response = await _generateWithSchema(
        systemInstruction: _buildChatSystemInstruction(context),
        responseSchema: chatSchema,
        prompt: promptBuffer.toString(),
      );

      final rawText = response.text;
      if (rawText == null || rawText.trim().isEmpty) {
        const reason = 'Gemini returned an empty response.';
        debugPrint('GeminiAiService.sendTravelQuery: $reason');
        final fallback = await _fallback.sendTravelQuery(
          query: query,
          context: context,
          history: history,
        );
        return fallback.copyWith(
          source: AiResponseSource.fallback,
          diagnosticMessage: reason,
        );
      }

      final decoded = _parseJsonObject(rawText);
      if (decoded == null) {
        const reason = 'Gemini returned unparseable JSON.';
        debugPrint('GeminiAiService.sendTravelQuery: $reason raw=$rawText');
        final fallback = await _fallback.sendTravelQuery(
          query: query,
          context: context,
          history: history,
        );
        return fallback.copyWith(
          source: AiResponseSource.fallback,
          diagnosticMessage: reason,
        );
      }

      final knownIds = {for (final d in context.destinations) d.id};
      final idByLower = <String, String>{
        for (final d in context.destinations) d.id.toLowerCase(): d.id,
        for (final d in context.destinations) d.name.toLowerCase(): d.id,
      };
      final rawIds = decoded['recommendedDestinationIds'];
      final matchedIds = <String>[];
      if (rawIds is List) {
        for (final item in rawIds) {
          final rawCandidate = item.toString().trim();
          final resolvedId = knownIds.contains(rawCandidate)
              ? rawCandidate
              : idByLower[rawCandidate.toLowerCase()];
          if (resolvedId != null && !matchedIds.contains(resolvedId)) {
            matchedIds.add(resolvedId);
          }
          if (matchedIds.length >= 3) {
            break;
          }
        }
      }

      final replyText = decoded['reply']?.toString().trim() ?? '';
      if (replyText.isEmpty) {
        const reason = 'Gemini JSON omitted the reply field.';
        debugPrint('GeminiAiService.sendTravelQuery: $reason');
        final fallback = await _fallback.sendTravelQuery(
          query: query,
          context: context,
          history: history,
        );
        return fallback.copyWith(
          source: AiResponseSource.fallback,
          diagnosticMessage: reason,
        );
      }

      final windowText = decoded['recommendedWindow']?.toString().trim();
      final reasoningText = decoded['weatherReasoning']?.toString().trim();

      if (matchedIds.isEmpty) {
        final fallbackReply = MockData.buildAssistantReply(
          query,
          catalog: context.destinations,
          selectedMonth: context.selectedMonth,
          useFahrenheit: context.useFahrenheit,
        );
        matchedIds.addAll(
          fallbackReply.recommendedDestinationIds
              .where(knownIds.contains)
              .take(2),
        );
      }

      return ChatMessage(
        id: 'bot_${DateTime.now().microsecondsSinceEpoch}',
        isUser: false,
        text: replyText,
        timestampLabel: 'Just now',
        recommendedDestinationIds: matchedIds,
        recommendedWindow:
            windowText != null && windowText.isNotEmpty ? windowText : null,
        weatherReasoning: reasoningText != null && reasoningText.isNotEmpty
            ? reasoningText
            : null,
        contextMonth: MockData.inferMonthFromQuery(query) ?? context.selectedMonth,
        source: AiResponseSource.liveGemini,
      );
    } catch (e, st) {
      final summary = _summarizeError(e);
      debugPrint('GeminiAiService.sendTravelQuery error: $e\n$st');
      final fallback = await _fallback.sendTravelQuery(
        query: query,
        context: context,
        history: history,
      );
      return fallback.copyWith(
        source: AiResponseSource.fallback,
        diagnosticMessage: summary,
      );
    }
  }

  @override
  Future<TripPlan> buildItinerary({
    required Destination destination,
    required String month,
    required int daysCount,
    required int budgetInr,
    required String travelStyle,
    required bool useFahrenheit,
  }) async {
    try {
      final itinerarySchema = Schema.object(
        properties: {
          'dateRangeLabel': Schema.string(
            description: 'Short date window in the chosen month.',
          ),
          'note': Schema.string(
            description:
                'One-sentence weather, crowd, and packing tip for this trip.',
          ),
          'days': Schema.array(
            items: Schema.object(
              properties: {
                'dayNumber': Schema.integer(),
                'title': Schema.string(),
                'activity': Schema.string(),
                'isSunny': Schema.boolean(),
              },
            ),
          ),
        },
      );

      final score = destination.scoreForMonth(month);
      final tempC = destination.tempForMonth(month);
      final tempText = useFahrenheit
          ? '${(tempC * 9 / 5 + 32).round()}°F'
          : '$tempC°C';
      final monthLabel = destination.monthlyLabels[month] ?? 'Seasonal';

      final prompt = '''
Create a $daysCount-day itinerary for ${destination.name}, ${destination.state} in $month.
Trip parameters:
- Travel style: $travelStyle
- Total budget: ₹$budgetInr
- $month weather suitability: $score/100 ($monthLabel)
- Average temperature in $month: $tempText
- Overall rain risk: ${destination.rainRisk}
- Crowd level: ${destination.crowdLevel}
- Notable local events: ${destination.festivals.join(', ')}
- Travel advisory: ${destination.advisoryText}

Return exactly $daysCount ordered days numbered 1 to $daysCount. Keep each title 3-6 words and each activity 1-2 concrete sentences mentioning real places in ${destination.name}.
''';

      final response = await _generateWithSchema(
        systemInstruction:
            'You are SmartTrip India AI Itinerary Planner. '
            'Generate practical, realistic Indian day-by-day travel schedules aligned with historical weather, local festivals, travel style, and INR budgets.',
        responseSchema: itinerarySchema,
        prompt: prompt,
      );

      final rawText = response.text;
      if (rawText == null || rawText.trim().isEmpty) {
        const reason = 'Gemini returned an empty itinerary response.';
        debugPrint('GeminiAiService.buildItinerary: $reason');
        final fallback = await _fallback.buildItinerary(
          destination: destination,
          month: month,
          daysCount: daysCount,
          budgetInr: budgetInr,
          travelStyle: travelStyle,
          useFahrenheit: useFahrenheit,
        );
        return fallback.copyWith(
          source: AiResponseSource.fallback,
          diagnosticMessage: reason,
        );
      }

      final decoded = _parseJsonObject(rawText);
      if (decoded == null) {
        const reason = 'Gemini returned unparseable itinerary JSON.';
        debugPrint('GeminiAiService.buildItinerary: $reason raw=$rawText');
        final fallback = await _fallback.buildItinerary(
          destination: destination,
          month: month,
          daysCount: daysCount,
          budgetInr: budgetInr,
          travelStyle: travelStyle,
          useFahrenheit: useFahrenheit,
        );
        return fallback.copyWith(
          source: AiResponseSource.fallback,
          diagnosticMessage: reason,
        );
      }

      final rawDays = decoded['days'];
      if (rawDays is! List || rawDays.isEmpty) {
        const reason = 'Gemini itinerary JSON had no days list.';
        debugPrint('GeminiAiService.buildItinerary: $reason');
        final fallback = await _fallback.buildItinerary(
          destination: destination,
          month: month,
          daysCount: daysCount,
          budgetInr: budgetInr,
          travelStyle: travelStyle,
          useFahrenheit: useFahrenheit,
        );
        return fallback.copyWith(
          source: AiResponseSource.fallback,
          diagnosticMessage: reason,
        );
      }

      final parsedDays = <ItineraryDay>[];
      for (var i = 0; i < rawDays.length && parsedDays.length < daysCount; i++) {
        final item = rawDays[i];
        if (item is Map<dynamic, dynamic>) {
          final map = item.map((k, v) => MapEntry(k.toString(), v));
          final title = map['title']?.toString().trim() ?? '';
          final activity = map['activity']?.toString().trim() ?? '';
          if (title.isNotEmpty && activity.isNotEmpty) {
            parsedDays.add(
              ItineraryDay(
                dayNumber: parsedDays.length + 1,
                title: title,
                activity: activity,
                isSunny: map['isSunny'] != false,
              ),
            );
          }
        }
      }

      if (parsedDays.isEmpty) {
        const reason = 'Gemini itinerary days lacked titles or activities.';
        debugPrint('GeminiAiService.buildItinerary: $reason');
        final fallback = await _fallback.buildItinerary(
          destination: destination,
          month: month,
          daysCount: daysCount,
          budgetInr: budgetInr,
          travelStyle: travelStyle,
          useFahrenheit: useFahrenheit,
        );
        return fallback.copyWith(
          source: AiResponseSource.fallback,
          diagnosticMessage: reason,
        );
      }

      if (parsedDays.length < daysCount) {
        final filler = MockData.buildItineraryDays(
          destination,
          daysCount,
          travelStyle,
          month: month,
          budgetInr: budgetInr,
        );
        for (var i = parsedDays.length; i < daysCount; i++) {
          parsedDays.add(
            ItineraryDay(
              dayNumber: i + 1,
              title: filler[i].title,
              activity: filler[i].activity,
              isSunny: filler[i].isSunny,
            ),
          );
        }
      }

      final endDay = 11 + daysCount;
      final dateRangeLabel = decoded['dateRangeLabel']?.toString().trim();
      final note = decoded['note']?.toString().trim();

      return TripPlan(
        id: 'gen_${DateTime.now().microsecondsSinceEpoch}',
        destinationId: destination.id,
        destinationName: destination.name,
        state: destination.state,
        month: month,
        daysCount: daysCount,
        budgetInr: budgetInr,
        travelStyle: travelStyle,
        dateRangeLabel:
            dateRangeLabel != null && dateRangeLabel.isNotEmpty
                ? dateRangeLabel
                : '$month 12 – $month $endDay',
        note: note != null && note.isNotEmpty
            ? note
            : '$travelStyle itinerary crafted for $month weather.',
        days: parsedDays,
        source: AiResponseSource.liveGemini,
      );
    } catch (e, st) {
      final summary = _summarizeError(e);
      debugPrint('GeminiAiService.buildItinerary error: $e\n$st');
      final fallback = await _fallback.buildItinerary(
        destination: destination,
        month: month,
        daysCount: daysCount,
        budgetInr: budgetInr,
        travelStyle: travelStyle,
        useFahrenheit: useFahrenheit,
      );
      return fallback.copyWith(
        source: AiResponseSource.fallback,
        diagnosticMessage: summary,
      );
    }
  }

  String _buildChatSystemInstruction(AiPlannerContext context) {
    final activeMonth = context.selectedMonth;
    final unit = context.useFahrenheit ? 'Fahrenheit (°F)' : 'Celsius (°C)';
    final prefs = context.travelPreferences.isEmpty
        ? 'General'
        : context.travelPreferences.join(', ');

    final catalogLines = context.destinations.take(18).map((dest) {
      final evalMonth = activeMonth ?? dest.bestMonth;
      final score = dest.scoreForMonth(evalMonth);
      final temp = context.formatTemp(dest.tempForMonth(evalMonth));
      final label = dest.monthlyLabels[evalMonth] ?? 'Seasonal';
      return '- id=${dest.id} | ${dest.name} (${dest.state}) | '
          'best=${dest.bestMonth} (${dest.baseScore}/100) | '
          '$evalMonth: $score/100 ($label), temp=$temp, '
          'rainRisk=${dest.rainRisk}, budget=₹${dest.idealBudgetInr}, '
          'event=${dest.topEvent}';
    }).join('\n');

    return '''
You are SmartTrip India AI, an Indian travel and historical weather intelligence assistant.
User context:
- Selected Explore month filter: ${activeMonth ?? 'None (use each place best month or the month asked by user)'}
- Temperature unit: $unit
- Travel preferences: $prefs

Live SmartTrip India weather catalog:
$catalogLines

Guidelines:
- Always ground weather advice, temperatures, and suitability scores in the catalog above when relevant, and express temperatures in $unit.
- Only return destination ids in recommendedDestinationIds that exactly match an `id=` from the catalog above.
- Keep `reply` concise, helpful, and specific to India.
''';
  }

  Map<String, dynamic>? _parseJsonObject(String rawText) {
    var cleaned = rawText.trim();
    if (cleaned.startsWith('```')) {
      final lines = cleaned.split('\n');
      if (lines.length >= 3) {
        cleaned = lines.sublist(1, lines.length - 1).join('\n').trim();
      }
    }
    Map<String, dynamic>? tryDecode(String candidate) {
      try {
        final decoded = jsonDecode(candidate);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        if (decoded is Map<dynamic, dynamic>) {
          return decoded.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {}
      return null;
    }

    final direct = tryDecode(cleaned);
    if (direct != null) {
      return direct;
    }
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start != -1 && end > start) {
      return tryDecode(cleaned.substring(start, end + 1));
    }
    return null;
  }
}
