import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/career/widgets/average_card.dart';
import 'package:unimi_app/features/career/widgets/credits_progress_card.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/features/shared/student_data_view.dart';
import 'package:unimi_app/models/student_data.dart';

/// Overview of the student's career: average, credits and study plan.
class CareerScreen extends StatelessWidget {
  const CareerScreen({super.key});

  @override
  Widget build(BuildContext context) => StudentDataView(
        loading: (_) => const _CareerSkeleton(),
        builder: _content,
      );

  Widget _content(BuildContext context, StudentData data) {
    final colors = context.colors;
    final career = data.career;
    final sections = <Widget>[
      AverageCard(career: career),
      CreditsProgressCard(earned: career.totalCfu, planned: plannedCfu(data.curriculum)),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: StatCard(
                value: '${career.recordedExamsNumber}',
                label: 'Esami registrati',
                icon: AppIcons.exam,
                tint: colors.green,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: StatCard(
                value: '${data.curriculum.length}',
                label: 'Insegnamenti nel piano',
                icon: AppIcons.curriculum,
                tint: colors.purple,
              ),
            ),
          ],
        ),
      ),
      QuickActionCard(
        icon: AppIcons.curriculum,
        title: 'Piano di studi',
        subtitle: 'Tutti gli insegnamenti e i CFU',
        tint: colors.purple,
        onPress: () => Navigator.of(context).pushNamed('/curriculum'),
      ),
    ];

    return StudentRefresh(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.xxl),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
        itemBuilder: (_, i) => Appear(index: i, child: sections[i]),
      ),
    );
  }
}

class _CareerSkeleton extends StatelessWidget {
  const _CareerSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
        children: const [
          AppSkeleton(height: 140, radius: AppRadii.lg),
          SizedBox(height: AppSpacing.lg),
          AppSkeleton(height: 120, radius: AppRadii.lg),
          SizedBox(height: AppSpacing.lg),
          Row(children: [
            Expanded(child: AppSkeleton(height: 120, radius: AppRadii.lg)),
            SizedBox(width: AppSpacing.md),
            Expanded(child: AppSkeleton(height: 120, radius: AppRadii.lg)),
          ]),
        ],
      );
}
