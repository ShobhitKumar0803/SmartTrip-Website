import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smarttrip_india/main.dart';
import 'package:smarttrip_india/models/chat_message.dart';
import 'package:smarttrip_india/models/destination.dart';
import 'package:smarttrip_india/models/trip_plan.dart';
import 'package:smarttrip_india/services/ai_service.dart';
import 'package:smarttrip_india/services/auth_service.dart';
import 'package:smarttrip_india/services/firestore_service.dart';
import 'package:smarttrip_india/services/place_photo_service.dart';
import 'package:smarttrip_india/state/app_state.dart';
import 'package:smarttrip_india/widgets/destination_artwork.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

class _CapturingMockAiService extends MockAiService {
  AiPlannerContext? lastContext;

  @override
  Future<ChatMessage> sendTravelQuery({
    required String query,
    required AiPlannerContext context,
    List<ChatMessage> history = const [],
  }) {
    lastContext = context;
    return super.sendTravelQuery(
      query: query,
      context: context,
      history: history,
    );
  }
}

class _TestUidAuthService extends MockAuthService {
  @override
  Future<AuthUserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return AuthUserProfile(
      uid: 'uid_test_123',
      name: 'Aditi',
      email: email.trim(),
      isGuest: false,
    );
  }
}

class _FakeSpeechPlatform extends SpeechToTextPlatform {
  bool shouldInitialize = true;
  bool permissionGranted = true;
  bool startedListening = false;

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<bool> initialize({
    debugLogging = false,
    List<SpeechConfigOption>? options,
  }) async {
    return shouldInitialize;
  }

  @override
  Future<bool> listen({
    String? localeId,
    partialResults = true,
    onDevice = false,
    int listenMode = 0,
    sampleRate = 0,
    SpeechListenOptions? options,
  }) async {
    startedListening = true;
    onStatus?.call('listening');
    onTextRecognition?.call(
      jsonEncode({
        'alternates': [
          {'recognizedWords': 'Best beaches in Feb', 'confidence': 0.9},
        ],
        'resultType': 0,
      }),
    );
    return true;
  }

  @override
  Future<void> stop() async {
    onStatus?.call('notListening');
  }

  @override
  Future<void> cancel() async {
    onStatus?.call('notListening');
  }
}

class _SwitchableAiService implements AiService {
  bool failNext = true;
  int callCount = 0;

  @override
  Future<ChatMessage> sendTravelQuery({
    required String query,
    required AiPlannerContext context,
    List<ChatMessage> history = const [],
  }) async {
    callCount++;
    if (failNext) {
      return MockAiService(
        reason: 'Gemini unavailable on test retry #$callCount.',
      ).sendTravelQuery(
        query: query,
        context: context,
        history: history,
      );
    }
    return const ChatMessage(
      id: 'live_1',
      isUser: false,
      text: 'Live Gemini verified recommendation for Udaipur.',
      timestampLabel: 'Just now',
      recommendedDestinationIds: ['udaipur'],
      recommendedWindow: 'Nov 04 – Nov 18',
      weatherReasoning: '27°C dry skies and 88/100 suitability.',
      source: AiResponseSource.liveGemini,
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
  }) {
    return const MockAiService().buildItinerary(
      destination: destination,
      month: month,
      daysCount: daysCount,
      budgetInr: budgetInr,
      travelStyle: travelStyle,
      useFahrenheit: useFahrenheit,
    );
  }
}

void main() {
  Future<AppState> authenticatedState() async {
    final state = AppState(
      authService: MockAuthService(),
      firestoreService: MockFirestoreService(),
    );
    await state.continueAsGuest();
    return state;
  }

  testWidgets('App launches and navigates from splash/onboarding/auth to Explore',
      (tester) async {
    await tester.pumpWidget(const SmartTripApp());

    expect(find.text('SmartTrip India'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Historical Weather Intelligence'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Where to next?'), findsOneWidget);
    expect(find.text('Best right now'), findsOneWidget);
  });

  testWidgets('Search and filter chips filter Explore destination results',
      (tester) async {
    final state = await authenticatedState();
    await tester.pumpWidget(SmartTripApp(initialAppState: state, skipSplash: true));
    await tester.pumpAndSettle();

    expect(find.text('Manali'), findsWidgets);

    await tester.tap(find.text('Beaches'));
    await tester.pumpAndSettle();

    expect(find.text('Goa'), findsWidgets);
    expect(find.text('Andaman'), findsWidgets);
    expect(find.text('Manali'), findsNothing);

    await tester.enterText(find.byKey(const Key('explore_search_field')), 'Andaman');
    await tester.pumpAndSettle();

    expect(find.text('Andaman'), findsWidgets);
    expect(find.text('Goa'), findsNothing);
  });

  testWidgets('Bookmarking a destination updates the Saved tab',
      (tester) async {
    final state = await authenticatedState();
    await tester.pumpWidget(SmartTripApp(initialAppState: state, skipSplash: true));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('explore_search_field')), 'Andaman');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Andaman').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('detail_save_button')));
    await tester.pumpAndSettle();
    expect(state.isSaved('andaman'), isTrue);

    await tester.tap(find.byKey(const Key('detail_back_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('Saved Places'), findsOneWidget);
    expect(find.text('Andaman'), findsOneWidget);
  });

  testWidgets('Adding and swapping destinations in Compare updates view',
      (tester) async {
    final state = await authenticatedState();
    await tester.pumpWidget(SmartTripApp(initialAppState: state, skipSplash: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();

    expect(find.text('Compare destinations'), findsOneWidget);
    expect(find.text('Manali'), findsWidgets);
    expect(find.text('Udaipur'), findsWidgets);

    await tester.tap(find.text('Swap'));
    await tester.pumpAndSettle();
    expect(state.compareIds.first, 'udaipur');
    expect(state.compareIds[1], 'manali');

    await tester.tap(find.byKey(const Key('compare_add_place_button')));
    await tester.pumpAndSettle();
    expect(state.compareIds.length, 3);
    expect(find.text('Remove 3rd'), findsOneWidget);
  });

  testWidgets('Sending a message in AI Planner appends user and assistant replies',
      (tester) async {
    final state = await authenticatedState();
    await tester.pumpWidget(SmartTripApp(initialAppState: state, skipSplash: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('AI Planner'));
    await tester.pumpAndSettle();

    final beforeCount = state.chatMessages.length;
    await tester.enterText(
      find.byKey(const Key('ai_chat_input')),
      '5-day Rajasthan weather-safe plan',
    );
    await tester.tap(find.byKey(const Key('ai_chat_send')));
    await tester.pumpAndSettle();

    expect(state.chatMessages.length, beforeCount + 2);
    expect(
      state.chatMessages[beforeCount].text,
      '5-day Rajasthan weather-safe plan',
    );
    expect(
      find.textContaining('For a weather-safe Rajasthan circuit'),
      findsOneWidget,
    );
  });

  testWidgets('Temperature unit toggle updates displayed values cleanly',
      (tester) async {
    final state = await authenticatedState();
    await tester.pumpWidget(SmartTripApp(initialAppState: state, skipSplash: true));
    await tester.pumpAndSettle();

    expect(find.textContaining('22°C'), findsWidgets);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('unit_fahrenheit')));
    await tester.pumpAndSettle();
    expect(state.useFahrenheit, isTrue);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    expect(find.textContaining('72°F'), findsWidgets);
    expect(find.textContaining('22°C'), findsNothing);
  });

  test('AppState seasonal score and itinerary builder behave accurately',
      () async {
    final state = AppState();
    final manali = state.destinationById('manali');
    expect(manali.scoreForMonth('Oct'), 92);
    expect(manali.scoreForMonth('Jul'), 82);

    state.setBuilderDestination('jaipur');
    state.setBuilderMonth('Nov');
    state.setBuilderDays(3);
    await state.generateItinerary();

    expect(state.generatedItinerary, isNotNull);
    expect(state.generatedItinerary!.days.length, 3);
    expect(state.generatedItinerary!.destinationName, 'Jaipur');
  });

  test('Signed-in user syncs bookmarks, trips, and preferences to Firestore service',
      () async {
    final firestore = MockFirestoreService();
    final state = AppState(
      authService: _TestUidAuthService(),
      firestoreService: firestore,
    );

    final ok = await state.login(email: 'aditi@smarttrip.in', password: 'secret');
    expect(ok, isTrue);
    expect(state.userUid, 'uid_test_123');

    state.toggleSaved('goa');
    state.toggleTemperatureUnit(true);
    state.addTrip(
      destination: state.destinationById('jaipur'),
      month: 'Oct',
      daysCount: 3,
      note: 'Amber Fort sunrise',
    );
    await Future<void>.delayed(Duration.zero);

    final stored = await firestore.fetchUserData('uid_test_123');
    expect(stored, isNotNull);
    expect(stored!.savedDestinationIds, contains('goa'));
    expect(stored.preferences?.useFahrenheit, isTrue);
    expect(stored.plannedTrips?.first.destinationId, 'jaipur');
    expect(stored.plannedTrips?.first.note, 'Amber Fort sunrise');
  });

  testWidgets('Profile logout confirmation returns to login and bell opens advisories',
      (tester) async {
    final state = await authenticatedState();
    await tester.pumpWidget(SmartTripApp(initialAppState: state, skipSplash: true));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('explore_bell_button')));
    await tester.pumpAndSettle();
    expect(find.text('Travel advisories'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('profile_logout_button')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('profile_logout_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('confirm_logout_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_logout_button')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Compact 360x740 viewport renders all main tabs without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final state = await authenticatedState();
    await tester.pumpWidget(SmartTripApp(initialAppState: state, skipSplash: true));
    await tester.pumpAndSettle();

    for (final tab in ['Compare', 'AI Planner', 'Saved', 'Profile', 'Explore']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    expect(find.text('Where to next?'), findsOneWidget);
  });

  test('MockFirestoreService loads remote weather scores into AppState',
      () async {
    const sampleMonths = [
      RemoteMonthlyWeather(
        month: 1,
        monthName: 'Jan',
        avgTempC: 13.6,
        minTempC: 7.5,
        maxTempC: 20.0,
        avgRainfallMm: 31.5,
        rainyDaysRatio: 8.4,
        avgWindKmh: 9.2,
        tempSpreadC: 12.5,
        suitabilityScore: 77.0,
        label: 'Good',
      ),
      RemoteMonthlyWeather(
        month: 5,
        monthName: 'May',
        avgTempC: 32.5,
        minTempC: 26.0,
        maxTempC: 39.2,
        avgRainfallMm: 19.0,
        rainyDaysRatio: 9.0,
        avgWindKmh: 14.5,
        tempSpreadC: 13.2,
        suitabilityScore: 44.9,
        label: 'Extreme Heat',
      ),
      RemoteMonthlyWeather(
        month: 11,
        monthName: 'Nov',
        avgTempC: 20.7,
        minTempC: 14.2,
        maxTempC: 27.4,
        avgRainfallMm: 0.5,
        rainyDaysRatio: 0.7,
        avgWindKmh: 7.1,
        tempSpreadC: 13.2,
        suitabilityScore: 91.5,
        label: 'Ideal',
      ),
    ];

    final firestore = MockFirestoreService(
      destinations: const [
        FirestoreWeatherProfile(
          id: 'jaipur',
          districtId: 'rajasthan-jaipur',
          name: 'Jaipur',
          state: 'Rajasthan',
          district: 'Jaipur',
          terrainType: 'plains',
          latitude: 27.156,
          longitude: 75.5994,
          bestMonth: 'Nov',
          bestScore: 91.5,
          avgTempC: 20.7,
          rainRisk: 'Low',
          monthlyScores: sampleMonths,
        ),
      ],
      districts: const [
        FirestoreWeatherProfile(
          id: 'madhya-pradesh-bhopal',
          districtId: 'madhya-pradesh-bhopal',
          name: 'Bhopal',
          state: 'Madhya Pradesh',
          district: 'Bhopal',
          terrainType: 'plateau',
          latitude: 23.4966,
          longitude: 77.4057,
          bestMonth: 'Nov',
          bestScore: 89.1,
          avgTempC: 21.7,
          rainRisk: 'Low',
          monthlyScores: sampleMonths,
        ),
      ],
    );

    final state = AppState(
      authService: MockAuthService(),
      firestoreService: firestore,
    );

    await state.loadRemoteDestinations();

    expect(state.hasLoadedRemoteDestinations, isTrue);
    final jaipur = state.destinationById('jaipur');
    expect(jaipur.bestMonth, 'Nov');
    expect(jaipur.baseScore, 92);
    expect(jaipur.scoreForMonth('Nov'), 92);
    expect(jaipur.scoreForMonth('May'), 45);
    expect(jaipur.tempForMonth('May'), 33);
    expect(jaipur.categories, contains('Heritage'));
    expect(jaipur.scene, ArtworkScene.pinkFort);

    state.setSearchQuery('Bhopal');
    await state.searchDistrictsNow('Bhopal');
    expect(
      state.filteredDestinations.any((d) => d.name == 'Bhopal'),
      isTrue,
    );
    final bhopal = state.destinationById('district_madhya-pradesh-bhopal');
    expect(bhopal.state, 'Madhya Pradesh');
    expect(bhopal.scoreForMonth('Nov'), 92);
  });

  testWidgets(
      'AI Planner grounded MockAiService powers Chat and Build Itinerary save flow',
      (tester) async {
    final capturingAi = _CapturingMockAiService();
    final state = AppState(
      authService: MockAuthService(),
      firestoreService: MockFirestoreService(),
      aiService: capturingAi,
    );
    await state.continueAsGuest();
    state.setSelectedMonth('Nov');
    state.toggleTemperatureUnit(true);

    await tester.pumpWidget(
      SmartTripApp(initialAppState: state, skipSplash: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('AI Planner'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Best hill station in October under ₹15k'));
    await tester.pumpAndSettle();

    expect(capturingAi.lastContext, isNotNull);
    expect(capturingAi.lastContext!.selectedMonth, 'Nov');
    expect(capturingAi.lastContext!.useFahrenheit, isTrue);
    expect(
      capturingAi.lastContext!.destinations.any((d) => d.id == 'manali'),
      isTrue,
    );
    expect(
      find.textContaining('Manali (₹12,500) and Munnar (₹11,000)'),
      findsOneWidget,
    );

    await tester.tap(find.text('Build Itinerary'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('generate_itinerary_button')),
    );
    await tester.tap(find.byKey(const Key('generate_itinerary_button')));
    await tester.pumpAndSettle();

    expect(state.generatedItinerary, isNotNull);
    expect(state.generatedItinerary!.destinationName, 'Manali');
    expect(state.generatedItinerary!.days.length, 4);

    await tester.scrollUntilVisible(
      find.text('Save this itinerary'),
      150,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(find.textContaining('Day '), findsWidgets);
    final tripsBefore = state.plannedTrips.length;
    await tester.tap(find.text('Save this itinerary'));
    await tester.pumpAndSettle();

    expect(state.plannedTrips.length, tripsBefore + 1);
  });

  testWidgets('MockPlacePhotoService attaches imageUrl cleanly with fallback',
      (tester) async {
    final firestore = MockFirestoreService(
      districts: const [
        FirestoreWeatherProfile(
          id: 'madhya-pradesh-bhopal',
          districtId: 'madhya-pradesh-bhopal',
          name: 'Bhopal',
          state: 'Madhya Pradesh',
          district: 'Bhopal',
          terrainType: 'plateau',
          latitude: 23.4966,
          longitude: 77.4057,
          bestMonth: 'Nov',
          bestScore: 89.1,
          avgTempC: 21.7,
          rainRisk: 'Low',
          monthlyScores: [
            RemoteMonthlyWeather(
              month: 11,
              monthName: 'Nov',
              avgTempC: 21.7,
              minTempC: 15.0,
              maxTempC: 28.0,
              avgRainfallMm: 2.7,
              rainyDaysRatio: 2.0,
              avgWindKmh: 6.0,
              tempSpreadC: 13.0,
              suitabilityScore: 89.1,
              label: 'Ideal',
            ),
          ],
        ),
      ],
    );
    final photoService = MockPlacePhotoService(
      photosByPlace: {
        'manali': 'https://example.com/manali.jpg',
        'bhopal': 'https://example.com/bhopal.jpg',
      },
    );
    final state = AppState(
      authService: MockAuthService(),
      firestoreService: firestore,
      placePhotoService: photoService,
    );
    addTearDown(state.dispose);
    await state.continueAsGuest();
    await state.loadDestinationPhotos();

    expect(
      state.destinationById('manali').imageUrl,
      'https://example.com/manali.jpg',
    );
    expect(state.destinationById('jaipur').imageUrl, isNull);

    state.setSearchQuery('Bhopal');
    await state.searchDistrictsNow('Bhopal');
    await tester.pump(const Duration(milliseconds: 250));

    final bhopal = state.destinationById('district_madhya-pradesh-bhopal');
    expect(bhopal.imageUrl, 'https://example.com/bhopal.jpg');

    await tester.pumpWidget(
      SmartTripApp(initialAppState: state, skipSplash: true),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DestinationArtwork), findsWidgets);
    expect(find.text('Bhopal'), findsWidgets);
  });

  testWidgets(
      'AI Chat never shows Gemini badge on fallback and supports retry to liveGemini',
      (tester) async {
    final switchableAi = _SwitchableAiService();
    final state = AppState(
      authService: MockAuthService(),
      firestoreService: MockFirestoreService(),
      aiService: switchableAi,
    );
    await state.continueAsGuest();

    await tester.pumpWidget(
      SmartTripApp(initialAppState: state, skipSplash: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('AI Planner'));
    await tester.pumpAndSettle();

    expect(find.text('Demo'), findsOneWidget);
    expect(find.text('Gemini'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('ai_chat_input')),
      'trip under 6k',
    );
    await tester.tap(find.byKey(const Key('ai_chat_send')));
    await tester.pumpAndSettle();

    expect(find.text('Fallback'), findsOneWidget);
    expect(find.text('Gemini'), findsNothing);
    expect(find.textContaining('Gemini unavailable on test retry #1'), findsOneWidget);

    switchableAi.failNext = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Gemini'), findsOneWidget);
    expect(find.textContaining('Live Gemini verified recommendation'), findsOneWidget);
  });

  test('Build Itinerary produces distinct location-accurate plans for Andaman and Jaipur',
      () async {
    final state = AppState();

    state.setBuilderDestination('andaman');
    state.setBuilderMonth('Oct');
    state.setBuilderDays(4);
    state.setBuilderBudget(15000);
    state.setBuilderStyle('Couple');
    await state.generateItinerary();

    final andamanPlan = state.generatedItinerary!;
    final andamanText =
        andamanPlan.days.map((d) => '${d.title} ${d.activity}').join(' ');
    expect(andamanPlan.source, AiResponseSource.fallback);
    expect(andamanText, contains('Port Blair'));
    expect(andamanText, contains('Radhanagar'));
    expect(andamanText, isNot(contains('along the ridge')));

    state.setBuilderDestination('jaipur');
    await state.generateItinerary();

    final jaipurPlan = state.generatedItinerary!;
    final jaipurText =
        jaipurPlan.days.map((d) => '${d.title} ${d.activity}').join(' ');
    expect(jaipurText, contains('Hawa Mahal'));
    expect(jaipurText, contains('Amber Fort'));
    expect(jaipurText, isNot(equals(andamanText)));
  });

  test('Explore and Compare month selection stays synchronized', () {
    final state = AppState();
    state.setSelectedMonth('Nov');
    expect(state.selectedMonth, 'Nov');
    expect(state.compareMonth, 'Nov');

    state.setCompareMonth('Feb');
    expect(state.compareMonth, 'Feb');
    expect(state.selectedMonth, 'Feb');

    final andaman = state.destinationById('andaman');
    expect(
      andaman.scoreForMonth(state.selectedMonth),
      andaman.scoreForMonth(state.compareMonth),
    );
    expect(
      andaman.tempForMonth(state.selectedMonth),
      andaman.tempForMonth(state.compareMonth),
    );
  });

  test('CustomImageApiService handles unconfigured URL fast and parses batch responses',
      () async {
    SharedPreferences.setMockInitialValues({});
    final unconfigured = CustomImageApiService(
      baseUrl: '',
      allowEmulatorFallback: false,
    );
    final emptyResult = await unconfigured.fetchBatchPhotos([
      const PhotoBatchTarget(id: 'manali', place: 'Manali', state: 'Himachal Pradesh'),
    ]);
    expect(emptyResult, isEmpty);
    expect(unconfigured.lastError, isNotNull);

    final mockHttp = MockClient((request) async {
      expect(request.url.path, '/api/photos/batch');
      return http.Response(
        jsonEncode({
          'results': [
            {
              'place': 'Manali',
              'state': 'Himachal Pradesh',
              'imageUrl': 'https://example.com/manali_live.jpg',
              'source': 'cache',
            },
          ],
        }),
        200,
      );
    });
    final configured = CustomImageApiService(
      baseUrl: 'https://images.example.com',
      client: mockHttp,
    );
    final resolved = await configured.fetchBatchPhotos([
      const PhotoBatchTarget(id: 'manali', place: 'Manali', state: 'Himachal Pradesh'),
    ]);
    expect(resolved['manali'], 'https://example.com/manali_live.jpg');
    expect(configured.lastError, isNull);
  });

  testWidgets(
      'Mic button streams interim speech transcript and shows feedback when denied',
      (tester) async {
    final originalPlatform = SpeechToTextPlatform.instance;
    final fakeSpeech = _FakeSpeechPlatform()
      ..shouldInitialize = false
      ..permissionGranted = false;
    SpeechToTextPlatform.instance = fakeSpeech;
    addTearDown(() {
      SpeechToTextPlatform.instance = originalPlatform;
    });

    final deniedState = await authenticatedState();
    await tester.pumpWidget(
      SmartTripApp(initialAppState: deniedState, skipSplash: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('AI Planner'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ai_chat_mic')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Microphone permission denied'),
      findsWidgets,
    );

    fakeSpeech.shouldInitialize = true;
    fakeSpeech.permissionGranted = true;
    await tester.tap(find.byKey(const Key('ai_chat_mic')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakeSpeech.startedListening, isTrue);
    expect(find.textContaining('Listening…'), findsWidgets);
    expect(find.text('Best beaches in Feb'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ai_chat_mic')));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  test('Weather-aware image loading swaps URLs by month and resolves /media paths',
      () async {
    SharedPreferences.setMockInitialValues({});
    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/photo') {
        final month = request.url.queryParameters['month'] ?? '';
        final path = month == 'Jan'
            ? '/media/places/manali_snow.jpg'
            : '/media/places/manali_rain.jpg';
        return http.Response(
          jsonEncode({
            'place': 'Manali',
            'state': 'Himachal Pradesh',
            'weather': month == 'Jan' ? 'snow' : 'rain',
            'imageUrl': path,
            'source': 'local-place',
          }),
          200,
        );
      }
      final items = request.url.queryParameters['items'] ?? '';
      final isSnow = items.contains('|snow|Jan');
      final isRain = items.contains('|rain|Jul');
      return http.Response(
        jsonEncode({
          'results': [
            {
              'place': 'Manali',
              'state': 'Himachal Pradesh',
              'imageUrl': isSnow
                  ? '/media/places/manali_snow.jpg'
                  : isRain
                      ? '/media/places/manali_rain.jpg'
                      : '/media/places/manali.jpg',
              'source': 'local-place',
            },
          ],
        }),
        200,
      );
    });

    final service = CustomImageApiService(
      baseUrl: 'https://images.example.com',
      client: mockHttp,
    );
    final janUrl = await service.fetchPhotoUrl(
      'Manali',
      stateName: 'Himachal Pradesh',
      month: 'Jan',
    );
    final julUrl = await service.fetchPhotoUrl(
      'Manali',
      stateName: 'Himachal Pradesh',
      month: 'Jul',
    );
    expect(janUrl, 'https://images.example.com/media/places/manali_snow.jpg');
    expect(julUrl, 'https://images.example.com/media/places/manali_rain.jpg');

    final state = AppState(placePhotoService: service);
    state.setSelectedMonth('Jan');
    await state.loadDestinationPhotos(month: 'Jan');
    expect(
      state.destinationById('manali').imageUrlForMonth('Jan'),
      'https://images.example.com/media/places/manali_snow.jpg',
    );

    state.setSelectedMonth('Jul');
    await state.loadDestinationPhotos(month: 'Jul');
    expect(
      state.destinationById('manali').imageUrlForMonth('Jul'),
      'https://images.example.com/media/places/manali_rain.jpg',
    );
  });

  testWidgets(
      'Destination.imageUrlForMonth swaps Jan/Jul and DestinationArtwork falls back offline',
      (tester) async {
    final manali = AppState()
        .destinationById('manali')
        .withImageUrl('https://images.example.com/media/places/manali.jpg')
        .withWeatherImageUrl(
          'snow',
          'https://images.example.com/media/places/manali_snow.jpg',
        )
        .withWeatherImageUrl(
          'rain',
          'https://images.example.com/media/places/manali_rain.jpg',
        );

    expect(manali.weatherBucketForMonth('Jan'), 'snow');
    expect(manali.weatherBucketForMonth('Jul'), 'rain');
    expect(manali.weatherBucketForMonth('Oct'), 'clear');
    expect(
      manali.imageUrlForMonth('Jan'),
      'https://images.example.com/media/places/manali_snow.jpg',
    );
    expect(
      manali.imageUrlForMonth('Jul'),
      'https://images.example.com/media/places/manali_rain.jpg',
    );
    expect(
      manali.imageUrlForMonth('Oct'),
      'https://images.example.com/media/places/manali.jpg',
    );

    expect(
      CustomImageApiService.envBaseUrl,
      'https://smarttrip-india-image-api.onrender.com',
    );

    final offlineState = AppState(
      authService: MockAuthService(),
      firestoreService: MockFirestoreService(),
      placePhotoService: CustomImageApiService(
        baseUrl: CustomImageApiService.placeholderBaseUrl,
        allowEmulatorFallback: false,
      ),
    );
    await offlineState.continueAsGuest();
    await offlineState.loadDestinationPhotos();

    expect(offlineState.hasPhotoLoadError, isTrue);
    expect(offlineState.destinationById('manali').imageUrlForMonth('Jan'), isNull);

    await tester.pumpWidget(
      SmartTripApp(initialAppState: offlineState, skipSplash: true),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DestinationArtwork), findsWidgets);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.textContaining('Offline art'), findsWidgets);
  });

  test('GeminiAiService.classifyError distinguishes attestation, quota, and network errors',
      () {
    expect(
      GeminiAiService.classifyError(
        Exception('PlayCore IntegrityService UNRECOGNIZED_VERSION'),
      ),
      contains('Play Integrity attestation rejected'),
    );
    expect(
      GeminiAiService.classifyError(
        Exception('FirebaseAppCheck token rejected'),
      ),
      contains('Firebase App Check rejected request'),
    );
    expect(
      GeminiAiService.classifyError(Exception('HTTP 429 quota exceeded')),
      contains('quota exceeded'),
    );
    expect(
      GeminiAiService.classifyError(Exception('SocketException: host lookup')),
      contains('Network unavailable'),
    );
  });

  testWidgets(
      'Manali Oct temperature stays consistent across AI Chat, cards, and Build Itinerary',
      (tester) async {
    final remoteKulluMonths = [
      const RemoteMonthlyWeather(
        month: 10,
        monthName: 'Oct',
        avgTempC: 2.0,
        minTempC: -3.0,
        maxTempC: 7.0,
        avgRainfallMm: 22.0,
        rainyDaysRatio: 5.0,
        avgWindKmh: 8.0,
        tempSpreadC: 10.0,
        suitabilityScore: 49.0,
        label: 'Chilly',
      ),
      const RemoteMonthlyWeather(
        month: 11,
        monthName: 'Nov',
        avgTempC: -2.0,
        minTempC: -7.0,
        maxTempC: 3.0,
        avgRainfallMm: 18.0,
        rainyDaysRatio: 4.0,
        avgWindKmh: 7.0,
        tempSpreadC: 10.0,
        suitabilityScore: 52.0,
        label: 'Cold',
      ),
    ];

    final firestore = MockFirestoreService(
      destinations: [
        FirestoreWeatherProfile(
          id: 'manali',
          districtId: 'himachal-pradesh-kullu',
          name: 'Manali',
          state: 'Himachal Pradesh',
          district: 'Kullu',
          terrainType: 'mountain',
          latitude: 32.24,
          longitude: 77.19,
          bestMonth: 'Nov',
          bestScore: 51.9,
          avgTempC: -2.0,
          rainRisk: 'Low',
          monthlyScores: remoteKulluMonths,
        ),
      ],
    );

    var retryPrepCalls = 0;
    final state = AppState(
      authService: MockAuthService(),
      firestoreService: firestore,
      aiService: const MockAiService(),
      onPrepareAiRetry: () async {
        retryPrepCalls++;
      },
    );
    await state.continueAsGuest();
    await state.loadRemoteDestinations();

    await tester.pumpWidget(
      SmartTripApp(initialAppState: state, skipSplash: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('AI Planner'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Best hill station in October under ₹15k'));
    await tester.pumpAndSettle();

    expect(find.textContaining('2°C, 49/100'), findsOneWidget);
    expect(find.textContaining('22°C'), findsNothing);
    expect(find.textContaining('49/100'), findsWidgets);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(retryPrepCalls, 1);

    await state.retryItinerary();
    expect(retryPrepCalls, 2);
    final manaliPlan = state.generatedItinerary!;
    expect(
      manaliPlan.days.first.activity,
      contains('~2°C'),
    );
  });
}
