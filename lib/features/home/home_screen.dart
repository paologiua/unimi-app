import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/home/widgets/home_hero.dart';
import 'package:unimi_app/features/home/widgets/last_grade_tile.dart';
import 'package:unimi_app/features/shared/student_data_view.dart';
import 'package:unimi_app/models/student_data.dart';

/// Home: a blue hero band with the key numbers, then a bento of tiles and
/// shortcuts.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onOpenCareer});

  /// Switches to the Career tab.
  final VoidCallback? onOpenCareer;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    // White status bar icons over the blue band.
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: const Color(0x00000000),
    ),
    child: StudentDataView(
      loading: (_) => const _HomeSkeleton(),
      builder: _content,
    ),
  );

  Widget _content(BuildContext context, StudentData data) {
    final colors = context.colors;
    final career = data.career;
    final body = <Widget>[
      BentoRow(
        tiles: [
          BentoTile(
            child: StatCard(
              value: '${career.recordedExamsNumber}',
              label: 'Esami registrati',
              icon: AppIcons.exam,
              tint: colors.emerald,
              onPress: onOpenCareer,
            ),
          ),
          BentoTile(
            flex: 2,
            child: LastGradeTile(exam: career.lastRecordedExam),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xl),
      const SectionHeader('Scorciatoie'),
      QuickActionCard(
        icon: AppIcons.curriculum,
        title: 'Piano di studi',
        subtitle: '${data.curriculum.length} insegnamenti',
        tint: colors.violet,
        onPress: () => Navigator.of(context).pushNamed('/curriculum'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.personalData,
        title: 'Dati personali',
        subtitle: 'Matricola, iscrizione e contatti',
        tint: colors.sky,
        onPress: () => Navigator.of(context).pushNamed('/personal-data'),
      ),
    ];

    return StudentRefresh(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          Appear(
            child: HomeHero(data: data, onOpenCareer: onOpenCareer),
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final (i, section) in body.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: section is SizedBox
                  ? section
                  : Appear(index: i + 1, child: section),
            ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        Container(
          height: 300 + MediaQuery.paddingOf(context).top,
          decoration: BoxDecoration(
            gradient: colors.heroGradient,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(AppRadii.xl + 4),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppSkeleton(height: 130, radius: AppRadii.lg),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: AppSkeleton(height: 130, radius: AppRadii.lg),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              AppSkeleton(height: 72, radius: AppRadii.lg),
              SizedBox(height: AppSpacing.md),
              AppSkeleton(height: 72, radius: AppRadii.lg),
            ],
          ),
        ),
      ],
    );
  }
}
