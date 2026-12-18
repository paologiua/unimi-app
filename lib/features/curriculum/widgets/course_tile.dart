import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/models/curriculum_data.dart';

/// One course of the study plan, with its CFU in a tinted badge. Tapping it
/// opens its course page.
class CourseTile extends AppTile {
  CourseTile({
    super.key,
    required CurriculumData course,
    required AppTint tint,
    VoidCallback? onPress,
  }) : super(
         title: titleCase(course.course),
         subtitle: course.code,
         trailing: AppBadge(
           label: '${formatCfu(cfuOf(course))} CFU',
           tint: tint,
         ),
         onPress: onPress,
       );
}
