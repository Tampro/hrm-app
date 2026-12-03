import 'dart:ui';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

/// Where the chosen language is kept between launches.
abstract class LocaleStore {
  Future<String?> read();
  Future<void> write(String? code);
}

class SecureLocaleStore implements LocaleStore {
  SecureLocaleStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'app_locale';

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String? code) =>
      code == null ? _storage.delete(key: _key) : _storage.write(key: _key, value: code);
}

/// For tests.
class MemoryLocaleStore implements LocaleStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String? code) async => value = code;
}

/// The app language: a user choice (vi/en/ko) or the device language
/// ([choice] null). The single source for the UI, `Accept-Language`
/// (backend messages) and the push registration locale.
class LocaleController extends GetxController {
  LocaleController(this._store, {String? Function()? deviceLanguage, this.onChanged})
      : _device = deviceLanguage ?? (() => PlatformDispatcher.instance.locale.languageCode);

  final LocaleStore _store;
  final String? Function() _device;

  /// Called with the effective language code after every change.
  void Function(String code)? onChanged;

  static const supported = ['vi', 'en', 'ko'];
  static const fallback = 'vi';

  /// null = follow the device.
  final choice = RxnString();

  /// The language actually used: the choice, else the device's if supported, else vi.
  String get languageCode {
    final c = choice.value;
    if (c != null) return c;
    final d = _device();
    return supported.contains(d) ? d! : fallback;
  }

  /// For MaterialApp.locale: null lets Flutter resolve the device locale.
  Locale? get locale => choice.value == null ? null : Locale(choice.value!);

  Future<void> load() async {
    final saved = await _store.read();
    choice.value = supported.contains(saved) ? saved : null;
    onChanged?.call(languageCode);
  }

  /// [code] null = follow the device again.
  Future<void> choose(String? code) async {
    if (code != null && !supported.contains(code)) return;
    choice.value = code;
    await _store.write(code);
    onChanged?.call(languageCode);
  }
}
