import 'dart:convert';
import 'dart:typed_data';

import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/features/approvals/data/team_regularization_repository.dart';
import 'package:attendance/features/approvals/presentation/approvals_page.dart';
import 'package:attendance/features/auth/data/auth_models.dart';
import 'package:attendance/features/auth/data/auth_repository.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/features/employee/data/employee_repository.dart';
import 'package:attendance/features/leave/data/leave_models.dart';
import 'package:attendance/features/leave/data/leave_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Recorder implements HttpClientAdapter {
  _Recorder(this.answer);
  final Object? answer;
  final calls = <String>[];
  final bodies = <Object?>[];
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? b, Future<void>? c) async {
    calls.add('${o.method} ${o.path}');
    bodies.add(o.data);
    return ResponseBody.fromString(jsonEncode({'result': true, 'data': answer}), 200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _api(_Recorder r) =>
    ApiClient(baseUrl: 'http://gw/api/v1', tokens: MemoryTokenStorage(), dio: Dio()..httpClientAdapter = r);

const leaveJson = {
  'id': '9',
  'leaveType': {'id': '2', 'name': 'Phép ốm'},
  'startDate': '2026-12-21',
  'endDate': '2026-12-22',
  'days': 2,
  'reason': 'Flu',
  'status': 'PENDING',
  'attachmentFileId': '216',
  'attachmentName': 'note.pdf',
};

void main() {
  test('editing a pending leave is a full replacement PUT on my path', () async {
    final rec = _Recorder(leaveJson);
    await LeaveRepository(_api(rec)).update('9',
        leaveTypeId: '2', startDate: '2026-12-21', endDate: '2026-12-23', reason: 'Flu', attachmentFileId: '216');
    expect(rec.calls.single, 'PUT /attendance/me/leave/applications/9');
    expect(rec.bodies.single, {
      'leaveTypeId': 2,
      'startDate': '2026-12-21',
      'endDate': '2026-12-23',
      'reason': 'Flu',
      'attachmentFileId': 216,
    });
  });

  test('a leave keeps its attachment for editing', () {
    final a = LeaveApplication.fromJson(leaveJson);
    expect((a.attachmentFileId, a.attachmentName, a.leaveType.id), ('216', 'note.pdf', '2'));
  });

  test('team corrections: PENDING list with the employee name, approve/reject paths', () async {
    final rec = _Recorder({
      'content': [
        {
          'id': '7',
          'employee': {'id': '221', 'fullName': 'APP TEST Nguyễn Văn Nam'},
          'attendanceRecordId': '41',
          'date': '2026-12-02',
          'originalClockIn': '11:23:00',
          'requestedClockIn': '11:00:00',
          'reason': 'device',
          'status': 'PENDING',
        }
      ]
    });
    final repo = TeamRegularizationRepository(_api(rec));
    final list = await repo.pending();
    expect(list.single.employeeName, 'APP TEST Nguyễn Văn Nam');
    await repo.approve('7', comments: 'ok');
    await repo.reject('8');
    expect(rec.calls, [
      'GET /attendance/team/regularizations',
      'PUT /attendance/team/regularizations/7/approve',
      'PUT /attendance/team/regularizations/8/reject',
    ]);
  });

  test('ATTENDANCE_APPROVE_TEAM alone opens Approvals', () {
    final api = _api(_Recorder(null));
    final s = SessionController(AuthRepository(api, MemoryTokenStorage()), EmployeeRepository(api));
    s.user.value = CurrentUser(userId: '1', username: 'm', permissions: ['ATTENDANCE_APPROVE_TEAM']);
    expect(canApproveTeam(s), isTrue);
  });
}
