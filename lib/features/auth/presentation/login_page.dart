import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/text/clean_identifier.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'package:attendance/features/app/presentation/main_shell.dart';
import '../data/auth_models.dart';
import '../data/oidc_auth.dart';
import '../session_controller.dart';
import 'first_login_page.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _ssoLoading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final username = cleanIdentifier(_username.text);
    try {
      await Get.find<SessionController>().login(username, _password.text);
      Get.offAll(() => const MainShell());
    } on ApiException catch (e) {
      if (e.code == AuthErrorCode.mustChangePassword) {
        Get.to(() => FirstLoginPage(
              username: username,
              temporaryPassword: _password.text,
            ));
      } else {
        showError(e.message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Keycloak in the system browser (APP-BE-11). Closing the browser is not an error.
  Future<void> _sso(AppLocalizations l) async {
    setState(() => _ssoLoading = true);
    try {
      await Get.find<SessionController>().loginWithSso();
      Get.offAll(() => const MainShell());
    } on OidcCancelled {
      // The user closed the browser.
    } on ApiException catch (e) {
      showError(e.message);
    } catch (_) {
      showError(l.ssoFailed);
    } finally {
      if (mounted) setState(() => _ssoLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sso = Get.find<SessionController>().ssoAvailable;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l.fieldRequired : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.login, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l.welcomeBack,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                    subtitle: Text(l.loginSubtitle),
                  ),
                  const SizedBox(height: 20),
                  if (sso) ...[
                    PrimaryButton(label: l.ssoLogin, loading: _ssoLoading, onPressed: _loading ? null : () => _sso(l), testId: TestIds.loginSso),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(l.orPassword, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                    ),
                  ],
                  TestId(TestIds.loginUsername, child: TextFormField(
                    controller: _username,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                    decoration: appInputDecoration(l.username),
                    validator: required,
                  )),
                  const SizedBox(height: 20),
                  PasswordField(
                    controller: _password,
                    hint: l.password,
                    testId: TestIds.loginPassword,
                    validator: required,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 15),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TestId(TestIds.loginForgot, child: InkWell(
                      onTap: () => Get.to(() => const ForgotPasswordPage()),
                      child: Text(
                        l.forgotPassword,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent,
                        ),
                      ),
                    )),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                      label: l.login,
                      loading: _loading,
                      onPressed: _ssoLoading ? null : _submit,
                      testId: TestIds.loginSubmit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
