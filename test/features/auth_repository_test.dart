import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/features/auth/data/auth_models.dart';
import 'package:attendance/features/auth/data/auth_repository.dart';
import 'package:attendance/features/employee/data/employee.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

Map<String, dynamic> ok(Object? data) => {'result': true, 'data': data};

void main() {
  late DioAdapter adapter;
  late MemoryTokenStorage tokens;
  late AuthRepository repo;

  setUp(() {
    final dio = Dio();
    adapter = DioAdapter(dio: dio);
    tokens = MemoryTokenStorage();
    repo = AuthRepository(
      ApiClient(baseUrl: 'http://gw/api/v1', tokens: tokens, dio: dio),
      tokens,
    );
  });

  test('login stores the token pair', () async {
    adapter.onPost('/auth/login', (s) => s.reply(200, ok({
          'accessToken': 'A',
          'refreshToken': 'R',
          'expiresIn': 900,
          'refreshExpiresIn': 86400,
        })),
        data: {'username': 'app.test@example.com', 'password': 'pw'});

    await repo.login('app.test@example.com', 'pw');

    expect(await tokens.accessToken, 'A');
    expect(await repo.hasSession, isTrue);
  });

  test('temporary password surfaces AUTH_004', () async {
    adapter.onPost('/auth/login', (s) => s.reply(400, {
          'result': false,
          'code': 'AUTH_004',
          'message': 'Bạn cần đổi mật khẩu trước khi đăng nhập lần đầu.',
        }),
        data: Matchers.any);

    expect(
      () => repo.login('u', 'tmp'),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', AuthErrorCode.mustChangePassword)),
    );
  });

  test('logout clears tokens even when the server call fails', () async {
    await tokens.save(accessToken: 'A', refreshToken: 'R');
    adapter.onPost('/auth/logout', (s) => s.reply(500, {'result': false, 'message': 'x'}),
        data: {'refreshToken': 'R'});

    await repo.logout();

    expect(await tokens.refreshToken, isNull);
  });

  test('parses /me and /employees/me', () async {
    final me = CurrentUser.fromJson({
      'userId': '3178',
      'username': 'app.test@example.com',
      'companyId': '39',
      'roles': ['EMPLOYEE'],
      'permissions': ['ATTENDANCE_SELF', 'EMPLOYEE_SELF'],
    });
    expect(me.can('EMPLOYEE_SELF'), isTrue);

    final e = Employee.fromJson({
      'id': '221',
      'employeeNo': 'EMP000022',
      'fullName': 'APP TEST Nguyễn Văn Nam',
      'designation': {'id': '22', 'name': 'DEMO Kế toán viên'},
      'reportsTo': {'id': '36', 'name': 'DEMO Lê Thị Bích'},
      'addressLine1': '1 Test Street',
      'addressLine2': null,
      'city': 'Ho Chi Minh',
      'country': 'Vietnam',
    });
    expect(e.designation?.name, 'DEMO Kế toán viên');
    expect(e.address, '1 Test Street, Ho Chi Minh, Vietnam');
  });
}
