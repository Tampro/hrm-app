import 'dart:convert';
import 'dart:typed_data';

import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers from a script; records the Idempotency-Key of every call.
class _Scripted implements HttpClientAdapter {
  _Scripted(this.answers);

  final List<Object> answers; // int status or 'network'
  final keys = <String?>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    keys.add(o.headers['Idempotency-Key'] as String?);
    final next = answers.removeAt(0);
    if (next == 'network') {
      throw DioException.connectionError(requestOptions: o, reason: 'offline');
    }
    final status = next as int;
    final payload = status == 200
        ? {'result': true, 'data': {'id': '7'}}
        : {'result': false, 'code': status == 409 ? 'COMMON_008' : 'ATT_047', 'message': 'x'};
    return ResponseBody.fromString(jsonEncode(payload), status,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _client(_Scripted gateway) {
  var n = 0;
  return ApiClient(
    baseUrl: 'http://gw/api/v1',
    tokens: MemoryTokenStorage(),
    dio: Dio()..httpClientAdapter = gateway,
  )
    ..newIdempotencyKey = (() => 'key-${++n}')
    ..retryDelays = const [Duration.zero, Duration.zero];
}

void main() {
  test('self-service paths', () {
    expect(ApiClient.isSelfService('/attendance/me/clock-in'), isTrue);
    expect(ApiClient.isSelfService('/media/me/files'), isTrue);
    expect(ApiClient.isSelfService('/auth/login'), isFalse);
    expect(ApiClient.isSelfService('/attendance/team/leave/applications/1/approve'), isFalse);
  });

  test('a network failure is retried with the SAME key', () async {
    final gw = _Scripted(['network', 200]);
    final data = await _client(gw).post<Map<String, dynamic>>('/attendance/me/leave/applications', body: {});
    expect(data, {'id': '7'});
    expect(gw.keys, ['key-1', 'key-1']);
  });

  test('409 COMMON_008 (first try still running) waits and retries', () async {
    final gw = _Scripted([409, 409, 200]);
    await _client(gw).post('/attendance/me/overtime/requests', body: {});
    expect(gw.keys, ['key-1', 'key-1', 'key-1']);
  });

  test('a business error is not retried', () async {
    final gw = _Scripted([400]);
    await expectLater(
      _client(gw).post('/attendance/me/leave/applications', body: {}),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'ATT_047')),
    );
    expect(gw.keys, hasLength(1));
  });

  test('gives up after the retries and reports the network error', () async {
    final gw = _Scripted(['network', 'network', 'network']);
    await expectLater(
      _client(gw).post('/attendance/me/clock-in', body: {}),
      throwsA(isA<ApiException>().having((e) => e.isNetwork, 'isNetwork', true)),
    );
    expect(gw.keys, ['key-1', 'key-1', 'key-1']);
  });

  test('two separate actions get two keys; non-me paths get none', () async {
    final gw = _Scripted([200, 200, 200]);
    final api = _client(gw);
    await api.post('/attendance/me/clock-in', body: {});
    await api.post('/attendance/me/clock-out', body: {});
    await api.post('/auth/logout', body: {});
    expect(gw.keys, ['key-1', 'key-2', null]);
  });
}
