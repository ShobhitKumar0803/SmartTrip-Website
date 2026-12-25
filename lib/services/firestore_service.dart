import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/destination.dart';
import '../models/trip_plan.dart';

class UserPreferencesSnapshot {
  final Set<String> travelPreferences;
  final bool useFahrenheit;
  final bool weatherAlertsEnabled;
  final bool advisoryNotificationsEnabled;

  const UserPreferencesSnapshot({
    required this.travelPreferences,
    required this.useFahrenheit,
    required this.weatherAlertsEnabled,
    required this.advisoryNotificationsEnabled,
  });

  Map<String, dynamic> toMap() {
    return {
      'travelPreferences': travelPreferences.toList(),
      'useFahrenheit': useFahrenheit,
      'weatherAlertsEnabled': weatherAlertsEnabled,
      'advisoryNotificationsEnabled': advisoryNotificationsEnabled,
    };
  }

  factory UserPreferencesSnapshot.fromMap(Map<String, dynamic> map) {
    final rawTags = map['travelPreferences'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString()).toSet()
        : <String>{'Mountains', 'Heritage', 'Weekend'};
    return UserPreferencesSnapshot(
      travelPreferences:
          tags.isEmpty ? {'Mountains', 'Heritage', 'Weekend'} : tags,
      useFahrenheit: map['useFahrenheit'] == true,
      weatherAlertsEnabled: map['weatherAlertsEnabled'] != false,
      advisoryNotificationsEnabled: map['advisoryNotificationsEnabled'] != false,
    );
  }
}

class UserSyncData {
  final Set<String>? savedDestinationIds;
  final List<TripPlan>? plannedTrips;
  final UserPreferencesSnapshot? preferences;

  const UserSyncData({
    this.savedDestinationIds,
    this.plannedTrips,
    this.preferences,
  });
}

abstract class FirestoreService {
  Future<UserSyncData?> fetchUserData(String uid);

  Future<void> saveUserData({
    required String uid,
    required Set<String> savedDestinationIds,
    required List<TripPlan> plannedTrips,
    required UserPreferencesSnapshot preferences,
  });

  Future<void> saveBookmarks(String uid, Set<String> savedDestinationIds);

  Future<void> savePlannedTrips(String uid, List<TripPlan> plannedTrips);

  Future<void> savePreferences(
    String uid,
    UserPreferencesSnapshot preferences,
  );

  Future<List<FirestoreWeatherProfile>> fetchDestinations();

  Future<List<FirestoreWeatherProfile>> searchDistricts(String query);
}

class CloudFirestoreService implements FirestoreService {
  final FirebaseFirestore _firestore;

  CloudFirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  @override
  Future<UserSyncData?> fetchUserData(String uid) async {
    final snapshot = await _userDoc(uid).get();
    if (!snapshot.exists) {
      return null;
    }
    final data = snapshot.data();
    if (data == null) {
      return null;
    }

    Set<String>? savedIds;
    final rawSaved = data['savedDestinationIds'];
    if (rawSaved is List) {
      savedIds = rawSaved.map((e) => e.toString()).toSet();
    }

    List<TripPlan>? trips;
    final rawTrips = data['plannedTrips'];
    if (rawTrips is List) {
      trips = rawTrips
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (item) => TripPlan.fromMap(
              item.map((k, v) => MapEntry(k.toString(), v)),
            ),
          )
          .toList();
    }

    UserPreferencesSnapshot? prefs;
    final rawPrefs = data['preferences'];
    if (rawPrefs is Map<dynamic, dynamic>) {
      prefs = UserPreferencesSnapshot.fromMap(
        rawPrefs.map((k, v) => MapEntry(k.toString(), v)),
      );
    }

    return UserSyncData(
      savedDestinationIds: savedIds,
      plannedTrips: trips,
      preferences: prefs,
    );
  }

  @override
  Future<void> saveUserData({
    required String uid,
    required Set<String> savedDestinationIds,
    required List<TripPlan> plannedTrips,
    required UserPreferencesSnapshot preferences,
  }) async {
    await _userDoc(uid).set(
      {
        'savedDestinationIds': savedDestinationIds.toList(),
        'plannedTrips': plannedTrips.map((t) => t.toMap()).toList(),
        'preferences': preferences.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> saveBookmarks(
    String uid,
    Set<String> savedDestinationIds,
  ) async {
    await _userDoc(uid).set(
      {
        'savedDestinationIds': savedDestinationIds.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> savePlannedTrips(String uid, List<TripPlan> plannedTrips) async {
    await _userDoc(uid).set(
      {
        'plannedTrips': plannedTrips.map((t) => t.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> savePreferences(
    String uid,
    UserPreferencesSnapshot preferences,
  ) async {
    await _userDoc(uid).set(
      {
        'preferences': preferences.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<List<FirestoreWeatherProfile>> fetchDestinations() async {
    final snapshot = await _firestore.collection('destinations').get();
    return snapshot.docs
        .map((doc) => FirestoreWeatherProfile.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<List<FirestoreWeatherProfile>> searchDistricts(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return const [];
    }
    final upperBound = '$normalized\uf8ff';
    final byDistrictFuture = _firestore
        .collection('districts')
        .where('districtLower', isGreaterThanOrEqualTo: normalized)
        .where('districtLower', isLessThan: upperBound)
        .limit(10)
        .get();
    final byStateFuture = _firestore
        .collection('districts')
        .where('stateLower', isGreaterThanOrEqualTo: normalized)
        .where('stateLower', isLessThan: upperBound)
        .limit(10)
        .get();

    final results = await Future.wait([byDistrictFuture, byStateFuture]);
    final merged = <String, FirestoreWeatherProfile>{};
    for (final snapshot in results) {
      for (final doc in snapshot.docs) {
        merged[doc.id] = FirestoreWeatherProfile.fromMap(doc.id, doc.data());
      }
    }
    return merged.values.toList();
  }
}

class MockFirestoreService implements FirestoreService {
  final Map<String, UserSyncData> _store = {};
  final List<FirestoreWeatherProfile> destinations;
  final List<FirestoreWeatherProfile> districts;

  MockFirestoreService({
    this.destinations = const [],
    this.districts = const [],
  });

  @override
  Future<UserSyncData?> fetchUserData(String uid) async => _store[uid];

  @override
  Future<void> saveUserData({
    required String uid,
    required Set<String> savedDestinationIds,
    required List<TripPlan> plannedTrips,
    required UserPreferencesSnapshot preferences,
  }) async {
    _store[uid] = UserSyncData(
      savedDestinationIds: Set.of(savedDestinationIds),
      plannedTrips: List.of(plannedTrips),
      preferences: preferences,
    );
  }

  @override
  Future<void> saveBookmarks(
    String uid,
    Set<String> savedDestinationIds,
  ) async {
    final prev = _store[uid];
    _store[uid] = UserSyncData(
      savedDestinationIds: Set.of(savedDestinationIds),
      plannedTrips: prev?.plannedTrips,
      preferences: prev?.preferences,
    );
  }

  @override
  Future<void> savePlannedTrips(String uid, List<TripPlan> plannedTrips) async {
    final prev = _store[uid];
    _store[uid] = UserSyncData(
      savedDestinationIds: prev?.savedDestinationIds,
      plannedTrips: List.of(plannedTrips),
      preferences: prev?.preferences,
    );
  }

  @override
  Future<void> savePreferences(
    String uid,
    UserPreferencesSnapshot preferences,
  ) async {
    final prev = _store[uid];
    _store[uid] = UserSyncData(
      savedDestinationIds: prev?.savedDestinationIds,
      plannedTrips: prev?.plannedTrips,
      preferences: preferences,
    );
  }

  @override
  Future<List<FirestoreWeatherProfile>> fetchDestinations() async {
    return List.of(destinations);
  }

  @override
  Future<List<FirestoreWeatherProfile>> searchDistricts(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return const [];
    }
    return districts
        .where(
          (d) =>
              d.district.toLowerCase().contains(normalized) ||
              d.state.toLowerCase().contains(normalized),
        )
        .toList();
  }
}
