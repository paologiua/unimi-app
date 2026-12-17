import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/models/career_data.dart';
import 'package:unimi_app/models/curriculum_data.dart';
import 'package:unimi_app/models/last_exam.dart';
import 'package:unimi_app/models/profile_data.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/models/transcript.dart';

/// In-memory [UnimiDataSource] with invented data, for tests.
class FakeUnimiDataSource implements UnimiDataSource {
  FakeUnimiDataSource({this.hasSavedSession = false});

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
    return sampleStudent;
  }

  @override
  Future<void> logout() async => hasSavedSession = false;
}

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
);
