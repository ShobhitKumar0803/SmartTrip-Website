import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/ai_service.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/place_photo_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

const MethodChannel _integrityChannel = MethodChannel('smarttrip/app_integrity');
const bool _forceAppCheck = bool.fromEnvironment(
  'ENABLE_APP_CHECK',
  defaultValue: false,
);

Future<bool> _shouldActivateAndroidAppCheck() async {
  if (_forceAppCheck) {
    return true;
  }
  if (kDebugMode) {
    return false;
  }
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return true;
  }
  try {
    final installer = await _integrityChannel
        .invokeMethod<String>('getInstallerPackageName')
        .timeout(const Duration(milliseconds: 500));
    final fromPlayStore = installer == 'com.android.vending';
    if (!fromPlayStore) {
      debugPrint(
        'FirebaseAppCheck skipped on non-Play-Store install (installer=$installer).',
      );
    }
    return fromPlayStore;
  } catch (e) {
    debugPrint('Installer lookup failed; skipping AppCheck activation: $e');
    return false;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  var appCheckActivated = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
    final shouldActivateAppCheck = await _shouldActivateAndroidAppCheck();
    if (shouldActivateAppCheck) {
      try {
        await FirebaseAppCheck.instance.activate(
          providerAndroid: kDebugMode
              ? const AndroidDebugProvider()
              : const AndroidPlayIntegrityProvider(),
        );
        appCheckActivated = true;
      } catch (e) {
        debugPrint('FirebaseAppCheck activation error: $e');
      }
    }
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
    firebaseReady = false;
  }

  final appState = AppState(
    authService: firebaseReady ? FirebaseAuthService() : MockAuthService(),
    firestoreService:
        firebaseReady ? CloudFirestoreService() : MockFirestoreService(),
    aiService: firebaseReady ? GeminiAiService() : MockAiService(),
    placePhotoService: CustomImageApiService(),
    onPrepareAiRetry: appCheckActivated
        ? () async {
            try {
              await FirebaseAppCheck.instance
                  .getToken(true)
                  .timeout(const Duration(seconds: 5));
            } catch (e) {
              debugPrint('AppCheck token refresh on retry failed: $e');
            }
          }
        : null,
  );
  await appState.restoreSession();
  if (firebaseReady) {
    await appState.loadRemoteDestinations().timeout(
          const Duration(seconds: 3),
          onTimeout: () {},
        );
  }
  unawaited(appState.loadDestinationPhotos());

  runApp(SmartTripApp(initialAppState: appState));
}

class SmartTripApp extends StatefulWidget {
  final AppState? initialAppState;
  final bool skipSplash;

  const SmartTripApp({
    super.key,
    this.initialAppState,
    this.skipSplash = false,
  });

  @override
  State<SmartTripApp> createState() => _SmartTripAppState();
}

class _SmartTripAppState extends State<SmartTripApp> {
  late final AppState _appState;
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _appState = widget.initialAppState ?? AppState();
    _showSplash = !widget.skipSplash && !_appState.isAuthenticated;
  }

  @override
  void dispose() {
    if (widget.initialAppState == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      appState: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          Widget home;
          if (_showSplash) {
            home = SplashScreen(
              onGetStarted: () {
                setState(() {
                  _showSplash = false;
                });
              },
            );
          } else if (!_appState.hasCompletedOnboarding) {
            home = OnboardingScreen(
              onComplete: _appState.completeOnboarding,
            );
          } else if (!_appState.isAuthenticated) {
            home = const AuthScreen();
          } else {
            home = const MainShell();
          }

          return MaterialApp(
            title: 'SmartTrip India',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: home,
          );
        },
      ),
    );
  }
}
