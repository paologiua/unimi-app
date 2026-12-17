import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/models/profile_data.dart';

/// "Ciao, Mario" with the degree course below.
class GreetingHeader extends StatelessWidget {
  const GreetingHeader({super.key, required this.profile});

  final ProfileData profile;

  @override
  Widget build(BuildContext context) {
    final name = firstName(profile.name);
    return Row(
      children: [
        AppAvatar(name: profile.name, tint: context.colors.orange, size: 52),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.headline(name.isEmpty ? 'Ciao!' : 'Ciao, $name!', maxLines: 1),
              if (profile.degree.isNotEmpty)
                AppText(
                  [profile.degree, if (profile.year > 0) '${profile.year}° anno'].join(' · '),
                  variant: AppTextVariant.bodySmall,
                  tone: AppTextTone.muted,
                  maxLines: 2,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
