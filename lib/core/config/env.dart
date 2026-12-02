import 'package:flutter/foundation.dart';

/// Build-time configuration, passed with `--dart-define`.
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:18080/api/v1
/// ```
class Env {
  Env._();

  static const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the ERP gateway, including `/api/v1`.
  ///
  /// Without `API_BASE_URL`, the local gateway is used: the Android emulator
  /// reaches the host machine through `10.0.2.2`, every other target through
  /// `localhost`.
  static String get apiBaseUrl {
    if (_apiBaseUrl.isNotEmpty) return _apiBaseUrl;
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return isAndroid
        ? 'http://10.0.2.2:18080/api/v1'
        : 'http://localhost:18080/api/v1';
  }
}
