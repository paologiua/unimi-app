import 'dart:typed_data';

import 'package:unimi_app/models/confirmed_registration.dart';
import 'package:unimi_app/models/exam_session.dart';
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

  /// The exams of the study plan not passed yet, with their sessions.
  /// Read only: never registers for a session.
  /// Throws [SessionExpiredException] if the user must log in again.
  Future<List<PlanExam>> fetchPlanExams();

  /// The exams of the student's degree course not passed yet, without their
  /// sessions: those of the study plan and the others ("Esami del tuo corso
  /// di studio"), each sorted by name.
  /// Throws [SessionExpiredException] if the user must log in again.
  Future<({List<PlanExam> plan, List<PlanExam> others})> fetchDegreeExams();

  /// The sessions of the exam with [examCode], an exam of the study plan or
  /// of the degree course, with their details (registration window, time,
  /// place). Empty if the exam isn't found.
  Future<List<ExamSession>> fetchExamSessions(String examCode);

  /// The exam sessions the student has registered for, with their summary
  /// (time, place, confirmation code). Read only.
  /// Throws [SessionExpiredException] if the user must log in again.
  Future<List<ConfirmedRegistration>> fetchConfirmedRegistrations();

  /// The PDF receipt of the registration to the session of the exam with
  /// [examCode] on [date] (dd/MM/yyyy).
  /// Throws [StateError] if the registration or its receipt isn't found.
  Future<Uint8List> fetchRegistrationReceipt(String examCode, String date);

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
