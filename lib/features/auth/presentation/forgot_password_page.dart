import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/text/clean_identifier.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../session_controller.dart';

/// Forgot password with an emailed 6-digit code (APP-BE-10), in two steps:
/// email → `POST /auth/forgot-password-otp`; code + new password →
/// `POST /auth/reset-password-otp`. Pops `true` once the password is reset.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, this.resendAfter = const Duration(seconds: 60)});

  /// Wait before the code can be sent again (the server also limits per IP and email).
  final Duration resendAfter;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  /// Set once a code was requested: the second step is shown.
  String? _sentTo;
  int _resendIn = 0;
  Timer? _timer;

  SessionController get _session => Get.find<SessionController>();

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action();
    } on ApiException catch (e) {
      showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendCode() async {
    if (_sentTo == null && !_emailForm.currentState!.validate()) return;
    final email = _sentTo ?? cleanIdentifier(_email.text);
    await _run(() async {
      await _session.requestResetCode(email);
      if (!mounted) return;
      setState(() => _sentTo = email);
      _startCountdown();
    });
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _resendIn = widget.resendAfter.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _resendIn--);
      if (_resendIn <= 0) t.cancel();
    });
  }

  Future<void> _reset() async {
    if (!_resetForm.currentState!.validate()) return;
    await _run(() async {
      await _session.resetPasswordWithCode(_sentTo!, _code.text.trim(), _password.text);
      if (!mounted) return;
      showError(AppLocalizations.of(context).passwordResetDone);
      Navigator.of(context).pop(true);
    });
  }

  void _changeEmail() {
    _timer?.cancel();
    setState(() {
      _sentTo = null;
      _resendIn = 0;
      _code.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.forgotTitle), centerTitle: true, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _sentTo == null ? _emailStep(l) : _resetStep(l),
        ),
      ),
    );
  }

  Widget _emailStep(AppLocalizations l) => Form(
        key: _emailForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.forgotCodeSubtitle),
            const SizedBox(height: 20),
            TestId(TestIds.forgotEmail,
                child: TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: appInputDecoration(l.email),
                  onFieldSubmitted: (_) => _sendCode(),
                  validator: (v) {
                    final value = cleanIdentifier(v ?? '');
                    if (value.isEmpty) return l.fieldRequired;
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) return l.invalidEmail;
                    return null;
                  },
                )),
            const SizedBox(height: 24),
            PrimaryButton(
                label: l.sendCode, loading: _loading, onPressed: _sendCode, testId: TestIds.forgotSend),
          ],
        ),
      );

  Widget _resetStep(AppLocalizations l) => Form(
        key: _resetForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.mark_email_read_outlined, size: 56),
            const SizedBox(height: 12),
            Text(l.codeSentTo(_sentTo!), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            TestId(TestIds.forgotCode,
                child: TextFormField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: appInputDecoration(l.resetCode),
                  validator: (v) =>
                      RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '') ? null : l.invalidResetCode,
                )),
            const SizedBox(height: 12),
            TestId(TestIds.forgotNewPassword,
                child: TextFormField(
                  controller: _password,
                  obscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: appInputDecoration(l.newPassword),
                  validator: (v) => (v == null || v.length < 8) ? l.passwordTooShort : null,
                )),
            const SizedBox(height: 12),
            TestId(TestIds.forgotConfirmPassword,
                child: TextFormField(
                  controller: _confirm,
                  obscureText: true,
                  decoration: appInputDecoration(l.confirmPassword),
                  onFieldSubmitted: (_) => _reset(),
                  validator: (v) => v != _password.text ? l.passwordMismatch : null,
                )),
            const SizedBox(height: 24),
            PrimaryButton(
                label: l.resetPassword, loading: _loading, onPressed: _reset, testId: TestIds.forgotReset),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(onPressed: _loading ? null : _changeEmail, child: Text(l.changeEmail)),
                TestId(TestIds.forgotResend,
                    child: TextButton(
                      onPressed: _loading || _resendIn > 0 ? null : _sendCode,
                      child: Text(_resendIn > 0 ? l.resendCodeIn(_resendIn) : l.resendCode),
                    )),
              ],
            ),
          ],
        ),
      );
}
