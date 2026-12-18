// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timetable_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$planTimetableHash() => r'27ed4144272980b1c56fee07f69d6ce887c4dca2';

/// The exams of the study plan not passed yet, matched to their courses.
///
/// Copied from [planTimetable].
@ProviderFor(planTimetable)
final planTimetableProvider = AutoDisposeFutureProvider<PlanTimetable>.internal(
  planTimetable,
  name: r'planTimetableProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$planTimetableHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PlanTimetableRef = AutoDisposeFutureProviderRef<PlanTimetable>;
String _$lessonsHash() => r'a4d0fd325385ec35852633f22d797800cca8a783';

/// The lessons of the courses shown in the timetable, by start. When they
/// can't be downloaded, the last ones downloaded.
///
/// Copied from [lessons].
@ProviderFor(lessons)
final lessonsProvider = AutoDisposeFutureProvider<List<Lesson>>.internal(
  lessons,
  name: r'lessonsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$lessonsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LessonsRef = AutoDisposeFutureProviderRef<List<Lesson>>;
String _$timetableCatalogHash() => r'01af441ba97f20e0ddf9a280bf79841721d8ba48';

/// Every teaching with a timetable this academic year, from the device when
/// it was downloaded less than [catalogMaxAge] ago.
///
/// Copied from [TimetableCatalog].
@ProviderFor(TimetableCatalog)
final timetableCatalogProvider =
    AsyncNotifierProvider<TimetableCatalog, List<TimetableCourse>>.internal(
      TimetableCatalog.new,
      name: r'timetableCatalogProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$timetableCatalogHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TimetableCatalog = AsyncNotifier<List<TimetableCourse>>;
String _$timetableCoursesHash() => r'cb0b671365d68a688b23aa3d6355c5e07f36ce32';

/// The courses the student added to or hid from the timetable. They stay
/// on the device after a logout: they are a preference, not personal data.
///
/// Copied from [TimetableCourses].
@ProviderFor(TimetableCourses)
final timetableCoursesProvider =
    AsyncNotifierProvider<TimetableCourses, TimetableSelection>.internal(
      TimetableCourses.new,
      name: r'timetableCoursesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$timetableCoursesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TimetableCourses = AsyncNotifier<TimetableSelection>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
