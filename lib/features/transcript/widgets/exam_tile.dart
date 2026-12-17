import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/models/transcript.dart';

/// One recorded exam: name, date and CFU, with the grade in a tinted badge.
class ExamTile extends AppTile {
  ExamTile({super.key, required RecordedExam exam, required AppTint tint})
    : super(
        title: titleCase(exam.course),
        subtitle: [
          if (exam.date.isNotEmpty) exam.date,
          '${formatCfu(exam.cfu)} CFU',
          if (exam.sector.isNotEmpty) exam.sector,
        ].join(' · '),
        trailing: AppBadge(
          label: exam.cumLaude ? '30 e lode' : exam.vote,
          tint: tint,
        ),
        showChevron: false,
      );
}
