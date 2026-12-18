import 'dart:typed_data';

import 'package:unimi_app/models/confirmed_registration.dart';
import 'package:unimi_app/models/course_info.dart';
import 'package:unimi_app/models/exam_session.dart';
import 'package:unimi_app/models/library.dart';
import 'package:unimi_app/models/notice.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/models/timetable.dart';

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

  /// The libraries with their reading rooms and the QR access pass, from
  /// the library booking portal (prenotabiblio.sba.unimi.it).
  Future<LibraryCatalog> fetchLibraryCatalog();

  /// The days from today on with free times for a booking of [duration] in
  /// [room].
  /// Throws [SessionExpiredException] if the user must log in again.
  Future<List<DateTime>> fetchLibraryDays(LibraryRoom room, Duration duration);

  /// The times of [day] at which a booking of [duration] in [room] can start.
  Future<List<LibrarySlot>> fetchLibrarySlots(
    LibraryRoom room,
    DateTime day,
    Duration duration,
  );

  /// Books a seat at [slot]. [recaptchaToken] is the answer to the portal's
  /// reCAPTCHA. Throws [LibraryBookingException] if the portal refuses.
  Future<LibraryReservation> bookLibrarySeat(
    LibrarySlot slot, {
    required String recaptchaToken,
  });

  /// A QR access pass, valid today until closing time, for the libraries
  /// with free access, for whoever has no Carta La Statale.
  Future<LibraryReservation> createLibraryAccessPass(
    LibraryRoom pass, {
    required String recaptchaToken,
  });

  /// The bookings of the student, newest first.
  Future<List<LibraryReservation>> fetchLibraryReservations();

  /// [reservation] with its QR code.
  Future<LibraryReservation> fetchLibraryReservationDetail(
    LibraryReservation reservation,
  );

  Future<void> cancelLibraryReservation(LibraryReservation reservation);

  /// The PDF of [reservation]. Throws [StateError] if it isn't a PDF.
  Future<Uint8List> fetchLibraryReservationPdf(LibraryReservation reservation);

  /// Every teaching with a lesson timetable in the current academic year,
  /// from the public timetable portal (orari.unimi.it), sorted by name.
  Future<List<TimetableCourse>> fetchTimetableCourses();

  /// Every lesson of the current academic year of the courses with
  /// [courseIds] ([TimetableCourse.id]), by start.
  Future<List<Lesson>> fetchLessons(List<String> courseIds);

  /// The academic years of the teaching catalog of www.unimi.it, by their
  /// last year (2027 for 2026/2027), most recent first.
  Future<List<int>> fetchTeachingYears();

  /// The teachings of the academic year ending [endYear] whose name
  /// contains [query], from the catalog of www.unimi.it.
  Future<List<TeachingHit>> searchTeachings(int endYear, String query);

  /// The teaching with the timetable portal [code] ([Lesson.courseCode]) in
  /// the academic year ending [endYear], null if there is none.
  Future<CourseInfo?> fetchTeachingByCode(int endYear, String code);

  /// The teaching page at [url] ([TeachingHit.url]), a page of
  /// www.unimi.it. Throws [ArgumentError] for any other URL.
  Future<CourseInfo> fetchTeaching(String url);

  /// The courses of the degree course named [degree] in the StudentiUniMi
  /// network, with their Telegram groups. [degreeType] is unimia's "Tipo di
  /// corso". Empty if the network doesn't have the degree.
  Future<List<StudentsCourse>> fetchStudentsCourses({
    required String degree,
    required String degreeType,
  });

  Future<void> logout();
}

/// The library booking portal refused a request, with a message for the
/// user.
class LibraryBookingException implements Exception {
  const LibraryBookingException(this.message);

  final String message;

  @override
  String toString() => 'LibraryBookingException: $message';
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
