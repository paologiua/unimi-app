// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$studentControllerHash() => r'c3bd6047a76585ef6485923f22635128b9048258';

/// The logged-in student's data. Reloads when the session changes.
///
/// Copied from [StudentController].
@ProviderFor(StudentController)
final studentControllerProvider =
    AsyncNotifierProvider<StudentController, StudentData>.internal(
      StudentController.new,
      name: r'studentControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$studentControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$StudentController = AsyncNotifier<StudentData>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
