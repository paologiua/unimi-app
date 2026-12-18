// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam_sessions_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$planExamsHash() => r'011aea049681ea74ee74f7a4684d7539d3db979c';

/// The exams of the study plan still to take, with their sessions.
///
/// Copied from [planExams].
@ProviderFor(planExams)
final planExamsProvider = AutoDisposeFutureProvider<List<PlanExam>>.internal(
  planExams,
  name: r'planExamsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$planExamsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PlanExamsRef = AutoDisposeFutureProviderRef<List<PlanExam>>;
String _$degreeExamsHash() => r'930d4c823f4b31cebe75abff0bd3f02a8f8244aa';

/// The exams of the degree course not passed yet: in the plan and not.
///
/// Copied from [degreeExams].
@ProviderFor(degreeExams)
final degreeExamsProvider =
    AutoDisposeFutureProvider<
      ({List<PlanExam> plan, List<PlanExam> others})
    >.internal(
      degreeExams,
      name: r'degreeExamsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$degreeExamsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DegreeExamsRef =
    AutoDisposeFutureProviderRef<
      ({List<PlanExam> plan, List<PlanExam> others})
    >;
String _$examSessionsHash() => r'c67f6c24b1ee453bf6becfb91ecba27611cac2da';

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

/// The sessions of one exam, with registration window, time and place.
///
/// Copied from [examSessions].
@ProviderFor(examSessions)
const examSessionsProvider = ExamSessionsFamily();

/// The sessions of one exam, with registration window, time and place.
///
/// Copied from [examSessions].
class ExamSessionsFamily extends Family<AsyncValue<List<ExamSession>>> {
  /// The sessions of one exam, with registration window, time and place.
  ///
  /// Copied from [examSessions].
  const ExamSessionsFamily();

  /// The sessions of one exam, with registration window, time and place.
  ///
  /// Copied from [examSessions].
  ExamSessionsProvider call(String examCode) {
    return ExamSessionsProvider(examCode);
  }

  @override
  ExamSessionsProvider getProviderOverride(
    covariant ExamSessionsProvider provider,
  ) {
    return call(provider.examCode);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'examSessionsProvider';
}

/// The sessions of one exam, with registration window, time and place.
///
/// Copied from [examSessions].
class ExamSessionsProvider
    extends AutoDisposeFutureProvider<List<ExamSession>> {
  /// The sessions of one exam, with registration window, time and place.
  ///
  /// Copied from [examSessions].
  ExamSessionsProvider(String examCode)
    : this._internal(
        (ref) => examSessions(ref as ExamSessionsRef, examCode),
        from: examSessionsProvider,
        name: r'examSessionsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$examSessionsHash,
        dependencies: ExamSessionsFamily._dependencies,
        allTransitiveDependencies:
            ExamSessionsFamily._allTransitiveDependencies,
        examCode: examCode,
      );

  ExamSessionsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.examCode,
  }) : super.internal();

  final String examCode;

  @override
  Override overrideWith(
    FutureOr<List<ExamSession>> Function(ExamSessionsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ExamSessionsProvider._internal(
        (ref) => create(ref as ExamSessionsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        examCode: examCode,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<ExamSession>> createElement() {
    return _ExamSessionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ExamSessionsProvider && other.examCode == examCode;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, examCode.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ExamSessionsRef on AutoDisposeFutureProviderRef<List<ExamSession>> {
  /// The parameter `examCode` of this provider.
  String get examCode;
}

class _ExamSessionsProviderElement
    extends AutoDisposeFutureProviderElement<List<ExamSession>>
    with ExamSessionsRef {
  _ExamSessionsProviderElement(super.provider);

  @override
  String get examCode => (origin as ExamSessionsProvider).examCode;
}

String _$confirmedRegistrationsHash() =>
    r'4db9e37a106fbd8a4df722afe9da2a418247cdc4';

/// The exam sessions the student has registered for, with their summary.
///
/// Copied from [confirmedRegistrations].
@ProviderFor(confirmedRegistrations)
final confirmedRegistrationsProvider =
    AutoDisposeFutureProvider<List<ConfirmedRegistration>>.internal(
      confirmedRegistrations,
      name: r'confirmedRegistrationsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$confirmedRegistrationsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ConfirmedRegistrationsRef =
    AutoDisposeFutureProviderRef<List<ConfirmedRegistration>>;
String _$registrationReceiptHash() =>
    r'374b6010b032683c06c1189a7c3cb87cd65c25f5';

/// The PDF receipt of a registration, downloaded while it is shown.
///
/// Copied from [registrationReceipt].
@ProviderFor(registrationReceipt)
const registrationReceiptProvider = RegistrationReceiptFamily();

/// The PDF receipt of a registration, downloaded while it is shown.
///
/// Copied from [registrationReceipt].
class RegistrationReceiptFamily extends Family<AsyncValue<Uint8List>> {
  /// The PDF receipt of a registration, downloaded while it is shown.
  ///
  /// Copied from [registrationReceipt].
  const RegistrationReceiptFamily();

  /// The PDF receipt of a registration, downloaded while it is shown.
  ///
  /// Copied from [registrationReceipt].
  RegistrationReceiptProvider call(String examCode, String date) {
    return RegistrationReceiptProvider(examCode, date);
  }

  @override
  RegistrationReceiptProvider getProviderOverride(
    covariant RegistrationReceiptProvider provider,
  ) {
    return call(provider.examCode, provider.date);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'registrationReceiptProvider';
}

/// The PDF receipt of a registration, downloaded while it is shown.
///
/// Copied from [registrationReceipt].
class RegistrationReceiptProvider extends AutoDisposeFutureProvider<Uint8List> {
  /// The PDF receipt of a registration, downloaded while it is shown.
  ///
  /// Copied from [registrationReceipt].
  RegistrationReceiptProvider(String examCode, String date)
    : this._internal(
        (ref) =>
            registrationReceipt(ref as RegistrationReceiptRef, examCode, date),
        from: registrationReceiptProvider,
        name: r'registrationReceiptProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$registrationReceiptHash,
        dependencies: RegistrationReceiptFamily._dependencies,
        allTransitiveDependencies:
            RegistrationReceiptFamily._allTransitiveDependencies,
        examCode: examCode,
        date: date,
      );

  RegistrationReceiptProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.examCode,
    required this.date,
  }) : super.internal();

  final String examCode;
  final String date;

  @override
  Override overrideWith(
    FutureOr<Uint8List> Function(RegistrationReceiptRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: RegistrationReceiptProvider._internal(
        (ref) => create(ref as RegistrationReceiptRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        examCode: examCode,
        date: date,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Uint8List> createElement() {
    return _RegistrationReceiptProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is RegistrationReceiptProvider &&
        other.examCode == examCode &&
        other.date == date;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, examCode.hashCode);
    hash = _SystemHash.combine(hash, date.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin RegistrationReceiptRef on AutoDisposeFutureProviderRef<Uint8List> {
  /// The parameter `examCode` of this provider.
  String get examCode;

  /// The parameter `date` of this provider.
  String get date;
}

class _RegistrationReceiptProviderElement
    extends AutoDisposeFutureProviderElement<Uint8List>
    with RegistrationReceiptRef {
  _RegistrationReceiptProviderElement(super.provider);

  @override
  String get examCode => (origin as RegistrationReceiptProvider).examCode;
  @override
  String get date => (origin as RegistrationReceiptProvider).date;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
