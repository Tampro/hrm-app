import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'package:attendance/features/app/presentation/main_shell.dart';
import '../session_controller.dart';

/// Shown when login answers AUTH_004: the temporary password given by HR
/// must be replaced (`POST /auth/initial-password`).
class FirstLoginPage extends StatefulWidget {
  const FirstLoginPage({
    super.key,
    required this.username,
    required this.temporaryPassword,
  });

  final String username;
  final String temporaryPassword;

  @override
  State<FirstLoginPage> createState() => _FirstLoginPageState();
}

class _FirstLoginPageState extends State<FirstLoginPage> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await Get.find<SessionController>().setInitialPassword(
        username: widget.username,
        currentPassword: widget.temporaryPassword,
        newPassword: _password.text,
      );
      Get.offAll(() => const MainShell());
    } on ApiException catch (e) {
      showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.firstLoginTitle), elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.firstLoginSubtitle),
                const SizedBox(height: 8),
                Text(widget.username,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                PasswordField(
                  controller: _password,
                  hint: l.newPassword,
                  testId: TestIds.firstLoginNew,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.length < 8) ? l.passwordTooShort : null,
                ),
                const SizedBox(height: 20),
                PasswordField(
                  controller: _confirm,
                  hint: l.confirmPassword,
                  testId: TestIds.firstLoginConfirm,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => v != _password.text ? l.passwordMismatch : null,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                    label: l.continueLabel,
                    loading: _loading,
                    onPressed: _submit,
                    testId: TestIds.firstLoginSubmit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
