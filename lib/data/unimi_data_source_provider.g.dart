// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unimi_data_source_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$unimiDataSourceHash() => r'755d33020b975247ecaf2e8cae71f4aafe2e177d';

/// The single place where the data source implementation is chosen.
/// Swap [ScrapingUnimiDataSource] for an API-based one here.
///
/// Copied from [unimiDataSource].
@ProviderFor(unimiDataSource)
final unimiDataSourceProvider = Provider<UnimiDataSource>.internal(
  unimiDataSource,
  name: r'unimiDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$unimiDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UnimiDataSourceRef = ProviderRef<UnimiDataSource>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
