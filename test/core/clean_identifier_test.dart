import 'package:attendance/core/text/clean_identifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('drops a pasted trailing NUL and surrounding spaces', () {
    expect(cleanIdentifier(' minh.hieu@example.com\u0000 '), 'minh.hieu@example.com');
  });

  test('drops zero-width characters and a BOM', () {
    expect(cleanIdentifier('﻿a​b@c.com‍'), 'ab@c.com');
  });

  test('keeps an ordinary identifier unchanged', () {
    expect(cleanIdentifier('first.last-1_x@sub.example.vn'), 'first.last-1_x@sub.example.vn');
  });
}
