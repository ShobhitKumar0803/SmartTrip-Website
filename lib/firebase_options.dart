import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDJIsUKdt8WFSHosqCbfQhhTosQ35VJVVE',
    appId: '1:677131579361:web:5a59af5b2ae4fd31096ca0',
    messagingSenderId: '677131579361',
    projectId: 'smarttrip-india-2026',
    authDomain: 'smarttrip-india-2026.firebaseapp.com',
    storageBucket: 'smarttrip-india-2026.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAIGjY8OB7kXnsyCYkoGGcBfKOV8kzWxTE',
    appId: '1:677131579361:android:989d5b76de063bfa096ca0',
    messagingSenderId: '677131579361',
    projectId: 'smarttrip-india-2026',
    storageBucket: 'smarttrip-india-2026.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBpj-M-nHKo7hLGMzMH8wT3u44Ma0itPro',
    appId: '1:677131579361:ios:7b7cbe0fe77ccced096ca0',
    messagingSenderId: '677131579361',
    projectId: 'smarttrip-india-2026',
    storageBucket: 'smarttrip-india-2026.firebasestorage.app',
    androidClientId: '677131579361-iiv6vum66jttiprl6aue1rhfoulabor8.apps.googleusercontent.com',
    iosClientId: '677131579361-kkiqdiika26midmnigb9hjqnin58id39.apps.googleusercontent.com',
    iosBundleId: 'com.smarttrip.india.smarttripIndia',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBpj-M-nHKo7hLGMzMH8wT3u44Ma0itPro',
    appId: '1:677131579361:ios:7b7cbe0fe77ccced096ca0',
    messagingSenderId: '677131579361',
    projectId: 'smarttrip-india-2026',
    storageBucket: 'smarttrip-india-2026.firebasestorage.app',
    androidClientId: '677131579361-iiv6vum66jttiprl6aue1rhfoulabor8.apps.googleusercontent.com',
    iosClientId: '677131579361-kkiqdiika26midmnigb9hjqnin58id39.apps.googleusercontent.com',
    iosBundleId: 'com.smarttrip.india.smarttripIndia',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDJIsUKdt8WFSHosqCbfQhhTosQ35VJVVE',
    appId: '1:677131579361:web:221f271e9b0e1c68096ca0',
    messagingSenderId: '677131579361',
    projectId: 'smarttrip-india-2026',
    authDomain: 'smarttrip-india-2026.firebaseapp.com',
    storageBucket: 'smarttrip-india-2026.firebasestorage.app',
  );
}
