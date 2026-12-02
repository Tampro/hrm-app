import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/features/auth/presentation/login_page.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:attendance/view/Navigationbar/navigationbar.dart';
import 'package:attendance/view/oneboarding/oneboarding.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Restores the stored session: valid → main screen, expired → login,
/// none → onboarding. A network error offers a retry.
class splashscreen extends StatefulWidget {
  const splashscreen({Key? key}) : super(key: key);

  @override
  State<splashscreen> createState() => _splashscreenState();
}

class _splashscreenState extends State<splashscreen> {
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
      Get.off(() => const oneboarding());
      return;
    }
    try {
      await session.loadProfile();
      await minDelay;
      Get.offAll(() => const navigationbar());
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
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.appName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(_error!, textAlign: TextAlign.center),
              ),
              TestId(TestIds.splashRetry,
                  child: TextButton(onPressed: _start, child: Text(l.retry))),
            ],
          ],
        ),
      ),
    );
  }
}
