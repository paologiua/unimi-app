import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/models/career_data.dart';

/// Three stat cards: average, CFU and recorded exams.
class CareerSummary extends StatelessWidget {
  const CareerSummary({super.key, required this.career, this.onPress});

  final CareerData career;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: StatCard(
            value: formatAverage(career.votesAverage),
            label: 'Media',
            icon: AppIcons.average,
            tint: colors.orange,
            onPress: onPress,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: StatCard(
            value: formatCfu(career.totalCfu),
            label: 'CFU',
            icon: AppIcons.credits,
            tint: colors.blue,
            onPress: onPress,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: StatCard(
            value: '${career.recordedExamsNumber}',
            label: 'Esami',
            icon: AppIcons.exam,
            tint: colors.green,
            onPress: onPress,
          ),
        ),
      ],
    );
  }
}
