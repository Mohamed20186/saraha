import 'package:flutter/material.dart';

import '../animations/fade_slide_in.dart';
import '../animations/floating.dart';
import '../theme/app_colors.dart';
import 'ambient_background.dart';
import 'app_card.dart';
import 'brand_mark.dart';
import 'language_button.dart';

/// Page layout for login / signup / confirm email: ambient background, one
/// centered card with the gradient accent bar, the "ص" badge, title and
/// subtitle, and a footer link under the card (web `AuthCard`).
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.footer,
    this.showBack = false,
  });

  final String title;
  final Widget? subtitle;
  final Widget child;
  final Widget? footer;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.slate400
        : AppColors.slate500;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBack,
        actions: const [LanguageButton()],
      ),
      extendBodyBehindAppBar: true,
      body: AmbientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeSlideIn(
                      offset: 24,
                      scaleFrom: 0.97,
                      child: AppCard(
                        padding: EdgeInsets.zero,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 32,
                              right: 32,
                              top: 0,
                              child: Container(
                                height: 4,
                                decoration: const BoxDecoration(
                                  gradient: AppColors.accentGradient,
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Floating(
                                    distance: 5,
                                    period: Duration(seconds: 2),
                                    child: BrandMark(),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                  if (subtitle != null) ...[
                                    const SizedBox(height: 4),
                                    DefaultTextStyle.merge(
                                      style:
                                          TextStyle(color: muted, fontSize: 14),
                                      child: subtitle!,
                                    ),
                                  ],
                                  const SizedBox(height: 24),
                                  child,
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (footer != null) ...[
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 350),
                        offset: 8,
                        child: DefaultTextStyle.merge(
                          style: TextStyle(color: muted, fontSize: 14),
                          child: footer!,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
