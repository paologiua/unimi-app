import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';

/// Runs [load] on the data source, sending the user back to the login if
/// the single sign-on has expired.
Future<T> loadFromSource<T>(
  Ref ref,
  Future<T> Function(UnimiDataSource source) load,
) async {
  final auth = ref.read(authControllerProvider.notifier);
  try {
    return await load(ref.read(unimiDataSourceProvider));
  } on SessionExpiredException {
    auth.sessionExpired();
    rethrow;
  }
}
