import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:unimi_app/controllers/source_loader.dart';
import 'package:unimi_app/controllers/student_controller.dart';
import 'package:unimi_app/models/course_info.dart';
import 'package:unimi_app/models/profile_data.dart';

part 'course_info_controller.g.dart';

/// The academic years of the teaching catalog, by their last year, most
/// recent first. Kept once downloaded.
@riverpod
Future<List<int>> teachingYears(Ref ref) async {
  final years = await loadFromSource(ref, (s) => s.fetchTeachingYears());
  ref.keepAlive();
  return years;
}

/// The page of [course] in the academic year ending [endYear], null if the
/// catalog of that year doesn't have it. Kept once downloaded: one request
/// per year, only for the years the student opens.
@riverpod
Future<CourseInfo?> courseInfo(Ref ref, CourseRef course, int endYear) async {
  final profile = await _profile(ref);
  final current = academicEndYear(DateTime.now());
  final info = await loadFromSource(ref, (source) async {
    // The timetable code names the teaching exactly, but only from the
    // year the timetable is of.
    if (course.timetableCode.isNotEmpty && endYear >= current) {
      final found = await source.fetchTeachingByCode(
        endYear,
        course.timetableCode,
      );
      if (found != null) return found;
    }
    final hits = await source.searchTeachings(
      endYear,
      teachingQuery(course.name),
    );
    final hit = pickTeaching(
      hits,
      course.name,
      degree: profile?.degree ?? '',
      enrolledIn: profile == null ? null : enrolmentYear(profile.year, current),
    );
    return hit == null ? null : source.fetchTeaching(hit.url);
  });
  ref.keepAlive();
  return info;
}

/// The courses of the student's degree course in the StudentiUniMi
/// network. Kept once downloaded.
@riverpod
Future<List<StudentsCourse>> studentsCourses(Ref ref) async {
  final profile = await _profile(ref);
  if (profile == null || profile.degree.isEmpty) return const [];
  final courses = await loadFromSource(
    ref,
    (s) => s.fetchStudentsCourses(
      degree: profile.degree,
      degreeType: profile.degreeType,
    ),
  );
  ref.keepAlive();
  return courses;
}

/// The course of the StudentiUniMi network named like [courseName], null
/// if it has none.
@riverpod
Future<StudentsCourse?> studentsCourse(Ref ref, String courseName) async =>
    matchStudentsCourse(
      await ref.watch(studentsCoursesProvider.future),
      courseName,
    );

/// The year of [years] to show first for [course]: the one of the exam for
/// a passed exam, else the current one; the closest earlier one when the
/// catalog doesn't have it yet.
int initialTeachingYear(List<int> years, CourseRef course, {DateTime? now}) {
  final wanted = academicEndYear(course.takenOn ?? now ?? DateTime.now());
  if (years.isEmpty || years.contains(wanted)) return wanted;
  final sorted = [...years]..sort((a, b) => b.compareTo(a));
  return sorted.firstWhere((y) => y <= wanted, orElse: () => sorted.last);
}

/// The student's profile, null when it can't be loaded: the course page
/// works without it, only less precisely.
Future<ProfileData?> _profile(Ref ref) async {
  try {
    return (await ref.watch(studentControllerProvider.future)).profile;
  } catch (_) {
    return null;
  }
}
