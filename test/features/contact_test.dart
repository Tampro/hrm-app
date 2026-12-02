import 'package:attendance/features/employee/data/employee.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('contact block comes from the flat profile fields', () {
    final e = Employee.fromJson({
      'id': '221',
      'employeeNo': 'EMP000022',
      'fullName': 'APP TEST Nguyễn Văn Nam',
      'phone': '0900000001',
      'addressLine1': '1 Test Street',
      'city': 'Ho Chi Minh',
      'country': 'Vietnam',
      'emergencyName': null,
    });
    expect(e.contact.phone, '0900000001');
    expect(e.contact.city, 'Ho Chi Minh');
    expect(e.contact.emergencyName, isNull);
  });

  test('PUT body is a full replacement: all 10 fields, blanks become null, values trimmed', () {
    final body = ContactInfo.fromMap({
      'phone': ' 0911222333 ',
      'addressLine1': 'Line 1',
      'city': '',
      'emergencyName': 'Mom',
    }).toJson();
    expect(body.keys, unorderedEquals(ContactInfo.fields));
    expect(body['phone'], '0911222333');
    expect(body['city'], isNull);
    expect(body['state'], isNull);
    expect(body['emergencyName'], 'Mom');
    expect(body.containsKey('fullName'), isFalse, reason: 'identity is not editable here');
  });
}
