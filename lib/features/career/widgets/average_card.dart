import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/models/career_data.dart';

/// The weighted average in large type, with the number of exams it counts.
class AverageCard extends StatelessWidget {
  const AverageCard({super.key, required this.career});

  final CareerData career;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final exams = career.recordedExamsNumber;
    return AppCard(
      tint: colors.orange,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText('Media', variant: AppTextVariant.label, color: colors.orange.foreground),
                  const SizedBox(height: AppSpacing.xs),
                  AppText(
                    formatAverage(career.votesAverage),
                    variant: AppTextVariant.displayLarge,
                    color: colors.orange.foreground,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppText(
                    exams == 1 ? 'su 1 esame registrato' : 'su $exams esami registrati',
                    variant: AppTextVariant.bodySmall,
                    color: colors.orange.foreground,
                  ),
                ],
              ),
            ),
            AppIcon(AppIcons.trophy, size: 56, color: colors.orange.foreground.withValues(alpha: 0.35)),
          ],
        ),
      ),
    );
  }
}
