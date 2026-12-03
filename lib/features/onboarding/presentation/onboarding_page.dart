import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/login_page.dart';

/// First launch only (no stored session): three pages, then Log in.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final slides = [
      ('assets/Frameh.png', l.onboarding1Title, l.onboarding1Body),
      ('assets/Group.png', l.onboarding2Title, l.onboarding2Body),
      ('assets/Frameh.png', l.onboarding3Title, l.onboarding3Body),
    ];
    final last = _index == slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  for (final (image, title, body) in slides)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(child: Image.asset(image, fit: BoxFit.contain)),
                          const SizedBox(height: 24),
                          Text(title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                          const SizedBox(height: 12),
                          Text(body, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    width: i == _index ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? AppColors.accent : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
              child: Column(
                children: [
                  if (!last)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PrimaryButton(
                        label: l.continueLabel,
                        onPressed: () => _pages.nextPage(
                            duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
                      ),
                    ),
                  TestId(
                    TestIds.onboardingSignIn,
                    child: last
                        ? PrimaryButton(label: l.login, onPressed: () => Get.off(() => const LoginPage()))
                        : TextButton(
                            onPressed: () => Get.off(() => const LoginPage()),
                            child: Text(l.login, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
