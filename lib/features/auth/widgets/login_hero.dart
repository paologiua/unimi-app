import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';

/// Top of the login page: logo, a friendly title and what to expect.
class LoginHero extends StatelessWidget {
  const LoginHero({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppLogo(height: 30),
        const SizedBox(height: AppSpacing.xxl),
        Row(
          children: [
            AppIcon.tinted(AppIcons.sparkle, tint: colors.orange, size: 20, boxSize: 40),
            const SizedBox(width: AppSpacing.sm),
            AppIcon.tinted(AppIcons.career, tint: colors.blue, size: 20, boxSize: 40),
            const SizedBox(width: AppSpacing.sm),
            AppIcon.tinted(AppIcons.trophy, tint: colors.green, size: 20, boxSize: 40),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const AppText.display('Bentornato!'),
        const SizedBox(height: AppSpacing.sm),
        const AppText(
          'Accedi con le credenziali di Ateneo per vedere carriera, esami e piano di studi.',
          tone: AppTextTone.muted,
        ),
      ],
    );
  }
}
