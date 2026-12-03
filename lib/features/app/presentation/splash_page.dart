import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/features/auth/presentation/login_page.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:attendance/features/app/presentation/main_shell.dart';
import 'package:attendance/features/onboarding/presentation/onboarding_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Restores the stored session: valid → main screen, expired → login,
/// none → onboarding. A network error offers a retry.
class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _error = null);
    final session = Get.find<SessionController>();
    final minDelay = Future.delayed(const Duration(milliseconds: 800));
    if (!await session.hasStoredSession) {
      await minDelay;
      Get.off(() => const OnboardingPage());
      return;
    }
    try {
      await session.loadProfile();
      await minDelay;
      Get.offAll(() => const MainShell());
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        Get.offAll(() => const LoginPage());
      } else {
        setState(() => _error = e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      // Same look as the native launch screen (flutter_native_splash.yaml),
      // so the hand-over to Flutter is not visible.
      backgroundColor: AppColors.brand,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/branding/splash.png', width: 256, height: 256, semanticLabel: l.appName),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
              ),
              TestId(TestIds.splashRetry,
                  child: TextButton(
                      onPressed: _start,
                      child: Text(l.retry, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
            ],
          ],
        ),
      ),
    );
  }
}
