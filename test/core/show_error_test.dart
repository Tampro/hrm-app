import 'package:attendance/core/ui/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('showError displays a SnackBar without a BuildContext', (tester) async {
    await tester.pumpWidget(MaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: const Scaffold(body: SizedBox()),
    ));

    showError('Username or password is incorrect.');
    await tester.pump();

    expect(find.text('Username or password is incorrect.'), findsOneWidget);
  });
}
