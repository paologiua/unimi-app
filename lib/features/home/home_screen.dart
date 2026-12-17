import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/home/widgets/career_summary.dart';
import 'package:unimi_app/features/home/widgets/greeting_header.dart';
import 'package:unimi_app/features/home/widgets/last_exam_card.dart';
import 'package:unimi_app/features/shared/student_data_view.dart';
import 'package:unimi_app/models/student_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onOpenCareer});

  /// Switches to the Career tab.
  final VoidCallback? onOpenCareer;

  @override
  Widget build(BuildContext context) => StudentDataView(
        loading: (_) => const _HomeSkeleton(),
        builder: _content,
      );

  Widget _content(BuildContext context, StudentData data) {
    final colors = context.colors;
    final sections = <Widget>[
      GreetingHeader(profile: data.profile),
      const SizedBox(height: AppSpacing.xl),
      const SectionHeader('La tua carriera'),
      CareerSummary(career: data.career, onPress: onOpenCareer),
      const SizedBox(height: AppSpacing.xl),
      const SectionHeader('Ultimo esame'),
      LastExamCard(exam: data.career.lastRecordedExam),
      const SizedBox(height: AppSpacing.xl),
      const SectionHeader('Scorciatoie'),
      QuickActionCard(
        icon: AppIcons.curriculum,
        title: 'Piano di studi',
        subtitle: '${data.curriculum.length} insegnamenti',
        tint: colors.purple,
        onPress: () => Navigator.of(context).pushNamed('/curriculum'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.personalData,
        title: 'Dati personali',
        subtitle: 'Matricola, iscrizione e contatti',
        tint: colors.blue,
        onPress: () => Navigator.of(context).pushNamed('/personal-data'),
      ),
    ];

    return StudentRefresh(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.xxl),
        children: [
          for (final (i, section) in sections.indexed)
            section is SizedBox ? section : Appear(index: i ~/ 2, child: section),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
      children: const [
        Row(children: [
          AppSkeleton(width: 52, height: 52, radius: 26),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppSkeleton(width: 160, height: 24),
              SizedBox(height: AppSpacing.sm),
              AppSkeleton(width: 220, height: 14),
            ]),
          ),
        ]),
        SizedBox(height: AppSpacing.xxl),
        AppSkeleton(width: 140, height: 18),
        SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(child: AppSkeleton(height: 120, radius: AppRadii.lg)),
          SizedBox(width: AppSpacing.md),
          Expanded(child: AppSkeleton(height: 120, radius: AppRadii.lg)),
          SizedBox(width: AppSpacing.md),
          Expanded(child: AppSkeleton(height: 120, radius: AppRadii.lg)),
        ]),
        SizedBox(height: AppSpacing.xl),
        AppSkeleton(width: 120, height: 18),
        SizedBox(height: AppSpacing.md),
        AppSkeleton(height: 92, radius: AppRadii.lg),
        SizedBox(height: AppSpacing.xl),
        AppSkeleton(height: 68, radius: AppRadii.lg),
      ],
    );
  }
}
