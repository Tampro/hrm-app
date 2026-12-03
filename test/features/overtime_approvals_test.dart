import 'dart:convert';
import 'dart:typed_data';

import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/features/approvals/data/team_leave_repository.dart';
import 'package:attendance/features/approvals/presentation/approvals_page.dart';
import 'package:attendance/features/auth/data/auth_models.dart';
import 'package:attendance/features/auth/data/auth_repository.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/features/employee/data/employee_repository.dart';
import 'package:attendance/features/leave/data/leave_models.dart';
import 'package:attendance/features/overtime/data/overtime_models.dart';
import 'package:attendance/features/overtime/data/overtime_repository.dart';
import 'package:attendance/features/overtime/presentation/overtime_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records method, path and body; answers {result:true, data: <answer>}.
class _Recorder implements HttpClientAdapter {
  _Recorder(this.answer);
  final Object? answer;
  final calls = <String>[];
  final bodies = <Object?>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    calls.add('${o.method} ${o.path}${o.queryParameters.isEmpty ? '' : '?${Uri(queryParameters: o.queryParameters.map((k, v) => MapEntry(k, '$v'))).query}'}');
    bodies.add(o.data);
    return ResponseBody.fromString(jsonEncode({'result': true, 'data': answer}), 200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _api(_Recorder r) =>
    ApiClient(baseUrl: 'http://gw/api/v1', tokens: MemoryTokenStorage(), dio: Dio()..httpClientAdapter = r);

const requestJson = {
  'id': '5',
  'employee': {'id': '221', 'name': 'APP TEST Nguyễn Văn Nam'},
  'rate': {'id': '1', 'name': 'Ngày thường 150%', 'percent': 150.0, 'active': true},
  'workDate': '2026-12-10',
  'plannedHours': 2.5,
  'actualHours': null,
  'reason': 'Release',
  'status': 'PENDING',
};

void main() {
  test('overtime request from RequestDto', () {
    final r = OvertimeRequest.fromJson(requestJson);
    expect(r.employeeName, 'APP TEST Nguyễn Văn Nam');
    expect(r.rate!.percent, 150);
    expect(r.isPending, isTrue);
    expect(r.actualHours, isNull);
  });

  test('hours: 0.25–24, comma or dot', () {
    expect(parseHours('2,5'), 2.5);
    expect(validOvertimeHours(parseHours('0.25')), isTrue);
    expect(validOvertimeHours(parseHours('0.2')), isFalse);
    expect(validOvertimeHours(parseHours('24.5')), isFalse);
    expect(validOvertimeHours(parseHours('abc')), isFalse);
    expect(hoursText(3.0), '3');
  });

  test('register sends the backend form', () async {
    final rec = _Recorder(requestJson);
    await OvertimeRepository(_api(rec))
        .register(rateId: '1', workDate: '2026-12-10', plannedHours: 2.5, reason: 'Release');
    expect(rec.calls.single, 'POST /attendance/me/overtime/requests');
    expect(rec.bodies.single, {'rateId': 1, 'workDate': '2026-12-10', 'plannedHours': 2.5, 'reason': 'Release'});
  });

  test('team decisions hit the team paths, comments optional', () async {
    final rec = _Recorder(null);
    final ot = OvertimeRepository(_api(rec));
    final leave = TeamLeaveRepository(_api(rec));
    await ot.approve('5', comments: 'OK');
    await ot.reject('6');
    await leave.approve('9');
    await leave.reject('10', comments: 'Too busy');
    expect(rec.calls, [
      'PUT /attendance/team/overtime/requests/5/approve',
      'PUT /attendance/team/overtime/requests/6/reject',
      'PUT /attendance/team/leave/applications/9/approve',
      'PUT /attendance/team/leave/applications/10/reject',
    ]);
    expect(rec.bodies, [{'comments': 'OK'}, <String, dynamic>{}, <String, dynamic>{}, {'comments': 'Too busy'}]);
  });

  test('team leave list asks for PENDING and keeps the employee name', () async {
    final rec = _Recorder({
      'content': [
        {
          'id': '9',
          'employee': {'id': '221', 'name': 'APP TEST Nguyễn Văn Nam'},
          'leaveType': {'id': '1', 'name': 'DEMO Phép năm'},
          'startDate': '2026-12-17',
          'endDate': '2026-12-17',
          'days': 1,
          'reason': 'x',
          'status': 'PENDING',
        }
      ]
    });
    final list = await TeamLeaveRepository(_api(rec)).pending();
    expect(rec.calls.single, startsWith('GET /attendance/team/leave/applications?'));
    expect(rec.calls.single, contains('status=PENDING'));
    expect(list.single, isA<LeaveApplication>().having((a) => a.employeeName, 'employee', 'APP TEST Nguyễn Văn Nam'));
  });

  test('team leave reads fullName too (what the backend sends today)', () {
    final a = LeaveApplication.fromJson({
      'id': '12',
      'employee': {'id': '221', 'fullName': 'APP TEST Nguyễn Văn Nam'},
      'leaveType': {'id': '1', 'name': 'DEMO Phép năm'},
      'startDate': '2026-12-24',
      'endDate': '2026-12-24',
      'days': 1,
      'status': 'PENDING',
    });
    expect(a.employeeName, 'APP TEST Nguyễn Văn Nam');
  });

  test('approvals are shown only with a team permission', () {
    final api = _api(_Recorder(null));
    final s = SessionController(AuthRepository(api, MemoryTokenStorage()), EmployeeRepository(api));
    expect(canApproveTeam(s), isFalse);
    s.user.value = CurrentUser(userId: '1', username: 'e', permissions: ['LEAVE_SELF', 'OVERTIME_SELF']);
    expect(canApproveTeam(s), isFalse);
    s.user.value = CurrentUser(userId: '2', username: 'm', permissions: ['OVERTIME_APPROVE_TEAM']);
    expect(canApproveTeam(s), isTrue);
  });
}
