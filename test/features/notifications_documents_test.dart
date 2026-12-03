import 'dart:convert';
import 'dart:typed_data';

import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/core/ui/open_link.dart';
import 'package:attendance/features/attendance/data/attendance_repository.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/features/employee/data/employee.dart';
import 'package:attendance/features/employee/data/employee_repository.dart';
import 'package:attendance/features/approvals/data/team_leave_repository.dart';
import 'package:attendance/features/approvals/data/team_regularization_repository.dart';
import 'package:attendance/features/holidays/data/holiday_repository.dart';
import 'package:attendance/features/media/data/media_repository.dart';
import 'package:attendance/features/overtime/data/overtime_repository.dart';
import 'package:attendance/features/leave/data/leave_repository.dart';
import 'package:attendance/features/notifications/data/notification_models.dart';
import 'package:attendance/features/notifications/data/notification_repository.dart';
import 'package:attendance/features/notifications/presentation/announcement_page.dart';
import 'package:attendance/features/payroll/data/payslip_repository.dart';
import 'package:attendance/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(Get.reset);

  test('every repository a page looks up is registered', () {
    registerDependencies(tokens: MemoryTokenStorage());
    expect(Get.find<AttendanceRepository>(), isNotNull);
    expect(Get.find<LeaveRepository>(), isNotNull);
    expect(Get.find<PayslipRepository>(), isNotNull);
    expect(Get.find<NotificationRepository>(), isNotNull);
    expect(Get.find<EmployeeRepository>(), isNotNull);
    expect(Get.find<HolidayRepository>(), isNotNull);
    expect(Get.find<OvertimeRepository>(), isNotNull);
    expect(Get.find<TeamLeaveRepository>(), isNotNull);
    expect(Get.find<TeamRegularizationRepository>(), isNotNull);
    expect(Get.find<MediaRepository>(), isNotNull);
    expect(Get.find<SessionController>(), isNotNull);
  });

  test('announcement from the real /org/announcements/my answer', () {
    final a = Announcement.fromJson({
      'id': '6',
      'title': 'DEMO Lịch nghỉ Tết 2027',
      'category': {'id': '4', 'name': 'HR Update', 'color': '#F4511E', 'system': true},
      'shortDescription': null,
      'contentPreview': 'DEMO Công ty nghỉ Tết từ 05/02 đến 12/02/2027.',
      'content': null,
      'startDate': '2026-11-22',
      'endDate': '2026-12-31',
      'highPriority': false,
      'attachments': [],
    });
    expect(a.category, 'HR Update');
    expect(a.attachments, isEmpty);
  });

  test('feed item read state and copy', () {
    final f = FeedItem.fromJson({
      'id': 1,
      'title': 'Đơn nghỉ đã được duyệt',
      'eventType': 'LEAVE_APPROVED',
      'read': false,
      'createdAt': '2026-12-02T03:00:00Z',
    });
    expect(f.read, isFalse);
    expect(f.copyRead().read, isTrue);
    expect(f.createdAt, isNotNull);
  });

  test('announcement HTML becomes plain text', () {
    expect(plainText('<p>Nghỉ Tết</p><p>05/02&nbsp;&amp;&nbsp;12/02</p>'), 'Nghỉ Tết\n05/02 & 12/02');
    expect(plainText(null), '');
  });

  test('links to localhost follow the API host (emulator 10.0.2.2)', () {
    // flutter_test runs as Android: the default API host is the emulator's 10.0.2.2.
    final link = resolveLink('http://localhost:18080/api/v1/media/files/1/view?t=x')!;
    expect(link.host, '10.0.2.2');
    expect(link.port, 18080);
    expect(link.query, 't=x');
    expect(resolveLink('https://cdn.example.com/a.pdf')!.host, 'cdn.example.com');
    expect(resolveLink('/api/v1/media/files/1')!.path, '/api/v1/media/files/1');
    expect(resolveLink(null), isNull);
  });

  test('document from /employees/me/documents', () {
    final d = EmployeeDocument.fromJson({
      'id': '3',
      'documentType': {'id': '1', 'name': 'CCCD'},
      'fileName': 'cccd.pdf',
      'viewUrl': 'http://localhost:18080/x',
      'expiryDate': '2030-01-01',
      'expired': false,
      'verified': true,
    });
    expect(d.documentType, 'CCCD');
    expect(d.verified, isTrue);
  });

  test('getBytes returns the PDF and turns a JSON error body into ApiException', () async {
    final dio = Dio()..httpClientAdapter = _BytesGateway();
    final api = ApiClient(baseUrl: 'http://gw/api/v1', tokens: MemoryTokenStorage(), dio: dio);

    expect(await api.getBytes('/ok'), [0x25, 0x50, 0x44, 0x46]);
    expect(
      () => api.getBytes('/bad'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'EMP_025')),
    );
  });
}

class _BytesGateway implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    if (o.path.endsWith('/ok')) {
      return ResponseBody.fromBytes([0x25, 0x50, 0x44, 0x46], 200, headers: {
        Headers.contentTypeHeader: ['application/pdf'],
      });
    }
    return ResponseBody.fromString(
      jsonEncode({'result': false, 'code': 'EMP_025', 'message': 'Unknown type'}),
      400,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
  }

  @override
  void close({bool force = false}) {}
}
