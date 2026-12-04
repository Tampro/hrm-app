import 'package:attendance/core/i18n/locale_controller.dart';
import 'package:attendance/core/network/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;

void main() {
  final options = RequestOptions(path: '/x');

  tearDown(Get.reset);

  test('messages written by the app follow the app language', () async {
    expect(ApiException.fromDio(DioException(requestOptions: options)).message,
        startsWith('Không kết nối được máy chủ'), reason: 'vi without a LocaleController');

    final locale = Get.put(LocaleController(MemoryLocaleStore(), deviceLanguage: () => 'vi'));
    await locale.choose('ko');
    expect(ApiException.fromDio(DioException(requestOptions: options)).message,
        startsWith('서버에 연결할 수 없습니다'));

    await locale.choose('en');
    final noBody = ApiException.fromDio(DioException(
        requestOptions: options, response: Response(requestOptions: options, statusCode: 502)));
    expect(noBody.message, 'Something went wrong (502)');
    expect(noBody.status, 502);
  });

  test('a backend message is kept as sent', () {
    final e = ApiException.fromDio(DioException(
        requestOptions: options,
        response: Response(
            requestOptions: options,
            statusCode: 400,
            data: {'code': 'ATT_041', 'message': 'Ngày không hợp lệ'})));
    expect(e.message, 'Ngày không hợp lệ');
    expect(e.code, 'ATT_041');
  });
}
