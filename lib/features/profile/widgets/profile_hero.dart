import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/models/profile_data.dart';

/// Avatar, name, student number and degree course.
class ProfileHero extends StatelessWidget {
  const ProfileHero({super.key, required this.profile});

  final ProfileData profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          AppAvatar(name: profile.name, tint: colors.orange, size: 80),
          const SizedBox(height: AppSpacing.md),
          AppText.title(titleCase(profile.name), textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (profile.serialNumber.isNotEmpty)
                AppBadge(label: 'Matricola ${profile.serialNumber}', tint: colors.blue),
              if (profile.year > 0) AppBadge(label: '${profile.year}° anno', tint: colors.green),
            ],
          ),
          if (profile.degree.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            AppText(
              [profile.degreeType, profile.degree].where((s) => s.isNotEmpty).join(' · '),
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
