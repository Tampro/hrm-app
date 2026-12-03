import 'package:material_ui/material_ui.dart';
import 'test_ids.dart';

/// Stable id for UI automation (Appium): becomes the Android `resource-id`
/// and the iOS `accessibilityIdentifier`. Keep ids in [TestIds].
class TestId extends StatelessWidget {
  /// Keyed by [id] (unless a key is given): in a list whose children come and go
  /// (e.g. the holiday card on Home), Flutter would otherwise reuse the element by
  /// position and Android keeps the old resource-id on the moved node, so one card
  /// ends up with another card's id.
  TestId(this.id, {Key? key, required this.child}) : super(key: key ?? ValueKey<String>('test-id:$id'));

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(identifier: id, container: true, child: child);
}

/// Colors and shared widgets of the existing design (lilac primary).
class AppColors {
  AppColors._();
  static const primary = Color.fromARGB(255, 217, 195, 220);
  static const accent = Colors.deepPurple;

  /// Background of the launcher icon and the splash screens (T-ERP brand).
  static const brand = Color(0xFF5E35B1);
}

InputDecoration appInputDecoration(String hint, {Widget? suffix}) =>
    InputDecoration(
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      hintText: hint,
      labelText: hint,
      suffixIcon: suffix,
    );

/// Full-width primary button with a spinner while [loading].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.testId,
  });

  final String? testId;
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
      );
    return testId == null ? button : TestId(testId!, child: button);
  }
}

/// Password field with a show/hide toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.hint,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
    this.testId,
  });

  final String? testId;
  final TextEditingController controller;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
        controller: widget.controller,
        obscureText: _obscure,
        validator: widget.validator,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onFieldSubmitted,
        autofillHints: const [AutofillHints.password],
        decoration: appInputDecoration(
          widget.hint,
          suffix: IconButton(
            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      );
    return widget.testId == null ? field : TestId(widget.testId!, child: field);
  }
}

/// Shows [message] in a SnackBar from anywhere (no BuildContext needed).
///
/// Uses the messenger's state directly: `ScaffoldMessenger.of(key.currentContext)`
/// does not work, because that context is the messenger itself, not a child.
void showError(String message) {
  final messenger = scaffoldMessengerKey.currentState;
  if (messenger == null) {
    debugPrint('showError before the app is mounted: $message');
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: TestId(TestIds.snackbarMessage, child: Text(message)),
    ));
}

/// Passed to `GetMaterialApp.scaffoldMessengerKey` in main.dart.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
