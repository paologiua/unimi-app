// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$noticeDetailHash() => r'cb73249354e5c62bd2a7b397d105e81434302987';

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

/// The full text of the notice at [url], downloaded while its page is open.
///
/// Copied from [noticeDetail].
@ProviderFor(noticeDetail)
const noticeDetailProvider = NoticeDetailFamily();

/// The full text of the notice at [url], downloaded while its page is open.
///
/// Copied from [noticeDetail].
class NoticeDetailFamily extends Family<AsyncValue<NoticeDetail>> {
  /// The full text of the notice at [url], downloaded while its page is open.
  ///
  /// Copied from [noticeDetail].
  const NoticeDetailFamily();

  /// The full text of the notice at [url], downloaded while its page is open.
  ///
  /// Copied from [noticeDetail].
  NoticeDetailProvider call(String url) {
    return NoticeDetailProvider(url);
  }

  @override
  NoticeDetailProvider getProviderOverride(
    covariant NoticeDetailProvider provider,
  ) {
    return call(provider.url);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'noticeDetailProvider';
}

/// The full text of the notice at [url], downloaded while its page is open.
///
/// Copied from [noticeDetail].
class NoticeDetailProvider extends AutoDisposeFutureProvider<NoticeDetail> {
  /// The full text of the notice at [url], downloaded while its page is open.
  ///
  /// Copied from [noticeDetail].
  NoticeDetailProvider(String url)
    : this._internal(
        (ref) => noticeDetail(ref as NoticeDetailRef, url),
        from: noticeDetailProvider,
        name: r'noticeDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$noticeDetailHash,
        dependencies: NoticeDetailFamily._dependencies,
        allTransitiveDependencies:
            NoticeDetailFamily._allTransitiveDependencies,
        url: url,
      );

  NoticeDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.url,
  }) : super.internal();

  final String url;

  @override
  Override overrideWith(
    FutureOr<NoticeDetail> Function(NoticeDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: NoticeDetailProvider._internal(
        (ref) => create(ref as NoticeDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        url: url,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<NoticeDetail> createElement() {
    return _NoticeDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is NoticeDetailProvider && other.url == url;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, url.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin NoticeDetailRef on AutoDisposeFutureProviderRef<NoticeDetail> {
  /// The parameter `url` of this provider.
  String get url;
}

class _NoticeDetailProviderElement
    extends AutoDisposeFutureProviderElement<NoticeDetail>
    with NoticeDetailRef {
  _NoticeDetailProviderElement(super.provider);

  @override
  String get url => (origin as NoticeDetailProvider).url;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
