import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Whether the user agreed that questions and files go to a third-party AI
/// (OpenAI via Specom AI). Asked once before the first question or file
/// (App Store guideline 5.1.2); kept between launches and per device.
class AiConsent {
  AiConsent([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  /// For tests: nothing is persisted.
  AiConsent.memory() : _storage = null;

  final FlutterSecureStorage? _storage;
  static const _key = 'ai_consent';
  bool? _given;

  Future<bool> get given async => _given ??= (await _storage?.read(key: _key)) == 'yes';

  Future<void> grant() async {
    _given = true;
    await _storage?.write(key: _key, value: 'yes');
  }
}
