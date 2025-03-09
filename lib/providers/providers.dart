import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unimi_app/repository/unimi_repository.dart';

// Provider per ApiService
final unimiRepositoryProvider = Provider<UnimiRepository>((ref) {
  return UnimiRepository();
});
