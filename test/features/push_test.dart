import 'dart:convert';

import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/features/notifications/data/push_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _Recorder implements HttpClientAdapter {
  final calls = <String>[];
  final bodies = <Object?>[];
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? b, Future<void>? c) async {
    calls.add('${o.method} ${o.path}');
    bodies.add(o.data);
    return ResponseBody.fromString(jsonEncode({'result': true, 'data': null}), 200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('device registration body and unregister path (token URL-encoded)', () async {
    final rec = _Recorder();
    final devices = DeviceRegistry(
        ApiClient(baseUrl: 'http://gw/api/v1', tokens: MemoryTokenStorage(), dio: Dio()..httpClientAdapter = rec));
    await devices.register(token: 'abc:DEF/1', locale: 'vi', platform: TargetPlatform.android);
    await devices.unregister('abc:DEF/1');
    expect(rec.calls, ['POST /notifications/me/devices', 'DELETE /notifications/me/devices/abc%3ADEF%2F1']);
    expect(rec.bodies.first, {'token': 'abc:DEF/1', 'platform': 'ANDROID', 'appVersion': '1.0.0', 'locale': 'vi'});
  });

  test('push deep links by refType, then event type; unknown opens the feed', () {
    expect(targetOf(PushPayload(refType: 'LEAVE_APPLICATION')), PushTarget.leave);
    expect(targetOf(PushPayload(refType: 'OVERTIME_REQUEST')), PushTarget.overtime);
    expect(targetOf(PushPayload(type: 'REGULARIZATION_APPROVED')), PushTarget.corrections);
    expect(targetOf(PushPayload(refType: 'PAYSLIP')), PushTarget.payslips);
    expect(targetOf(PushPayload(type: 'ANNOUNCEMENT_PUBLISHED')), PushTarget.notifications);
    expect(targetOf(PushPayload()), PushTarget.notifications);
  });

  test('the platform sent with the token matches the OS (IOS for iPhones)', () {
    expect(DeviceRegistry.platformName(TargetPlatform.iOS), 'IOS');
    expect(DeviceRegistry.platformName(TargetPlatform.android), 'ANDROID');
  });
}
