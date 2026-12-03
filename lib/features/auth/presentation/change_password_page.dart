import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// `PUT /me/password`.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      await Get.find<SessionController>().changePassword(_current.text, _next.text);
      Get.back();
      showError(l.passwordChanged);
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
      appBar: AppBar(
        title: Text(l.changePassword, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 25),
              PasswordField(
                controller: _current,
                hint: l.currentPassword,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.isEmpty) ? l.fieldRequired : null,
              ),
              const SizedBox(height: 20),
              PasswordField(
                controller: _next,
                hint: l.newPassword,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.length < 8) ? l.passwordTooShort : null,
              ),
              const SizedBox(height: 20),
              PasswordField(
                controller: _confirm,
                hint: l.confirmPassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) => v != _next.text ? l.passwordMismatch : null,
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: l.save, loading: _loading, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
