import 'dart:convert';
import 'dart:typed_data';

import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/models/career_data.dart';
import 'package:unimi_app/models/confirmed_registration.dart';
import 'package:unimi_app/models/curriculum_data.dart';
import 'package:unimi_app/models/exam_booking.dart';
import 'package:unimi_app/models/exam_session.dart';
import 'package:unimi_app/models/fees.dart';
import 'package:unimi_app/models/last_exam.dart';
import 'package:unimi_app/models/notice.dart';
import 'package:unimi_app/models/profile_data.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/models/student_status.dart';
import 'package:unimi_app/models/transcript.dart';
import 'package:unimi_app/models/uni_event.dart';

/// In-memory [UnimiDataSource] with invented data, for tests.
class FakeUnimiDataSource implements UnimiDataSource {
  FakeUnimiDataSource({this.hasSavedSession = false, StudentData? student})
    : student = student ?? sampleStudent;

  /// What [fetchStudentData] returns.
  final StudentData student;

  static const validUsername = 'mario.rossi@studenti.unimi.it';
  static const validPassword = 'password123';

  bool hasSavedSession;
  bool sessionExpired = false;
  int fetchCount = 0;

  @override
  Future<bool> restoreSession() async => hasSavedSession;

  @override
  Future<void> login(String username, String password) async {
    if (username != validUsername || password != validPassword) {
      throw const InvalidCredentialsException(
        title: 'Credenziali non valide',
        message: 'Controlla email e password',
      );
    }
    hasSavedSession = true;
  }

  @override
  Future<StudentData> fetchStudentData() async {
    fetchCount++;
    if (sessionExpired) throw const SessionExpiredException();
    return student;
  }

  /// URLs passed to [fetchNotice].
  final fetchedNotices = <String>[];

  @override
  Future<NoticeDetail> fetchNotice(String url) async {
    fetchedNotices.add(url);
    return const NoticeDetail(
      title: 'Graduatoria borse di studio',
      date: 'Venerdì, 4 Dicembre, 2026',
      paragraphs: [
        'Sono state pubblicate le graduatorie definitive.',
        "L'esito è disponibile nello Sportello online.",
      ],
    );
  }

  /// What [fetchPlanExams] returns.
  List<PlanExam> planExams = samplePlanExams;

  /// The exams of the degree course outside the plan, for
  /// [fetchDegreeExams].
  List<PlanExam> otherDegreeExams = sampleOtherDegreeExams;

  @override
  Future<({List<PlanExam> plan, List<PlanExam> others})>
  fetchDegreeExams() async {
    if (sessionExpired) throw const SessionExpiredException();
    return (
      plan: [
        for (final e in planExams)
          PlanExam(code: e.code, name: e.name, credits: e.credits),
      ],
      others: otherDegreeExams,
    );
  }

  /// Codes passed to [fetchExamSessions].
  final fetchedSessions = <String>[];

  @override
  Future<List<PlanExam>> fetchPlanExams() async {
    if (sessionExpired) throw const SessionExpiredException();
    return planExams;
  }

  @override
  Future<List<ExamSession>> fetchExamSessions(String examCode) async {
    fetchedSessions.add(examCode);
    final exam = planExams.where((e) => e.code == examCode).firstOrNull;
    return [
      for (final session in exam?.sessions ?? const <ExamSession>[])
        session.withDetail(
          opensOn: '01/12/2026',
          closesOn: '01/01/2027',
          time: '14:30',
          place: 'Aula Magna',
          type: 'Appello',
          closedReason: session.canRegister
              ? ''
              : "L'appello non è aperto alle iscrizioni in questo momento.",
        ),
    ];
  }

  /// What [fetchConfirmedRegistrations] returns.
  List<ConfirmedRegistration> registrations = sampleRegistrations;

  @override
  Future<List<ConfirmedRegistration>> fetchConfirmedRegistrations() async {
    if (sessionExpired) throw const SessionExpiredException();
    return registrations;
  }

  /// (code, date) pairs passed to [fetchRegistrationReceipt].
  final fetchedReceipts = <(String, String)>[];

  @override
  Future<Uint8List> fetchRegistrationReceipt(
    String examCode,
    String date,
  ) async {
    fetchedReceipts.add((examCode, date));
    return Uint8List.fromList(utf8.encode('%PDF-1.4 fake'));
  }

  @override
  Future<void> logout() async => hasSavedSession = false;
}

const sampleRegistrations = [
  ConfirmedRegistration(
    code: 'F1X04',
    course: 'BASI DI DATI',
    date: '20/01/2099',
    credits: '6',
    time: '09:30',
    kind: 'Scritto',
    type: 'Appello',
    president: 'NERI GIULIA',
    place: 'Aula Omega',
    position: '3',
    confirmationCode: '1A23BCDEF4-56GH',
  ),
];

const sampleOtherDegreeExams = [
  PlanExam(code: 'F1X09', name: 'COMPUTER VISION', credits: '6'),
  PlanExam(code: 'F1X10', name: 'INFORMATICA TEORICA', credits: '6'),
];

const samplePlanExams = [
  PlanExam(
    code: 'F1X01',
    name: 'ALGORITMI AVANZATI',
    credits: '6',
    sessions: [
      ExamSession(
        date: '08/01/2099',
        kind: 'ORALE',
        president: 'BIANCHI LUCA',
        canRegister: true,
      ),
      ExamSession(date: '29/03/2099', kind: 'ORALE', president: 'BIANCHI LUCA'),
    ],
  ),
  PlanExam(
    code: 'F1X02',
    name: 'SISTEMI DISTRIBUITI',
    credits: '6',
    sessions: [
      ExamSession(date: '30/03/2099', kind: 'SCRITTO', president: 'VERDI ANNA'),
    ],
  ),
  PlanExam(code: 'F1X03', name: 'CRITTOGRAFIA', credits: '3'),
];

final sampleStudent = StudentData(
  profile: ProfileData(
    name: 'Mario Rossi',
    degreeType: 'Laurea Magistrale',
    degree: 'Informatica',
    year: 2,
    entryType: 'Tempo pieno',
    serialNumber: '123456',
    lastEnrolmentYear: '2026/2027',
    residence: 'Milano',
    residencePhoneNumber: '',
    domicile: 'Milano',
    domicilePhoneNumber: '',
    mobilePhoneNumber: '',
    email: 'mario.rossi@studenti.unimi.it',
  ),
  curriculum: [
    CurriculumData(code: 'X0001-', course: 'ALGORITMI AVANZATI', cfu: '6'),
    CurriculumData(code: 'X0002-', course: 'PROVA FINALE', cfu: '39'),
  ],
  career: CareerData(
    recordedExamsNumber: 5,
    votesAverage: 28.5,
    lastRecordedExam: LastRecordedExam(
      course: 'ALGORITMI AVANZATI',
      date: '15-02-2026',
      vote: '30',
    ),
    totalCfu: 42,
  ),
  transcript: const Transcript(
    exams: [
      RecordedExam(
        course: 'BASI DI DATI',
        sector: 'INF/01',
        vote: '27',
        date: '20-01-2026',
        cfu: 9,
      ),
      RecordedExam(
        course: 'ALGORITMI AVANZATI',
        sector: 'INF/01',
        vote: '30L',
        date: '15-02-2026',
        cfu: 6,
      ),
    ],
    weightedAverage: 28.2,
    totalCfu: 15,
  ),
  bookings: const [
    ExamBooking(
      course: 'RETI DI CALCOLATORI',
      date: '20/01/2027',
      time: '09:30',
      place: 'Aula 201',
    ),
  ],
  status: const StudentStatus(
    badge: 'Il tuo badge Carta La Statale è attivo per i servizi universitari.',
    partTime: 'Non risultano iscrizioni a tempo parziale.',
  ),
  fees: const Fees(
    academicYear: '2026 - 2027',
    items: [
      Fee(
        reason: 'CONTRIB. REGIONE LOMBARDIA',
        installment: '1',
        due: 140,
        paid: 140,
        paymentDate: '01-10-2026',
        toPay: 0,
      ),
      Fee(
        reason: 'CONTR.2 RATA',
        installment: '2',
        due: 200,
        paid: 0,
        toPay: 200,
      ),
    ],
    messages: ['Puoi pagare la seconda rata entro la scadenza 02/02/2027.'],
  ),
  events: const [
    UniEvent(
      title: 'Laboratorio di Robotica',
      date: '07/01/2027',
      place: 'Aula 3',
      registrationFrom: '12/10/2026',
      registrationTo: '09/11/2026',
    ),
  ],
  notices: const [
    Notice(
      title: 'Chiusura biblioteche',
      body: 'Le biblioteche resteranno chiuse il 24 dicembre.',
    ),
    Notice(
      title: 'Graduatoria borse',
      body: 'Sono state pubblicate le graduatorie.',
      url: 'https://www.unimi.it/it/archivio-avvisi/graduatoria',
    ),
    Notice(
      title: 'Proroga immatricolazioni',
      body: 'Le immatricolazioni sono prorogate.',
      date: '15/09/2026',
      links: [
        NoticeLink(
          label: 'Scopri di più',
          url: 'https://www.unimi.it/it/corsi',
        ),
        NoticeLink(
          label: 'Avviso proroga',
          url: 'https://www.unimi.it/files/avviso-proroga.pdf',
        ),
      ],
    ),
  ],
);
