import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../session_controller.dart';

/// `POST /auth/forgot-password` emails a reset link that opens the web.
/// Replaces the old phone-OTP flow until APP-BE-10 is decided.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await Get.find<SessionController>().forgotPassword(_email.text.trim());
      setState(() => _sent = true);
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
      appBar: AppBar(title: Text(l.forgotTitle), centerTitle: true, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _sent
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.mark_email_read_outlined, size: 64),
                    const SizedBox(height: 16),
                    Text(l.resetLinkSent, textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    PrimaryButton(label: l.backToLogin, onPressed: Get.back),
                  ],
                )
              : Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.forgotSubtitle),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: appInputDecoration(l.email),
                        onFieldSubmitted: (_) => _submit(),
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) return l.fieldRequired;
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                            return l.invalidEmail;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(label: l.sendLink, loading: _loading, onPressed: _submit),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
