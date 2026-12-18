import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';
import 'package:unimi_app/models/confirmed_registration.dart';
import 'package:unimi_app/models/exam_session.dart';

part 'exam_sessions_controller.g.dart';

/// The exams of the study plan still to take, with their sessions.
@riverpod
Future<List<PlanExam>> planExams(Ref ref) =>
    _load(ref, (source) => source.fetchPlanExams());

/// The exams of the degree course not passed yet: in the plan and not.
@riverpod
Future<({List<PlanExam> plan, List<PlanExam> others})> degreeExams(Ref ref) =>
    _load(ref, (source) => source.fetchDegreeExams());

/// The sessions of one exam, with registration window, time and place.
@riverpod
Future<List<ExamSession>> examSessions(Ref ref, String examCode) =>
    _load(ref, (source) => source.fetchExamSessions(examCode));

/// The exam sessions the student has registered for, with their summary.
@riverpod
Future<List<ConfirmedRegistration>> confirmedRegistrations(Ref ref) =>
    _load(ref, (source) => source.fetchConfirmedRegistrations());

/// The PDF receipt of a registration, downloaded while it is shown.
@riverpod
Future<Uint8List> registrationReceipt(Ref ref, String examCode, String date) =>
    _load(ref, (source) => source.fetchRegistrationReceipt(examCode, date));

/// Sends the user back to the login if the single sign-on has expired.
Future<T> _load<T>(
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
