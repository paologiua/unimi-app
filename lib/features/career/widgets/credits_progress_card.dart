import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';

/// Earned CFU against the CFU of the study plan, as a progress bar.
class CreditsProgressCard extends StatelessWidget {
  const CreditsProgressCard({super.key, required this.earned, required this.planned});

  final double earned;

  /// Sum of the study plan's CFU; 0 when the plan is empty.
  final double planned;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = planned > 0 ? earned / planned : 0.0;
    final percent = (progress.clamp(0, 1) * 100).round();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon.tinted(AppIcons.credits, tint: colors.blue),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText('Crediti', variant: AppTextVariant.bodyStrong),
                    AppText.caption(planned > 0
                        ? '${formatCfu(earned)} di ${formatCfu(planned)} CFU'
                        : '${formatCfu(earned)} CFU acquisiti'),
                  ],
                ),
              ),
              if (planned > 0) AppBadge(label: '$percent%', tint: colors.blue),
            ],
          ),
          if (planned > 0) ...[
            const SizedBox(height: AppSpacing.lg),
            AppProgressBar(
              value: progress,
              color: colors.accent,
              semanticLabel: 'Crediti acquisiti: $percent per cento',
            ),
            const SizedBox(height: AppSpacing.sm),
            AppText.caption(
              earned >= planned
                  ? 'Hai completato tutti i crediti del piano. Grande!'
                  : 'Mancano ${formatCfu(planned - earned)} CFU al traguardo.',
            ),
          ],
        ],
      ),
    );
  }
}
