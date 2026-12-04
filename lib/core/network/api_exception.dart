import 'dart:ui' show Locale;

import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../l10n/gen/app_localizations.dart';
import '../i18n/locale_controller.dart';

/// An error answered by the backend (`{result:false, code, message, traceId}`)
/// or a transport failure.
class ApiException implements Exception {
  ApiException({
    required this.message,
    this.code,
    this.status,
    this.traceId,
  });

  /// Stable business code, e.g. `AUTH_001`. Null for network errors.
  final String? code;

  /// Message already translated by the backend (`Accept-Language`).
  final String message;
  final int? status;
  final String? traceId;

  bool get isNetwork => status == null;
  bool get isUnauthorized => status == 401;

  factory ApiException.fromDio(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      return ApiException(
        code: data['code'] as String?,
        message: (data['message'] as String?) ?? _l.errorUnexpected,
        status: e.response?.statusCode,
        traceId: data['traceId'] as String?,
      );
    }
    if (e.response != null) {
      return ApiException(
        message: _l.errorUnexpectedStatus('${e.response!.statusCode}'),
        status: e.response!.statusCode,
      );
    }
    return ApiException(message: _l.errorNoConnection);
  }

  /// Messages the app writes itself (no backend message), in the app language.
  static AppLocalizations get _l => lookupAppLocalizations(Locale(
      Get.isRegistered<LocaleController>()
          ? Get.find<LocaleController>().languageCode
          : LocaleController.fallback));

  @override
  String toString() =>
      'ApiException($status, $code, $message, traceId=$traceId)';
}
