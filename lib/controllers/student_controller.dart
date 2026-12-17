import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';
import 'package:unimi_app/models/student_data.dart';

part 'student_controller.g.dart';

/// The logged-in student's data. Reloads when the session changes.
@Riverpod(keepAlive: true)
class StudentController extends _$StudentController {
  @override
  Future<StudentData> build() async {
    final loggedIn = ref.watch(
      authControllerProvider.select(
        (auth) => auth.valueOrNull == AuthStatus.loggedIn,
      ),
    );
    if (!loggedIn) throw const SessionExpiredException();

    try {
      return await ref.read(unimiDataSourceProvider).fetchStudentData();
    } on SessionExpiredException {
      ref.read(authControllerProvider.notifier).sessionExpired();
      rethrow;
    }
  }

  /// Downloads the data again (pull-to-refresh).
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
