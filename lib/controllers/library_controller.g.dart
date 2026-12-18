// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$libraryCatalogHash() => r'afb8f0a3560e99ebab87015348d970fe27ebeccd';

/// The libraries with their reading rooms and the QR access pass.
///
/// Copied from [libraryCatalog].
@ProviderFor(libraryCatalog)
final libraryCatalogProvider =
    AutoDisposeFutureProvider<LibraryCatalog>.internal(
      libraryCatalog,
      name: r'libraryCatalogProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$libraryCatalogHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LibraryCatalogRef = AutoDisposeFutureProviderRef<LibraryCatalog>;
String _$libraryDaysHash() => r'06bb35925e560fa8f0a700f995f187c377e88f51';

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

/// The days with free times for a booking of [duration] in [room].
///
/// Copied from [libraryDays].
@ProviderFor(libraryDays)
const libraryDaysProvider = LibraryDaysFamily();

/// The days with free times for a booking of [duration] in [room].
///
/// Copied from [libraryDays].
class LibraryDaysFamily extends Family<AsyncValue<List<DateTime>>> {
  /// The days with free times for a booking of [duration] in [room].
  ///
  /// Copied from [libraryDays].
  const LibraryDaysFamily();

  /// The days with free times for a booking of [duration] in [room].
  ///
  /// Copied from [libraryDays].
  LibraryDaysProvider call(LibraryRoom room, Duration duration) {
    return LibraryDaysProvider(room, duration);
  }

  @override
  LibraryDaysProvider getProviderOverride(
    covariant LibraryDaysProvider provider,
  ) {
    return call(provider.room, provider.duration);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'libraryDaysProvider';
}

/// The days with free times for a booking of [duration] in [room].
///
/// Copied from [libraryDays].
class LibraryDaysProvider extends AutoDisposeFutureProvider<List<DateTime>> {
  /// The days with free times for a booking of [duration] in [room].
  ///
  /// Copied from [libraryDays].
  LibraryDaysProvider(LibraryRoom room, Duration duration)
    : this._internal(
        (ref) => libraryDays(ref as LibraryDaysRef, room, duration),
        from: libraryDaysProvider,
        name: r'libraryDaysProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$libraryDaysHash,
        dependencies: LibraryDaysFamily._dependencies,
        allTransitiveDependencies: LibraryDaysFamily._allTransitiveDependencies,
        room: room,
        duration: duration,
      );

  LibraryDaysProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.room,
    required this.duration,
  }) : super.internal();

  final LibraryRoom room;
  final Duration duration;

  @override
  Override overrideWith(
    FutureOr<List<DateTime>> Function(LibraryDaysRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LibraryDaysProvider._internal(
        (ref) => create(ref as LibraryDaysRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        room: room,
        duration: duration,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<DateTime>> createElement() {
    return _LibraryDaysProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryDaysProvider &&
        other.room == room &&
        other.duration == duration;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, room.hashCode);
    hash = _SystemHash.combine(hash, duration.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LibraryDaysRef on AutoDisposeFutureProviderRef<List<DateTime>> {
  /// The parameter `room` of this provider.
  LibraryRoom get room;

  /// The parameter `duration` of this provider.
  Duration get duration;
}

class _LibraryDaysProviderElement
    extends AutoDisposeFutureProviderElement<List<DateTime>>
    with LibraryDaysRef {
  _LibraryDaysProviderElement(super.provider);

  @override
  LibraryRoom get room => (origin as LibraryDaysProvider).room;
  @override
  Duration get duration => (origin as LibraryDaysProvider).duration;
}

String _$librarySlotsHash() => r'55ae27ec7ddf5e1c6a7bebf2c02d6aad68e6fce9';

/// The times of [day] at which a booking of [duration] in [room] can start.
///
/// Copied from [librarySlots].
@ProviderFor(librarySlots)
const librarySlotsProvider = LibrarySlotsFamily();

/// The times of [day] at which a booking of [duration] in [room] can start.
///
/// Copied from [librarySlots].
class LibrarySlotsFamily extends Family<AsyncValue<List<LibrarySlot>>> {
  /// The times of [day] at which a booking of [duration] in [room] can start.
  ///
  /// Copied from [librarySlots].
  const LibrarySlotsFamily();

  /// The times of [day] at which a booking of [duration] in [room] can start.
  ///
  /// Copied from [librarySlots].
  LibrarySlotsProvider call(LibraryRoom room, DateTime day, Duration duration) {
    return LibrarySlotsProvider(room, day, duration);
  }

  @override
  LibrarySlotsProvider getProviderOverride(
    covariant LibrarySlotsProvider provider,
  ) {
    return call(provider.room, provider.day, provider.duration);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'librarySlotsProvider';
}

/// The times of [day] at which a booking of [duration] in [room] can start.
///
/// Copied from [librarySlots].
class LibrarySlotsProvider
    extends AutoDisposeFutureProvider<List<LibrarySlot>> {
  /// The times of [day] at which a booking of [duration] in [room] can start.
  ///
  /// Copied from [librarySlots].
  LibrarySlotsProvider(LibraryRoom room, DateTime day, Duration duration)
    : this._internal(
        (ref) => librarySlots(ref as LibrarySlotsRef, room, day, duration),
        from: librarySlotsProvider,
        name: r'librarySlotsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$librarySlotsHash,
        dependencies: LibrarySlotsFamily._dependencies,
        allTransitiveDependencies:
            LibrarySlotsFamily._allTransitiveDependencies,
        room: room,
        day: day,
        duration: duration,
      );

  LibrarySlotsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.room,
    required this.day,
    required this.duration,
  }) : super.internal();

  final LibraryRoom room;
  final DateTime day;
  final Duration duration;

  @override
  Override overrideWith(
    FutureOr<List<LibrarySlot>> Function(LibrarySlotsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LibrarySlotsProvider._internal(
        (ref) => create(ref as LibrarySlotsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        room: room,
        day: day,
        duration: duration,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<LibrarySlot>> createElement() {
    return _LibrarySlotsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LibrarySlotsProvider &&
        other.room == room &&
        other.day == day &&
        other.duration == duration;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, room.hashCode);
    hash = _SystemHash.combine(hash, day.hashCode);
    hash = _SystemHash.combine(hash, duration.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LibrarySlotsRef on AutoDisposeFutureProviderRef<List<LibrarySlot>> {
  /// The parameter `room` of this provider.
  LibraryRoom get room;

  /// The parameter `day` of this provider.
  DateTime get day;

  /// The parameter `duration` of this provider.
  Duration get duration;
}

class _LibrarySlotsProviderElement
    extends AutoDisposeFutureProviderElement<List<LibrarySlot>>
    with LibrarySlotsRef {
  _LibrarySlotsProviderElement(super.provider);

  @override
  LibraryRoom get room => (origin as LibrarySlotsProvider).room;
  @override
  DateTime get day => (origin as LibrarySlotsProvider).day;
  @override
  Duration get duration => (origin as LibrarySlotsProvider).duration;
}

String _$libraryReservationsHash() =>
    r'd0f8f6b278b683bc1170370c45420d2f993df22c';

/// The bookings of the student, newest first.
///
/// Copied from [libraryReservations].
@ProviderFor(libraryReservations)
final libraryReservationsProvider =
    AutoDisposeFutureProvider<List<LibraryReservation>>.internal(
      libraryReservations,
      name: r'libraryReservationsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$libraryReservationsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LibraryReservationsRef =
    AutoDisposeFutureProviderRef<List<LibraryReservation>>;
String _$libraryReservationDetailHash() =>
    r'8a1eacd459ab2ca54f64b73e1239ad0f47a3a7df';

/// [reservation] with its QR code.
///
/// Copied from [libraryReservationDetail].
@ProviderFor(libraryReservationDetail)
const libraryReservationDetailProvider = LibraryReservationDetailFamily();

/// [reservation] with its QR code.
///
/// Copied from [libraryReservationDetail].
class LibraryReservationDetailFamily
    extends Family<AsyncValue<LibraryReservation>> {
  /// [reservation] with its QR code.
  ///
  /// Copied from [libraryReservationDetail].
  const LibraryReservationDetailFamily();

  /// [reservation] with its QR code.
  ///
  /// Copied from [libraryReservationDetail].
  LibraryReservationDetailProvider call(LibraryReservation reservation) {
    return LibraryReservationDetailProvider(reservation);
  }

  @override
  LibraryReservationDetailProvider getProviderOverride(
    covariant LibraryReservationDetailProvider provider,
  ) {
    return call(provider.reservation);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'libraryReservationDetailProvider';
}

/// [reservation] with its QR code.
///
/// Copied from [libraryReservationDetail].
class LibraryReservationDetailProvider
    extends AutoDisposeFutureProvider<LibraryReservation> {
  /// [reservation] with its QR code.
  ///
  /// Copied from [libraryReservationDetail].
  LibraryReservationDetailProvider(LibraryReservation reservation)
    : this._internal(
        (ref) => libraryReservationDetail(
          ref as LibraryReservationDetailRef,
          reservation,
        ),
        from: libraryReservationDetailProvider,
        name: r'libraryReservationDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$libraryReservationDetailHash,
        dependencies: LibraryReservationDetailFamily._dependencies,
        allTransitiveDependencies:
            LibraryReservationDetailFamily._allTransitiveDependencies,
        reservation: reservation,
      );

  LibraryReservationDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.reservation,
  }) : super.internal();

  final LibraryReservation reservation;

  @override
  Override overrideWith(
    FutureOr<LibraryReservation> Function(LibraryReservationDetailRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LibraryReservationDetailProvider._internal(
        (ref) => create(ref as LibraryReservationDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        reservation: reservation,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<LibraryReservation> createElement() {
    return _LibraryReservationDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryReservationDetailProvider &&
        other.reservation == reservation;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, reservation.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LibraryReservationDetailRef
    on AutoDisposeFutureProviderRef<LibraryReservation> {
  /// The parameter `reservation` of this provider.
  LibraryReservation get reservation;
}

class _LibraryReservationDetailProviderElement
    extends AutoDisposeFutureProviderElement<LibraryReservation>
    with LibraryReservationDetailRef {
  _LibraryReservationDetailProviderElement(super.provider);

  @override
  LibraryReservation get reservation =>
      (origin as LibraryReservationDetailProvider).reservation;
}

String _$libraryReservationPdfHash() =>
    r'178a17b2bdc809bb6f19429b6f65e0ef49228470';

/// The PDF of [reservation], downloaded while it is shown.
///
/// Copied from [libraryReservationPdf].
@ProviderFor(libraryReservationPdf)
const libraryReservationPdfProvider = LibraryReservationPdfFamily();

/// The PDF of [reservation], downloaded while it is shown.
///
/// Copied from [libraryReservationPdf].
class LibraryReservationPdfFamily extends Family<AsyncValue<Uint8List>> {
  /// The PDF of [reservation], downloaded while it is shown.
  ///
  /// Copied from [libraryReservationPdf].
  const LibraryReservationPdfFamily();

  /// The PDF of [reservation], downloaded while it is shown.
  ///
  /// Copied from [libraryReservationPdf].
  LibraryReservationPdfProvider call(LibraryReservation reservation) {
    return LibraryReservationPdfProvider(reservation);
  }

  @override
  LibraryReservationPdfProvider getProviderOverride(
    covariant LibraryReservationPdfProvider provider,
  ) {
    return call(provider.reservation);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'libraryReservationPdfProvider';
}

/// The PDF of [reservation], downloaded while it is shown.
///
/// Copied from [libraryReservationPdf].
class LibraryReservationPdfProvider
    extends AutoDisposeFutureProvider<Uint8List> {
  /// The PDF of [reservation], downloaded while it is shown.
  ///
  /// Copied from [libraryReservationPdf].
  LibraryReservationPdfProvider(LibraryReservation reservation)
    : this._internal(
        (ref) =>
            libraryReservationPdf(ref as LibraryReservationPdfRef, reservation),
        from: libraryReservationPdfProvider,
        name: r'libraryReservationPdfProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$libraryReservationPdfHash,
        dependencies: LibraryReservationPdfFamily._dependencies,
        allTransitiveDependencies:
            LibraryReservationPdfFamily._allTransitiveDependencies,
        reservation: reservation,
      );

  LibraryReservationPdfProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.reservation,
  }) : super.internal();

  final LibraryReservation reservation;

  @override
  Override overrideWith(
    FutureOr<Uint8List> Function(LibraryReservationPdfRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LibraryReservationPdfProvider._internal(
        (ref) => create(ref as LibraryReservationPdfRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        reservation: reservation,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Uint8List> createElement() {
    return _LibraryReservationPdfProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryReservationPdfProvider &&
        other.reservation == reservation;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, reservation.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LibraryReservationPdfRef on AutoDisposeFutureProviderRef<Uint8List> {
  /// The parameter `reservation` of this provider.
  LibraryReservation get reservation;
}

class _LibraryReservationPdfProviderElement
    extends AutoDisposeFutureProviderElement<Uint8List>
    with LibraryReservationPdfRef {
  _LibraryReservationPdfProviderElement(super.provider);

  @override
  LibraryReservation get reservation =>
      (origin as LibraryReservationPdfProvider).reservation;
}

String _$libraryActionsHash() => r'6460c4e522f5340caf56c242af4e1d617b12d586';

/// What changes bookings: each action refreshes the lists it affects.
///
/// Copied from [LibraryActions].
@ProviderFor(LibraryActions)
final libraryActionsProvider =
    AutoDisposeNotifierProvider<LibraryActions, void>.internal(
      LibraryActions.new,
      name: r'libraryActionsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$libraryActionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$LibraryActions = AutoDisposeNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
