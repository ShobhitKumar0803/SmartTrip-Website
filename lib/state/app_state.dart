import 'dart:async';

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/chat_message.dart';
import '../models/destination.dart';
import '../models/trip_plan.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/place_photo_service.dart';

class AppState extends ChangeNotifier {
  final AuthService _authService;
  final FirestoreService _firestoreService;
  final AiService _aiService;
  final PlacePhotoService _placePhotoService;
  final Future<void> Function()? onPrepareAiRetry;

  AppState({
    AuthService? authService,
    FirestoreService? firestoreService,
    AiService? aiService,
    PlacePhotoService? placePhotoService,
    this.onPrepareAiRetry,
  })  : _authService = authService ?? MockAuthService(),
        _firestoreService = firestoreService ?? MockFirestoreService(),
        _aiService = aiService ?? MockAiService(),
        _placePhotoService = placePhotoService ?? MockPlacePhotoService();

  final List<Destination> _destinations = List.of(MockData.destinations);
  final Map<String, Destination> _remoteDistrictCache = {};
  List<Destination> _searchedDistricts = [];
  Timer? _searchDebounce;
  bool _hasLoadedRemoteDestinations = false;
  bool _isLoadingRemoteDestinations = false;
  bool _isLoadingPhotos = false;

  bool _hasCompletedOnboarding = false;
  bool _isAuthenticated = false;
  bool _isGuest = false;
  bool _isAuthLoading = false;
  String? _userUid;
  String? _authErrorMessage;
  String? _syncErrorMessage;
  String _userName = 'Aditi Sharma';
  String _userEmail = 'aditi.sharma@smarttrip.in';

  int _currentTabIndex = 0;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String? _selectedMonth;

  final Set<String> _savedDestinationIds = {'manali', 'udaipur'};
  final List<TripPlan> _plannedTrips = List.of(MockData.initialTrips);

  final List<String> _compareIds = ['manali', 'udaipur'];
  String _compareMonth = 'Oct';

  final List<ChatMessage> _chatMessages = List.of(MockData.initialMessages);
  int _plannerModeIndex = 0;
  String _builderDestinationId = 'manali';
  String _builderMonth = 'Oct';
  int _builderDays = 4;
  double _builderBudget = 15000;
  String _builderStyle = 'Couple';
  TripPlan? _generatedItinerary;
  bool _isAiChatLoading = false;
  bool _isItineraryLoading = false;
  String? _lastChatQuery;
  String? _lastChatError;
  String? _lastItineraryError;
  String? _photoLoadError;

  final Set<String> _travelPreferences = {'Mountains', 'Heritage', 'Weekend'};
  bool _useFahrenheit = false;
  bool _weatherAlertsEnabled = true;
  bool _advisoryNotificationsEnabled = true;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get hasLoadedRemoteDestinations => _hasLoadedRemoteDestinations;
  bool get isAuthenticated => _isAuthenticated;
  bool get isGuest => _isGuest;
  bool get isAuthLoading => _isAuthLoading;
  String? get userUid => _userUid;
  String? get authErrorMessage => _authErrorMessage;
  String? get syncErrorMessage => _syncErrorMessage;
  String get userName => _userName;
  String get userEmail => _userEmail;

  int get currentTabIndex => _currentTabIndex;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String? get selectedMonth => _selectedMonth;

  Set<String> get savedDestinationIds => Set.unmodifiable(_savedDestinationIds);
  List<TripPlan> get plannedTrips => List.unmodifiable(_plannedTrips);

  List<String> get compareIds => List.unmodifiable(_compareIds);
  String get compareMonth => _compareMonth;

  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);
  int get plannerModeIndex => _plannerModeIndex;
  String get builderDestinationId => _builderDestinationId;
  String get builderMonth => _builderMonth;
  int get builderDays => _builderDays;
  double get builderBudget => _builderBudget;
  String get builderStyle => _builderStyle;
  TripPlan? get generatedItinerary => _generatedItinerary;
  bool get isAiChatLoading => _isAiChatLoading;
  bool get isItineraryLoading => _isItineraryLoading;
  bool get isUsingLiveAi => _aiService is GeminiAiService;
  String? get lastChatError => _lastChatError;
  String? get lastItineraryError => _lastItineraryError;
  String? get photoLoadError => _photoLoadError;
  bool get hasPhotoLoadError => _photoLoadError != null;
  bool get canRetryLastChat =>
      _lastChatQuery != null && _lastChatQuery!.trim().isNotEmpty;

  Set<String> get travelPreferences => Set.unmodifiable(_travelPreferences);
  bool get useFahrenheit => _useFahrenheit;
  bool get weatherAlertsEnabled => _weatherAlertsEnabled;
  bool get advisoryNotificationsEnabled => _advisoryNotificationsEnabled;

  List<Destination> get allDestinations => List.unmodifiable(_destinations);

  List<Destination> get pickerDestinations {
    final coreIds = _destinations.map((d) => d.id).toSet();
    return List.unmodifiable([
      ..._destinations,
      ..._remoteDistrictCache.values.where((d) => !coreIds.contains(d.id)),
    ]);
  }

  Destination destinationById(String id) {
    for (final destination in _destinations) {
      if (destination.id == id) {
        return destination;
      }
    }
    final cached = _remoteDistrictCache[id];
    if (cached != null) {
      return cached;
    }
    return _destinations.first;
  }

  List<Destination> get filteredDestinations {
    final query = _searchQuery.trim().toLowerCase();
    final combined = <Destination>[..._destinations];
    if (query.isNotEmpty && _searchedDistricts.isNotEmpty) {
      final coreNames = _destinations.map((d) => d.name.toLowerCase()).toSet();
      for (final district in _searchedDistricts) {
        if (!coreNames.contains(district.name.toLowerCase())) {
          combined.add(district);
        }
      }
    }

    return combined.where((destination) {
      final matchesCategory = _selectedCategory == 'All' ||
          destination.categories.contains(_selectedCategory);
      if (!matchesCategory) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return destination.name.toLowerCase().contains(query) ||
          destination.state.toLowerCase().contains(query) ||
          destination.bestMonth.toLowerCase().contains(query) ||
          destination.topEvent.toLowerCase().contains(query) ||
          destination.categories.any((c) => c.toLowerCase().contains(query));
    }).toList();
  }

  List<Destination> get bestNowDestinations {
    final list = List.of(filteredDestinations);
    list.sort(
      (a, b) => b.scoreForMonth(_selectedMonth).compareTo(
            a.scoreForMonth(_selectedMonth),
          ),
    );
    return list;
  }

  List<Destination> get trendingDestinations {
    final list = List.of(filteredDestinations);
    list.sort(
      (a, b) => b.breakdown.eventActivity.compareTo(a.breakdown.eventActivity),
    );
    return list;
  }

  List<Destination> get savedDestinations {
    final coreIds = _destinations.map((d) => d.id).toSet();
    final saved = <Destination>[
      ..._destinations.where((d) => _savedDestinationIds.contains(d.id)),
    ];
    for (final entry in _remoteDistrictCache.entries) {
      if (!coreIds.contains(entry.key) &&
          _savedDestinationIds.contains(entry.key)) {
        saved.add(entry.value);
      }
    }
    return saved;
  }

  List<Destination> get compareDestinations {
    return _compareIds.map(destinationById).toList();
  }

  Destination get recommendedCompareDestination {
    final list = compareDestinations;
    var best = list.first;
    for (final candidate in list) {
      if (candidate.scoreForMonth(_compareMonth) >
          best.scoreForMonth(_compareMonth)) {
        best = candidate;
      }
    }
    return best;
  }

  List<TravelAdvisory> get visibleAdvisories {
    return MockData.advisories.where((advisory) {
      if (advisory.isWeatherType) {
        return _weatherAlertsEnabled;
      }
      return _advisoryNotificationsEnabled;
    }).toList();
  }

  bool isSaved(String id) => _savedDestinationIds.contains(id);

  String formatTemp(int tempC) {
    if (!_useFahrenheit) {
      return '$tempC°C';
    }
    final tempF = (tempC * 9 / 5 + 32).round();
    return '$tempF°F';
  }

  String formatShortTemp(int tempC) {
    if (!_useFahrenheit) {
      return '$tempC°';
    }
    final tempF = (tempC * 9 / 5 + 32).round();
    return '$tempF°';
  }

  String formatBudget(int inr) {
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

  UserPreferencesSnapshot _currentPreferencesSnapshot() {
    return UserPreferencesSnapshot(
      travelPreferences: Set.of(_travelPreferences),
      useFahrenheit: _useFahrenheit,
      weatherAlertsEnabled: _weatherAlertsEnabled,
      advisoryNotificationsEnabled: _advisoryNotificationsEnabled,
    );
  }

  void clearAuthError() {
    _authErrorMessage = null;
  }

  void clearSyncError() {
    _syncErrorMessage = null;
  }

  Future<void> loadRemoteDestinations() async {
    if (_isLoadingRemoteDestinations) {
      return;
    }
    _isLoadingRemoteDestinations = true;
    try {
      final profiles = await _firestoreService.fetchDestinations();
      if (profiles.isEmpty) {
        return;
      }
      final byId = <String, FirestoreWeatherProfile>{
        for (final profile in profiles) profile.id: profile,
      };
      var updatedAny = false;
      for (var i = 0; i < _destinations.length; i++) {
        final match = byId[_destinations[i].id];
        if (match != null) {
          _destinations[i] = _destinations[i].mergeRemoteWeather(match);
          updatedAny = true;
        }
      }
      if (updatedAny) {
        _hasLoadedRemoteDestinations = true;
        notifyListeners();
      }
      unawaited(loadDestinationPhotos());
    } catch (_) {
    } finally {
      _isLoadingRemoteDestinations = false;
    }
  }

  Future<void> loadDestinationPhotos({String? month}) async {
    final activeMonth = month ?? _selectedMonth;
    if (_isLoadingPhotos && activeMonth == null) {
      return;
    }
    bool needsPhoto(Destination d) {
      if (activeMonth == null || activeMonth.isEmpty) {
        return d.imageUrl == null || d.imageUrl!.isEmpty;
      }
      final bucket = d.weatherBucketForMonth(activeMonth);
      return !d.weatherImageUrls.containsKey(bucket) &&
          !d.weatherImageUrls.containsKey(activeMonth);
    }

    PhotoBatchTarget toTarget(Destination d) {
      final bucket = activeMonth == null || activeMonth.isEmpty
          ? null
          : d.weatherBucketForMonth(activeMonth);
      return PhotoBatchTarget(
        id: d.id,
        place: d.name,
        state: d.state,
        weather: bucket,
        month: activeMonth,
      );
    }

    final pendingCore = _destinations.where(needsPhoto).map(toTarget);
    final pendingRemote =
        _remoteDistrictCache.values.where(needsPhoto).map(toTarget);
    final pending = [...pendingCore, ...pendingRemote];
    if (pending.isEmpty) {
      _photoLoadError = null;
      return;
    }
    _isLoadingPhotos = true;
    try {
      final urls = await _placePhotoService.fetchBatchPhotos(pending);
      var updated = false;
      for (var i = 0; i < _destinations.length; i++) {
        final d = _destinations[i];
        final url = urls[d.id];
        if (url != null && url.isNotEmpty) {
          if (activeMonth != null && activeMonth.isNotEmpty) {
            final bucket = d.weatherBucketForMonth(activeMonth);
            final next = d.withWeatherImageUrl(bucket, url);
            if (!identical(next, d)) {
              _destinations[i] = next;
              updated = true;
            }
          } else if (d.imageUrl != url) {
            _destinations[i] = d.withImageUrl(url);
            updated = true;
          }
        }
      }
      for (final entry in urls.entries) {
        final cached = _remoteDistrictCache[entry.key];
        if (cached != null && entry.value.isNotEmpty) {
          if (activeMonth != null && activeMonth.isNotEmpty) {
            final bucket = cached.weatherBucketForMonth(activeMonth);
            final next = cached.withWeatherImageUrl(bucket, entry.value);
            if (!identical(next, cached)) {
              _remoteDistrictCache[entry.key] = next;
              updated = true;
            }
          } else if (cached.imageUrl != entry.value) {
            _remoteDistrictCache[entry.key] = cached.withImageUrl(entry.value);
            updated = true;
          }
        }
      }
      final serviceError = _placePhotoService.lastError;
      final nextError = urls.isEmpty ? serviceError : null;
      if (nextError != _photoLoadError) {
        _photoLoadError = nextError;
        updated = true;
      }
      if (updated) {
        notifyListeners();
      }
    } catch (e) {
      debugPrint('AppState.loadDestinationPhotos error: $e');
      _photoLoadError = 'Unable to reach photo service.';
      notifyListeners();
    } finally {
      _isLoadingPhotos = false;
    }
  }

  Future<void> retryLoadPhotos() async {
    _photoLoadError = null;
    _placePhotoService.resetConnectionState();
    notifyListeners();
    await loadDestinationPhotos(month: _selectedMonth);
  }

  Future<void> _loadDistrictPhotos(List<Destination> districts) async {
    final activeMonth = _selectedMonth;
    final pending = districts
        .where((d) => d.imageUrlForMonth(activeMonth) == null)
        .map(
          (d) => PhotoBatchTarget(
            id: d.id,
            place: d.name,
            state: d.state,
            weather: activeMonth == null
                ? null
                : d.weatherBucketForMonth(activeMonth),
            month: activeMonth,
          ),
        )
        .toList();
    if (pending.isEmpty) {
      return;
    }
    try {
      final urls = await _placePhotoService.fetchBatchPhotos(pending);
      if (urls.isEmpty) {
        return;
      }
      var updated = false;
      for (var i = 0; i < _searchedDistricts.length; i++) {
        final d = _searchedDistricts[i];
        final url = urls[d.id];
        if (url != null && url.isNotEmpty) {
          final next = activeMonth != null
              ? d.withWeatherImageUrl(d.weatherBucketForMonth(activeMonth), url)
              : d.withImageUrl(url);
          _searchedDistricts[i] = next;
          _remoteDistrictCache[next.id] = next;
          updated = true;
        }
      }
      for (final entry in urls.entries) {
        final cached = _remoteDistrictCache[entry.key];
        if (cached != null && entry.value.isNotEmpty) {
          _remoteDistrictCache[entry.key] = activeMonth != null
              ? cached.withWeatherImageUrl(
                  cached.weatherBucketForMonth(activeMonth),
                  entry.value,
                )
              : cached.withImageUrl(entry.value);
          updated = true;
        }
      }
      if (updated) {
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> restoreSession() async {
    unawaited(loadRemoteDestinations());
    final user = _authService.currentUser;
    if (user == null) {
      return;
    }
    _applySignedInUser(user);
    notifyListeners();
    await _hydrateFromFirestore();
  }

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  Future<bool> login({required String email, String password = ''}) async {
    return _runAuthAction(
      () => _authService.signInWithEmail(email: email, password: password),
    );
  }

  Future<bool> signUp({
    required String name,
    required String email,
    String password = '',
  }) async {
    return _runAuthAction(
      () => _authService.signUpWithEmail(
        name: name,
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> signInWithGoogle() async {
    return _runAuthAction(_authService.signInWithGoogle);
  }

  Future<void> continueAsGuest() async {
    _isAuthLoading = true;
    _authErrorMessage = null;
    notifyListeners();
    try {
      final profile = await _authService.continueAsGuest();
      _applySignedInUser(profile);
      _isAuthLoading = false;
      notifyListeners();
      unawaited(_hydrateFromFirestore());
    } catch (_) {
      _applySignedInUser(
        const AuthUserProfile(
          uid: null,
          name: 'Guest Traveler',
          email: 'Exploring India',
          isGuest: true,
        ),
      );
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _runAuthAction(
    Future<AuthUserProfile> Function() action,
  ) async {
    _isAuthLoading = true;
    _authErrorMessage = null;
    notifyListeners();
    try {
      final profile = await action();
      _applySignedInUser(profile);
      _isAuthLoading = false;
      notifyListeners();
      unawaited(_hydrateFromFirestore());
      return true;
    } on AuthFailure catch (e) {
      _authErrorMessage = e.message;
      _isAuthLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _authErrorMessage = 'Authentication failed. Please try again.';
      _isAuthLoading = false;
      notifyListeners();
      return false;
    }
  }

  void _applySignedInUser(AuthUserProfile profile) {
    _userUid = profile.uid;
    _userName = profile.name;
    _userEmail = profile.email;
    _isGuest = profile.isGuest;
    _isAuthenticated = true;
    _hasCompletedOnboarding = true;
  }

  Future<void> _hydrateFromFirestore() async {
    final uid = _userUid;
    if (uid == null) {
      return;
    }
    try {
      final remote = await _firestoreService.fetchUserData(uid);
      if (remote == null) {
        await _firestoreService.saveUserData(
          uid: uid,
          savedDestinationIds: _savedDestinationIds,
          plannedTrips: _plannedTrips,
          preferences: _currentPreferencesSnapshot(),
        );
        return;
      }

      if (remote.savedDestinationIds != null) {
        _savedDestinationIds
          ..clear()
          ..addAll(remote.savedDestinationIds!);
      }
      if (remote.plannedTrips != null) {
        _plannedTrips
          ..clear()
          ..addAll(remote.plannedTrips!);
      }
      if (remote.preferences != null) {
        _travelPreferences
          ..clear()
          ..addAll(remote.preferences!.travelPreferences);
        _useFahrenheit = remote.preferences!.useFahrenheit;
        _weatherAlertsEnabled = remote.preferences!.weatherAlertsEnabled;
        _advisoryNotificationsEnabled =
            remote.preferences!.advisoryNotificationsEnabled;
      }
      notifyListeners();
    } catch (_) {
      _syncErrorMessage = 'Cloud sync unavailable. Showing local trip data.';
      notifyListeners();
    }
  }

  void _syncInBackground(Future<void> Function(String uid) task) {
    final uid = _userUid;
    if (uid == null) {
      return;
    }
    unawaited(
      task(uid).catchError((_) {
        _syncErrorMessage = 'Could not sync changes to Cloud Firestore.';
        notifyListeners();
      }),
    );
  }

  Future<void> logout() async {
    try {
      await _authService.signOut();
    } catch (_) {}
    _isAuthenticated = false;
    _isGuest = false;
    _userUid = null;
    _currentTabIndex = 0;
    notifyListeners();
  }

  void setTabIndex(int index) {
    if (_currentTabIndex == index) {
      return;
    }
    _currentTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _searchDebounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      _searchedDistricts = [];
      notifyListeners();
      return;
    }
    notifyListeners();
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      unawaited(searchDistrictsNow(trimmed));
    });
  }

  Future<void> searchDistrictsNow(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      _searchedDistricts = [];
      notifyListeners();
      return;
    }
    try {
      final profiles = await _firestoreService.searchDistricts(trimmed);
      if (_searchQuery.trim().toLowerCase() != trimmed.toLowerCase()) {
        return;
      }
      final converted = profiles.map((p) {
        final built = Destination.fromDistrictProfile(p);
        final prevUrl = _remoteDistrictCache[built.id]?.imageUrl;
        return built.withImageUrl(prevUrl);
      }).toList();
      for (final district in converted) {
        _remoteDistrictCache[district.id] = district;
      }
      _searchedDistricts = converted;
      notifyListeners();
      unawaited(_loadDistrictPhotos(converted));
    } catch (_) {}
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSelectedMonth(String? month) {
    if (_selectedMonth == month) {
      _selectedMonth = null;
    } else {
      _selectedMonth = month;
      if (month != null) {
        _compareMonth = month;
      }
    }
    notifyListeners();
    unawaited(loadDestinationPhotos(month: _selectedMonth));
  }

  void resetExploreFilters() {
    _searchQuery = '';
    _searchDebounce?.cancel();
    _searchedDistricts = [];
    _selectedCategory = 'All';
    _selectedMonth = null;
    notifyListeners();
  }

  void toggleSaved(String destinationId) {
    if (_savedDestinationIds.contains(destinationId)) {
      _savedDestinationIds.remove(destinationId);
    } else {
      _savedDestinationIds.add(destinationId);
    }
    notifyListeners();
    final snapshot = Set.of(_savedDestinationIds);
    _syncInBackground((uid) => _firestoreService.saveBookmarks(uid, snapshot));
  }

  void addTrip({
    required Destination destination,
    required String month,
    required int daysCount,
    String travelStyle = 'Friends',
    String note = '',
  }) {
    final endDay = 11 + daysCount;
    final trip = TripPlan(
      id: 'trip_${DateTime.now().microsecondsSinceEpoch}',
      destinationId: destination.id,
      destinationName: destination.name,
      state: destination.state,
      month: month,
      daysCount: daysCount,
      budgetInr: destination.idealBudgetInr,
      travelStyle: travelStyle,
      dateRangeLabel: '$month 12 – $month $endDay',
      note: note.trim(),
      days: MockData.buildItineraryDays(destination, daysCount, travelStyle),
    );
    _plannedTrips.insert(0, trip);
    notifyListeners();
    final snapshot = List.of(_plannedTrips);
    _syncInBackground(
      (uid) => _firestoreService.savePlannedTrips(uid, snapshot),
    );
  }

  void updateTripNote(String tripId, String note) {
    final index = _plannedTrips.indexWhere((t) => t.id == tripId);
    if (index == -1) {
      return;
    }
    _plannedTrips[index] = _plannedTrips[index].copyWith(note: note.trim());
    notifyListeners();
    final snapshot = List.of(_plannedTrips);
    _syncInBackground(
      (uid) => _firestoreService.savePlannedTrips(uid, snapshot),
    );
  }

  void removeTrip(String tripId) {
    _plannedTrips.removeWhere((t) => t.id == tripId);
    notifyListeners();
    final snapshot = List.of(_plannedTrips);
    _syncInBackground(
      (uid) => _firestoreService.savePlannedTrips(uid, snapshot),
    );
  }

  void setCompareSlot(int slotIndex, String destinationId) {
    if (slotIndex < 0 || slotIndex >= _compareIds.length) {
      return;
    }
    _compareIds[slotIndex] = destinationId;
    notifyListeners();
  }

  void addToCompareAndOpen(String destinationId) {
    if (!_compareIds.contains(destinationId)) {
      if (_compareIds.length < 3) {
        _compareIds.add(destinationId);
      } else {
        _compareIds[1] = destinationId;
      }
    }
    _currentTabIndex = 1;
    notifyListeners();
  }

  void addCompareSlot() {
    if (_compareIds.length >= 3) {
      return;
    }
    final next = _destinations.firstWhere(
      (d) => !_compareIds.contains(d.id),
      orElse: () => _destinations.last,
    );
    _compareIds.add(next.id);
    notifyListeners();
  }

  void removeThirdCompareSlot() {
    if (_compareIds.length > 2) {
      _compareIds.removeLast();
      notifyListeners();
    }
  }

  void swapCompareSlots() {
    if (_compareIds.length < 2) {
      return;
    }
    final first = _compareIds[0];
    _compareIds[0] = _compareIds[1];
    _compareIds[1] = first;
    notifyListeners();
  }

  void setCompareMonth(String month) {
    _compareMonth = month;
    _selectedMonth = month;
    notifyListeners();
    unawaited(loadDestinationPhotos(month: month));
  }

  void setPlannerMode(int index) {
    _plannerModeIndex = index;
    notifyListeners();
  }

  Future<void> sendChatMessage(
    String text, {
    bool appendUserMessage = true,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isAiChatLoading) {
      return;
    }
    _lastChatQuery = trimmed;
    final historySnapshot = List.of(_chatMessages);
    if (appendUserMessage) {
      final userMsg = ChatMessage(
        id: 'user_${DateTime.now().microsecondsSinceEpoch}',
        isUser: true,
        text: trimmed,
        timestampLabel: 'Just now',
      );
      _chatMessages.add(userMsg);
    }
    _isAiChatLoading = true;
    notifyListeners();

    final knownDestinations = <Destination>[
      ..._destinations,
      ..._remoteDistrictCache.values.where(
        (cached) => !_destinations.any((core) => core.id == cached.id),
      ),
    ];
    final context = AiPlannerContext(
      selectedMonth: _selectedMonth,
      useFahrenheit: _useFahrenheit,
      travelPreferences: Set.of(_travelPreferences),
      destinations: knownDestinations,
    );

    ChatMessage reply;
    try {
      reply = await _aiService.sendTravelQuery(
        query: trimmed,
        context: context,
        history: historySnapshot,
      );
    } catch (e) {
      debugPrint('AppState.sendChatMessage error: $e');
      reply = MockData.buildAssistantReply(
        trimmed,
        catalog: knownDestinations,
        selectedMonth: _selectedMonth,
        useFahrenheit: _useFahrenheit,
      ).copyWith(
        source: AiResponseSource.fallback,
        diagnosticMessage: GeminiAiService.classifyError(e),
      );
    }

    if (reply.source == AiResponseSource.liveGemini) {
      _lastChatError = null;
    } else {
      _lastChatError = reply.diagnosticMessage ??
          'Using offline travel intelligence (fallback).';
    }

    _chatMessages.add(
      ChatMessage(
        id: 'bot_${DateTime.now().microsecondsSinceEpoch}',
        isUser: false,
        text: reply.text,
        timestampLabel: 'Just now',
        recommendedDestinationIds: reply.recommendedDestinationIds,
        recommendedWindow: reply.recommendedWindow,
        weatherReasoning: reply.weatherReasoning,
        contextMonth: reply.contextMonth,
        source: reply.source,
        diagnosticMessage: reply.diagnosticMessage,
      ),
    );
    _isAiChatLoading = false;
    notifyListeners();
  }

  Future<void> retryLastChatMessage() async {
    final query = _lastChatQuery;
    if (query == null || query.trim().isEmpty || _isAiChatLoading) {
      return;
    }
    _lastChatError = null;
    notifyListeners();
    if (onPrepareAiRetry != null) {
      try {
        await onPrepareAiRetry!();
      } catch (e) {
        debugPrint('AppState.retryLastChatMessage prepare error: $e');
      }
    }
    await sendChatMessage(query, appendUserMessage: false);
  }

  void setBuilderDestination(String destinationId) {
    _builderDestinationId = destinationId;
    notifyListeners();
  }

  void setBuilderMonth(String month) {
    _builderMonth = month;
    notifyListeners();
  }

  void setBuilderDays(int days) {
    _builderDays = days.clamp(1, 14);
    notifyListeners();
  }

  void setBuilderBudget(double budget) {
    _builderBudget = budget.clamp(5000, 100000);
    notifyListeners();
  }

  void setBuilderStyle(String style) {
    _builderStyle = style;
    notifyListeners();
  }

  Future<void> retryItinerary() async {
    if (_isItineraryLoading) {
      return;
    }
    _lastItineraryError = null;
    notifyListeners();
    if (onPrepareAiRetry != null) {
      try {
        await onPrepareAiRetry!();
      } catch (e) {
        debugPrint('AppState.retryItinerary prepare error: $e');
      }
    }
    await generateItinerary();
  }

  Future<void> generateItinerary() async {
    if (_isItineraryLoading) {
      return;
    }
    _isItineraryLoading = true;
    notifyListeners();

    final destination = destinationById(_builderDestinationId);
    final budgetInr = _builderBudget.round();
    TripPlan generated;
    try {
      generated = await _aiService.buildItinerary(
        destination: destination,
        month: _builderMonth,
        daysCount: _builderDays,
        budgetInr: budgetInr,
        travelStyle: _builderStyle,
        useFahrenheit: _useFahrenheit,
      );
    } catch (e) {
      debugPrint('AppState.generateItinerary error: $e');
      generated = await const MockAiService(
        reason: 'Live itinerary planner unavailable; using offline itinerary.',
      ).buildItinerary(
        destination: destination,
        month: _builderMonth,
        daysCount: _builderDays,
        budgetInr: budgetInr,
        travelStyle: _builderStyle,
        useFahrenheit: _useFahrenheit,
      );
    }

    if (generated.source == AiResponseSource.liveGemini) {
      _lastItineraryError = null;
    } else {
      _lastItineraryError = generated.diagnosticMessage ??
          'Using offline itinerary planner (fallback).';
    }

    _generatedItinerary = generated;
    _isItineraryLoading = false;
    notifyListeners();
  }

  void saveGeneratedItinerary() {
    final plan = _generatedItinerary;
    if (plan == null) {
      return;
    }
    _plannedTrips.insert(
      0,
      TripPlan(
        id: 'trip_${DateTime.now().microsecondsSinceEpoch}',
        destinationId: plan.destinationId,
        destinationName: plan.destinationName,
        state: plan.state,
        month: plan.month,
        daysCount: plan.daysCount,
        budgetInr: plan.budgetInr,
        travelStyle: plan.travelStyle,
        dateRangeLabel: plan.dateRangeLabel,
        note: plan.note,
        days: plan.days,
      ),
    );
    notifyListeners();
    final snapshot = List.of(_plannedTrips);
    _syncInBackground(
      (uid) => _firestoreService.savePlannedTrips(uid, snapshot),
    );
  }

  void togglePreference(String tag) {
    if (_travelPreferences.contains(tag)) {
      if (_travelPreferences.length > 1) {
        _travelPreferences.remove(tag);
      }
    } else {
      _travelPreferences.add(tag);
    }
    notifyListeners();
    final prefs = _currentPreferencesSnapshot();
    _syncInBackground((uid) => _firestoreService.savePreferences(uid, prefs));
  }

  void toggleTemperatureUnit(bool fahrenheit) {
    _useFahrenheit = fahrenheit;
    notifyListeners();
    final prefs = _currentPreferencesSnapshot();
    _syncInBackground((uid) => _firestoreService.savePreferences(uid, prefs));
  }

  void setWeatherAlerts(bool value) {
    _weatherAlertsEnabled = value;
    notifyListeners();
    final prefs = _currentPreferencesSnapshot();
    _syncInBackground((uid) => _firestoreService.savePreferences(uid, prefs));
  }

  void setAdvisoryNotifications(bool value) {
    _advisoryNotificationsEnabled = value;
    notifyListeners();
    final prefs = _currentPreferencesSnapshot();
    _syncInBackground((uid) => _firestoreService.savePreferences(uid, prefs));
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}
