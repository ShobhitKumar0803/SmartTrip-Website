import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PhotoBatchTarget {
  final String id;
  final String place;
  final String state;
  final String? weather;
  final String? month;

  const PhotoBatchTarget({
    required this.id,
    required this.place,
    required this.state,
    this.weather,
    this.month,
  });
}

abstract class PlacePhotoService {
  String? get lastError => null;

  void resetConnectionState() {}

  Future<String?> fetchPhotoUrl(
    String placeName, {
    String? stateName,
    String? weather,
    String? month,
  });

  Future<Map<String, String>> fetchBatchPhotos(
    List<PhotoBatchTarget> targets,
  );
}

class CustomImageApiService implements PlacePhotoService {
  static const String defaultBaseUrl =
      'https://smarttrip-india-image-api.onrender.com';
  static const String placeholderBaseUrl =
      'https://<YOUR-RENDER-SERVICE>.onrender.com';
  static const String envBaseUrl = String.fromEnvironment(
    'IMAGE_API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );
  static const String _debugEmulatorBaseUrl = 'http://10.0.2.2:8000';
  static const String _prefsKey = 'smarttrip_place_photo_cache_v2';

  final String baseUrl;
  final http.Client _client;
  final Duration timeout;
  final int maxRetries;
  final bool _allowEmulatorFallback;
  final Map<String, String> _memoryCache = {};
  bool _prefsLoaded = false;
  bool? _emulatorProbeReachable;
  String? _resolvedBaseUrl;
  String? _lastError;

  @override
  String? get lastError => _lastError;

  @override
  void resetConnectionState() {
    _emulatorProbeReachable = null;
    _resolvedBaseUrl = null;
    _lastError = null;
  }

  CustomImageApiService({
    String? baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
    this.maxRetries = 1,
    bool? allowEmulatorFallback,
  })  : baseUrl = (baseUrl ?? envBaseUrl).trim().replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client(),
        _allowEmulatorFallback = allowEmulatorFallback ?? !kReleaseMode;

  bool _isLocalOnlyHost(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return false;
    }
    final host = uri.host.toLowerCase();
    return host == '10.0.2.2' ||
        host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '0.0.0.0';
  }

  bool _isValidImageUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return false;
    }
    if (kReleaseMode && uri.scheme.toLowerCase() != 'https') {
      return false;
    }
    return uri.scheme.toLowerCase() == 'https' ||
        uri.scheme.toLowerCase() == 'http';
  }

  Future<String?> _resolveActiveBaseUrl() async {
    if (_resolvedBaseUrl != null) {
      return _resolvedBaseUrl;
    }

    final isPlaceholder =
        baseUrl == placeholderBaseUrl || baseUrl.contains('<') || baseUrl.contains('>');

    if (baseUrl.isNotEmpty && !isPlaceholder) {
      final parsed = Uri.tryParse(baseUrl);
      if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) {
        _lastError = 'Invalid IMAGE_API_BASE_URL: $baseUrl';
        debugPrint('CustomImageApiService: $_lastError');
        return null;
      }
      if (kReleaseMode && _isLocalOnlyHost(baseUrl)) {
        _lastError =
            'Local IMAGE_API_BASE_URL ($baseUrl) cannot be used in release builds.';
        debugPrint('CustomImageApiService: $_lastError');
        return null;
      }
      if (kReleaseMode && parsed.scheme.toLowerCase() != 'https') {
        _lastError = 'Release IMAGE_API_BASE_URL must use HTTPS ($baseUrl).';
        debugPrint('CustomImageApiService: $_lastError');
        return null;
      }
      _resolvedBaseUrl = baseUrl;
      return _resolvedBaseUrl;
    }

    if (!_allowEmulatorFallback || kReleaseMode) {
      _lastError = isPlaceholder
          ? 'IMAGE_API_BASE_URL placeholder active; using painted scene artwork.'
          : 'IMAGE_API_BASE_URL not configured; using painted scene artwork.';
      debugPrint('CustomImageApiService: $_lastError');
      return null;
    }

    if (_emulatorProbeReachable == false) {
      return null;
    }

    if (_emulatorProbeReachable == true) {
      _resolvedBaseUrl = _debugEmulatorBaseUrl;
      return _resolvedBaseUrl;
    }

    try {
      final healthUri = Uri.parse('$_debugEmulatorBaseUrl/health');
      final probe = await _client
          .get(healthUri)
          .timeout(const Duration(milliseconds: 2500));
      if (probe.statusCode == 200) {
        _emulatorProbeReachable = true;
        _resolvedBaseUrl = _debugEmulatorBaseUrl;
        return _resolvedBaseUrl;
      }
      _emulatorProbeReachable = false;
      _lastError =
          'Local emulator image API responded ${probe.statusCode}; pass --dart-define=IMAGE_API_BASE_URL=https://...';
      debugPrint('CustomImageApiService: $_lastError');
    } catch (e) {
      _emulatorProbeReachable = false;
      _lastError =
          'Image API unreachable on physical device (no IMAGE_API_BASE_URL set).';
      debugPrint('CustomImageApiService: $_lastError ($e)');
    }
    return null;
  }

  Future<http.Response?> _getWithRetry(Uri uri) async {
    Object? lastException;
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await _client.get(uri).timeout(timeout);
        if (response.statusCode == 200) {
          _lastError = null;
          return response;
        }
        _lastError = 'Image API returned HTTP ${response.statusCode}';
        debugPrint('CustomImageApiService: $_lastError for $uri');
        if (response.statusCode < 500 && response.statusCode != 429) {
          return response;
        }
      } on TimeoutException catch (e) {
        lastException = e;
        _lastError = 'Image API timed out after ${timeout.inSeconds}s';
        debugPrint('CustomImageApiService: $_lastError ($uri)');
      } catch (e) {
        lastException = e;
        _lastError = 'Image API request failed: ${e.runtimeType}';
        debugPrint('CustomImageApiService: request failed for $uri: $e');
        if (e.toString().contains('SocketException') ||
            e.toString().contains('Failed host lookup')) {
          break;
        }
      }
      if (attempt < maxRetries) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    }
    if (lastException != null) {
      debugPrint('CustomImageApiService: exhausted retries ($lastException)');
    }
    return null;
  }

  String _cacheKey(
    String place,
    String? state, {
    String? weather,
    String? month,
  }) {
    final p = place.trim().toLowerCase();
    final s = (state ?? '').trim().toLowerCase();
    final w = (weather ?? '').trim().toLowerCase();
    final m = (month ?? '').trim().toLowerCase();
    return '$p|$s|$w|$m';
  }

  String _normalizeImageUrl(String rawUrl, String activeBase) {
    final trimmed = rawUrl.trim();
    if (trimmed.startsWith('/')) {
      return '$activeBase$trimmed';
    }
    return trimmed;
  }

  Future<void> _ensurePrefsLoaded() async {
    if (_prefsLoaded) {
      return;
    }
    _prefsLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            final value = entry.value?.toString() ?? '';
            if (value.isNotEmpty && _isValidImageUrl(value)) {
              _memoryCache[entry.key] = value;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('CustomImageApiService: failed reading photo cache: $e');
    }
  }

  Future<void> _persistCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(_memoryCache));
    } catch (e) {
      debugPrint('CustomImageApiService: failed persisting photo cache: $e');
    }
  }

  @override
  Future<String?> fetchPhotoUrl(
    String placeName, {
    String? stateName,
    String? weather,
    String? month,
  }) async {
    final cleanPlace = placeName.trim();
    if (cleanPlace.isEmpty) {
      return null;
    }
    await _ensurePrefsLoaded();
    final key = _cacheKey(
      cleanPlace,
      stateName,
      weather: weather,
      month: month,
    );
    final cached = _memoryCache[key];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final activeBase = await _resolveActiveBaseUrl();
    if (activeBase == null) {
      return null;
    }

    try {
      final query = <String, String>{'place': cleanPlace};
      if (stateName != null && stateName.trim().isNotEmpty) {
        query['state'] = stateName.trim();
      }
      if (weather != null && weather.trim().isNotEmpty) {
        query['weather'] = weather.trim();
      }
      if (month != null && month.trim().isNotEmpty) {
        query['month'] = month.trim();
      }
      final uri =
          Uri.parse('$activeBase/api/photo').replace(queryParameters: query);
      final response = await _getWithRetry(uri);
      if (response == null || response.statusCode != 200) {
        return null;
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final rawUrl = decoded['imageUrl']?.toString() ?? '';
        final url = _normalizeImageUrl(rawUrl, activeBase);
        if (url.isNotEmpty && _isValidImageUrl(url)) {
          _memoryCache[key] = url;
          await _persistCache();
          return url;
        }
      }
    } catch (e) {
      _lastError = 'Invalid image API response';
      debugPrint('CustomImageApiService.fetchPhotoUrl error: $e');
    }
    return null;
  }

  @override
  Future<Map<String, String>> fetchBatchPhotos(
    List<PhotoBatchTarget> targets,
  ) async {
    if (targets.isEmpty) {
      return const {};
    }
    await _ensurePrefsLoaded();

    final resolved = <String, String>{};
    final missing = <PhotoBatchTarget>[];
    for (final target in targets) {
      final key = _cacheKey(
        target.place,
        target.state,
        weather: target.weather,
        month: target.month,
      );
      final cached = _memoryCache[key];
      if (cached != null && cached.isNotEmpty) {
        resolved[target.id] = cached;
      } else {
        missing.add(target);
      }
    }

    if (missing.isEmpty) {
      _lastError = null;
      return resolved;
    }

    final activeBase = await _resolveActiveBaseUrl();
    if (activeBase == null) {
      return resolved;
    }

    try {
      final itemsParam = missing.map((t) {
        final s = t.state.trim();
        final w = (t.weather ?? '').trim();
        final m = (t.month ?? '').trim();
        if (w.isEmpty && m.isEmpty) {
          return s.isEmpty ? t.place : '${t.place}|$s';
        }
        return '${t.place}|$s|$w|$m';
      }).join(',');
      final uri = Uri.parse('$activeBase/api/photos/batch').replace(
        queryParameters: {'items': itemsParam},
      );
      final response = await _getWithRetry(uri);
      if (response == null || response.statusCode != 200) {
        return resolved;
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['results'] is List) {
        final rawList = decoded['results'] as List<dynamic>;
        var changed = false;
        for (var i = 0; i < rawList.length && i < missing.length; i++) {
          final entry = rawList[i];
          if (entry is Map<dynamic, dynamic>) {
            final rawUrl = entry['imageUrl']?.toString() ?? '';
            final url = _normalizeImageUrl(rawUrl, activeBase);
            if (url.isNotEmpty && _isValidImageUrl(url)) {
              final target = missing[i];
              final key = _cacheKey(
                target.place,
                target.state,
                weather: target.weather,
                month: target.month,
              );
              _memoryCache[key] = url;
              resolved[target.id] = url;
              changed = true;
            }
          }
        }
        if (changed) {
          await _persistCache();
        }
        if (resolved.isEmpty && missing.isNotEmpty) {
          _lastError = 'No photos returned by Image API.';
        }
      }
    } catch (e) {
      _lastError = 'Failed parsing batch photo response';
      debugPrint('CustomImageApiService.fetchBatchPhotos error: $e');
    }

    return resolved;
  }
}

class MockPlacePhotoService implements PlacePhotoService {
  final Map<String, String> photosByPlace;
  final String? mockError;

  MockPlacePhotoService({
    this.photosByPlace = const {},
    this.mockError,
  });

  @override
  String? get lastError => mockError;

  @override
  void resetConnectionState() {}

  @override
  Future<String?> fetchPhotoUrl(
    String placeName, {
    String? stateName,
    String? weather,
    String? month,
  }) async {
    final lower = placeName.trim().toLowerCase();
    final bucket = (weather ?? '').trim().toLowerCase();
    if (bucket.isNotEmpty && photosByPlace.containsKey('$lower|$bucket')) {
      return photosByPlace['$lower|$bucket'];
    }
    return photosByPlace[lower];
  }

  @override
  Future<Map<String, String>> fetchBatchPhotos(
    List<PhotoBatchTarget> targets,
  ) async {
    final result = <String, String>{};
    for (final target in targets) {
      final lower = target.place.trim().toLowerCase();
      final bucket = (target.weather ?? '').trim().toLowerCase();
      final month = (target.month ?? '').trim().toLowerCase();
      final url = (month.isNotEmpty ? photosByPlace['$lower|$month'] : null) ??
          (bucket.isNotEmpty ? photosByPlace['$lower|$bucket'] : null) ??
          photosByPlace[lower];
      if (url != null && url.isNotEmpty) {
        result[target.id] = url;
      }
    }
    return result;
  }
}
