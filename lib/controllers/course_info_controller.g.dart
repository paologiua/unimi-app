// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'course_info_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$teachingYearsHash() => r'177892987f0895192949fb7126a1b0524b96a68f';

/// The academic years of the teaching catalog, by their last year, most
/// recent first. Kept once downloaded.
///
/// Copied from [teachingYears].
@ProviderFor(teachingYears)
final teachingYearsProvider = AutoDisposeFutureProvider<List<int>>.internal(
  teachingYears,
  name: r'teachingYearsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$teachingYearsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TeachingYearsRef = AutoDisposeFutureProviderRef<List<int>>;
String _$courseInfoHash() => r'7199b44c0549904a58619258cbe1b5f097b01df3';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// The page of [course] in the academic year ending [endYear], null if the
/// catalog of that year doesn't have it. Kept once downloaded: one request
/// per year, only for the years the student opens.
///
/// Copied from [courseInfo].
@ProviderFor(courseInfo)
const courseInfoProvider = CourseInfoFamily();

/// The page of [course] in the academic year ending [endYear], null if the
/// catalog of that year doesn't have it. Kept once downloaded: one request
/// per year, only for the years the student opens.
///
/// Copied from [courseInfo].
class CourseInfoFamily extends Family<AsyncValue<CourseInfo?>> {
  /// The page of [course] in the academic year ending [endYear], null if the
  /// catalog of that year doesn't have it. Kept once downloaded: one request
  /// per year, only for the years the student opens.
  ///
  /// Copied from [courseInfo].
  const CourseInfoFamily();

  /// The page of [course] in the academic year ending [endYear], null if the
  /// catalog of that year doesn't have it. Kept once downloaded: one request
  /// per year, only for the years the student opens.
  ///
  /// Copied from [courseInfo].
  CourseInfoProvider call(CourseRef course, int endYear) {
    return CourseInfoProvider(course, endYear);
  }

  @override
  CourseInfoProvider getProviderOverride(
    covariant CourseInfoProvider provider,
  ) {
    return call(provider.course, provider.endYear);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'courseInfoProvider';
}

/// The page of [course] in the academic year ending [endYear], null if the
/// catalog of that year doesn't have it. Kept once downloaded: one request
/// per year, only for the years the student opens.
///
/// Copied from [courseInfo].
class CourseInfoProvider extends AutoDisposeFutureProvider<CourseInfo?> {
  /// The page of [course] in the academic year ending [endYear], null if the
  /// catalog of that year doesn't have it. Kept once downloaded: one request
  /// per year, only for the years the student opens.
  ///
  /// Copied from [courseInfo].
  CourseInfoProvider(CourseRef course, int endYear)
    : this._internal(
        (ref) => courseInfo(ref as CourseInfoRef, course, endYear),
        from: courseInfoProvider,
        name: r'courseInfoProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$courseInfoHash,
        dependencies: CourseInfoFamily._dependencies,
        allTransitiveDependencies: CourseInfoFamily._allTransitiveDependencies,
        course: course,
        endYear: endYear,
      );

  CourseInfoProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.course,
    required this.endYear,
  }) : super.internal();

  final CourseRef course;
  final int endYear;

  @override
  Override overrideWith(
    FutureOr<CourseInfo?> Function(CourseInfoRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CourseInfoProvider._internal(
        (ref) => create(ref as CourseInfoRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        course: course,
        endYear: endYear,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<CourseInfo?> createElement() {
    return _CourseInfoProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CourseInfoProvider &&
        other.course == course &&
        other.endYear == endYear;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, course.hashCode);
    hash = _SystemHash.combine(hash, endYear.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CourseInfoRef on AutoDisposeFutureProviderRef<CourseInfo?> {
  /// The parameter `course` of this provider.
  CourseRef get course;

  /// The parameter `endYear` of this provider.
  int get endYear;
}

class _CourseInfoProviderElement
    extends AutoDisposeFutureProviderElement<CourseInfo?>
    with CourseInfoRef {
  _CourseInfoProviderElement(super.provider);

  @override
  CourseRef get course => (origin as CourseInfoProvider).course;
  @override
  int get endYear => (origin as CourseInfoProvider).endYear;
}

String _$studentsCoursesHash() => r'11d8eeac337a0268e5ccbe4b5dc9e8a7e87a1ad4';

/// The courses of the student's degree course in the StudentiUniMi
/// network. Kept once downloaded.
///
/// Copied from [studentsCourses].
@ProviderFor(studentsCourses)
final studentsCoursesProvider =
    AutoDisposeFutureProvider<List<StudentsCourse>>.internal(
      studentsCourses,
      name: r'studentsCoursesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$studentsCoursesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StudentsCoursesRef = AutoDisposeFutureProviderRef<List<StudentsCourse>>;
String _$studentsCourseHash() => r'c6fdfa77f68445fd1da773944c0af2d58515ed95';

/// The course of the StudentiUniMi network named like [courseName], null
/// if it has none.
///
/// Copied from [studentsCourse].
@ProviderFor(studentsCourse)
const studentsCourseProvider = StudentsCourseFamily();

/// The course of the StudentiUniMi network named like [courseName], null
/// if it has none.
///
/// Copied from [studentsCourse].
class StudentsCourseFamily extends Family<AsyncValue<StudentsCourse?>> {
  /// The course of the StudentiUniMi network named like [courseName], null
  /// if it has none.
  ///
  /// Copied from [studentsCourse].
  const StudentsCourseFamily();

  /// The course of the StudentiUniMi network named like [courseName], null
  /// if it has none.
  ///
  /// Copied from [studentsCourse].
  StudentsCourseProvider call(String courseName) {
    return StudentsCourseProvider(courseName);
  }

  @override
  StudentsCourseProvider getProviderOverride(
    covariant StudentsCourseProvider provider,
  ) {
    return call(provider.courseName);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'studentsCourseProvider';
}

/// The course of the StudentiUniMi network named like [courseName], null
/// if it has none.
///
/// Copied from [studentsCourse].
class StudentsCourseProvider
    extends AutoDisposeFutureProvider<StudentsCourse?> {
  /// The course of the StudentiUniMi network named like [courseName], null
  /// if it has none.
  ///
  /// Copied from [studentsCourse].
  StudentsCourseProvider(String courseName)
    : this._internal(
        (ref) => studentsCourse(ref as StudentsCourseRef, courseName),
        from: studentsCourseProvider,
        name: r'studentsCourseProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$studentsCourseHash,
        dependencies: StudentsCourseFamily._dependencies,
        allTransitiveDependencies:
            StudentsCourseFamily._allTransitiveDependencies,
        courseName: courseName,
      );

  StudentsCourseProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.courseName,
  }) : super.internal();

  final String courseName;

  @override
  Override overrideWith(
    FutureOr<StudentsCourse?> Function(StudentsCourseRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: StudentsCourseProvider._internal(
        (ref) => create(ref as StudentsCourseRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        courseName: courseName,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<StudentsCourse?> createElement() {
    return _StudentsCourseProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentsCourseProvider && other.courseName == courseName;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, courseName.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin StudentsCourseRef on AutoDisposeFutureProviderRef<StudentsCourse?> {
  /// The parameter `courseName` of this provider.
  String get courseName;
}

class _StudentsCourseProviderElement
    extends AutoDisposeFutureProviderElement<StudentsCourse?>
    with StudentsCourseRef {
  _StudentsCourseProviderElement(super.provider);

  @override
  String get courseName => (origin as StudentsCourseProvider).courseName;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
