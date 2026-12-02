import 'package:attendance/core/ui/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('showError displays a SnackBar without a BuildContext', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: const Scaffold(body: SizedBox()),
    ));

    showError('Username or password is incorrect.');
    await tester.pump();

    expect(find.text('Username or password is incorrect.'), findsOneWidget);
  });
}
