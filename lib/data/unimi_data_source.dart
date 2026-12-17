import 'package:unimi_app/models/notice.dart';
import 'package:unimi_app/models/student_data.dart';

/// Where the app gets the student's data from.
///
/// Today this is implemented by scraping the unimia portal
/// ([ScrapingUnimiDataSource]); a future implementation can talk to dedicated
/// APIs without any change to controllers or screens.
abstract interface class UnimiDataSource {
  /// Tries to reuse a saved session. Returns true if it is still valid.
  Future<bool> restoreSession();

  /// Throws [InvalidCredentialsException] if the credentials are rejected.
  Future<void> login(String username, String password);

  /// Throws [SessionExpiredException] if the user must log in again.
  Future<StudentData> fetchStudentData();

  /// The full text of a notice. [url] must be a page on https://www.unimi.it.
  /// Throws [ArgumentError] for any other URL.
  Future<NoticeDetail> fetchNotice(String url);

  Future<void> logout();
}

class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException({
    this.title = 'Errore',
    this.message = 'Si è verificato un errore imprevisto',
  });

  final String title;
  final String message;

  @override
  String toString() => 'InvalidCredentialsException: $title - $message';
}

class SessionExpiredException implements Exception {
  const SessionExpiredException();

  @override
  String toString() => 'SessionExpiredException';
}
