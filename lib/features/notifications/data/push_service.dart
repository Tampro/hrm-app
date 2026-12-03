import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';

/// What the backend puts in the FCM `data` block (APP-BE-08).
class PushPayload {
  PushPayload({this.type, this.refType, this.refId, this.notificationId, this.title, this.body});

  /// Event, e.g. LEAVE_APPROVED.
  final String? type;

  /// What it points to, e.g. LEAVE_APPLICATION, OVERTIME_REQUEST, PAYSLIP.
  final String? refType;
  final String? refId;

  /// The in-app feed entry, marked read when the push is opened.
  final String? notificationId;
  final String? title;
  final String? body;

  factory PushPayload.fromMessage(RemoteMessage m) => PushPayload(
        type: m.data['type'] as String?,
        refType: m.data['refType'] as String?,
        refId: m.data['refId'] as String?,
        notificationId: m.data['notificationId'] as String?,
        title: m.notification?.title,
        body: m.notification?.body,
      );
}

/// Where a push opens.
enum PushTarget { leave, overtime, corrections, payslips, notifications }

/// refType (or the event type) → screen; anything unknown opens the feed.
PushTarget targetOf(PushPayload p) {
  final key = '${p.refType ?? ''} ${p.type ?? ''}'.toUpperCase();
  if (key.contains('OVERTIME')) return PushTarget.overtime;
  if (key.contains('LEAVE')) return PushTarget.leave;
  if (key.contains('REGULARIZATION') || key.contains('CORRECTION')) return PushTarget.corrections;
  if (key.contains('PAYSLIP') || key.contains('PAYROLL')) return PushTarget.payslips;
  return PushTarget.notifications;
}

/// Device registration for push (`/notifications/me/devices`).
class DeviceRegistry {
  DeviceRegistry(this._api);

  final ApiClient _api;

  Future<void> register({
    required String token,
    required String locale,
    String appVersion = appVersionName,
    TargetPlatform? platform,
  }) =>
      _api.post<dynamic>('/notifications/me/devices', body: {
        'token': token,
        'platform': platformName(platform ?? defaultTargetPlatform),
        'appVersion': appVersion,
        'locale': locale,
      });

  /// EPlatform of the notification service: ANDROID, IOS, WEB.
  static String platformName(TargetPlatform p) => switch (p) {
        TargetPlatform.iOS => 'IOS',
        _ when kIsWeb => 'WEB',
        _ => 'ANDROID',
      };

  Future<void> unregister(String token) =>
      _api.delete<dynamic>('/notifications/me/devices/${Uri.encodeComponent(token)}');
}

/// versionName of the build (`--dart-define=APP_VERSION`, default from pubspec).
const appVersionName = String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');

/// FCM: permission, token registration after sign-in, removal at logout,
/// foreground messages and taps. Never blocks the app: without Firebase or
/// permission it simply does nothing.
class PushService {
  PushService(this._devices, {this.onForeground, this.onOpen, FirebaseMessaging? messaging})
      : _messagingOverride = messaging;

  final DeviceRegistry _devices;
  final FirebaseMessaging? _messagingOverride;

  /// A push arrived while the app is open.
  void Function(PushPayload)? onForeground;

  /// The user tapped a push (app in background or closed).
  void Function(PushPayload)? onOpen;

  String? _token;
  final _subs = <StreamSubscription<Object?>>[];

  FirebaseMessaging get _messaging => _messagingOverride ?? FirebaseMessaging.instance;

  /// Call after a successful sign-in.
  Future<void> start({required String locale}) async {
    try {
      final settings = await _messaging.requestPermission();
      debugPrint('push: permission ${settings.authorizationStatus}');
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      for (final s in _subs) {
        await s.cancel();
      }
      // firebase_messaging 17: onRegistered gives the token, then each new
      // one (replaces getToken/onTokenRefresh). Every token goes to the backend.
      _subs
        ..clear()
        ..add(_messaging.onRegistered.listen((t) {
          debugPrint('push: registered a token');
          _token = t;
          _devices.register(token: t, locale: locale).ignore();
        }))
        ..add(FirebaseMessaging.onMessage.listen((m) => onForeground?.call(PushPayload.fromMessage(m))))
        ..add(FirebaseMessaging.onMessageOpenedApp.listen((m) => onOpen?.call(PushPayload.fromMessage(m))));
      await _messaging.register();
      final initial = await _messaging.getInitialMessage();
      if (initial != null) onOpen?.call(PushPayload.fromMessage(initial));
    } catch (e) {
      // No Firebase config, no Play services, offline: push is optional.
      debugPrint('push: start failed: $e');
    }
  }

  /// Re-registers the current token with a new locale (language setting).
  Future<void> updateLocale(String locale) async {
    final token = _token;
    if (token == null) return;
    try {
      await _devices.register(token: token, locale: locale);
    } catch (_) {
      // Next start() registers it again.
    }
  }

  /// Call before signing out (the token must still be valid for the DELETE).
  Future<void> stop() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    final token = _token;
    _token = null;
    if (token == null) return;
    try {
      await _devices.unregister(token);
    } catch (_) {
      // Best effort: the backend drops dead tokens when FCM rejects them.
    }
  }
}
