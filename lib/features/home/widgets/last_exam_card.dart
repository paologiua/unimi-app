import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/models/last_exam.dart';

/// The last recorded exam, with its grade in a big round badge.
class LastExamCard extends StatelessWidget {
  const LastExamCard({super.key, required this.exam});

  final LastRecordedExam exam;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (exam.course.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            AppIcon.tinted(AppIcons.flag, tint: colors.purple),
            const SizedBox(width: AppSpacing.md),
            const Expanded(
              child: AppText(
                'Nessun esame registrato per ora. Il primo è dietro l\'angolo!',
                tone: AppTextTone.muted,
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
            child: Semantics(
              label: 'Voto ${exam.vote}',
              excludeSemantics: true,
              child: AppText(exam.vote, variant: AppTextVariant.title, color: colors.onPrimary, maxLines: 1),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(titleCase(exam.course), variant: AppTextVariant.bodyStrong, maxLines: 2),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    AppIcon(AppIcons.calendar, size: 16, color: colors.mutedForeground),
                    const SizedBox(width: AppSpacing.xs),
                    AppText.caption(exam.date),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
