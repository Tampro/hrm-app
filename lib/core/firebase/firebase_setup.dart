import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Firebase config of the iOS app, passed with `--dart-define` (no
/// GoogleService-Info.plist: there is no Mac to add it to the Xcode target).
/// Android reads `android/app/google-services.json` instead.
class FirebaseIosConfig {
  FirebaseIosConfig._();

  static const apiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const appId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: 'terp-erp-20261202');

  static bool get isSet => apiKey.isNotEmpty && appId.isNotEmpty && senderId.isNotEmpty;

  static FirebaseOptions get options => const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: senderId,
        projectId: projectId,
        iosBundleId: 'com.specom.hrm',
      );
}

/// Starts Firebase (push + Crashlytics). Returns false when this build has no
/// Firebase config: the app then runs without push and crash reports.
Future<bool> initFirebase({TargetPlatform? platform}) async {
  final os = platform ?? defaultTargetPlatform;
  try {
    if (os == TargetPlatform.iOS) {
      if (!FirebaseIosConfig.isSet) {
        debugPrint('firebase: iOS config not set (FIREBASE_IOS_*); push and Crashlytics off');
        return false;
      }
      await Firebase.initializeApp(options: FirebaseIosConfig.options);
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('firebase: not initialised: $e');
    return false;
  }
  await _startCrashlytics();
  return true;
}

/// Uncaught Flutter and async errors go to Crashlytics in release/profile
/// builds; debug builds send nothing.
Future<void> _startCrashlytics() async {
  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  if (kDebugMode) return;
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };
}
