import 'package:flutter_test/flutter_test.dart';
import 'package:unimi_app/controllers/course_info_controller.dart';
import 'package:unimi_app/features/course_info/course_info_format.dart';
import 'package:unimi_app/models/course_info.dart';

TeachingHit _hit(String title, String url, List<String> degrees) =>
    TeachingHit(title: title, url: url, degreeCourses: degrees);

void main() {
  group('pickTeaching', () {
    final hits = [
      _hit("Algoritmi e complessita'", 'physics', [
        "Fisica (Classe L-30)-immatricolati nell'a.a. 2026/2027",
      ]),
      _hit("Algoritmi e complessita'", 'cohort-2025', [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26",
      ]),
      _hit("Algoritmi e complessita'", 'cohort-2026', [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2026/2027",
      ]),
      _hit('Algoritmi e complessità (modulo avanzato)', 'module', [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2026/2027",
      ]),
    ];

    test('prefers the degree course and the cohort of the student', () {
      final hit = pickTeaching(
        hits,
        "ALGORITMI E COMPLESSITA'",
        degree: 'INFORMATICA',
        enrolledIn: 2025,
      );
      expect(hit?.url, 'cohort-2025');
    });

    test('understands the degree course as unimia writes it', () {
      final hit = pickTeaching(
        hits,
        "ALGORITMI E COMPLESSITA'",
        degree:
            'Informatica (classe lm-18) (codice F94, classe LM-18 - '
            'Informatica)',
        enrolledIn: 2026,
      );
      expect(hit?.url, 'cohort-2026');
    });

    test('takes the first row of the degree without a known cohort', () {
      expect(
        pickTeaching(
          hits,
          'Algoritmi e complessità',
          degree: 'Informatica',
        )?.url,
        'cohort-2025',
      );
    });

    test('falls back to any row with the same name', () {
      expect(
        pickTeaching(hits, 'Algoritmi e complessità', degree: 'Chimica')?.url,
        'physics',
      );
    });

    test('matches a cohort range', () {
      final hit = pickTeaching(
        [
          _hit('Basi di dati', 'old', [
            "Informatica (Classe LM-18)-immatricolati dall'a.a. 2014/2015 "
                'al 2024/2025',
          ]),
          _hit('Basi di dati', 'new', [
            "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26",
          ]),
        ],
        'BASI DI DATI',
        degree: 'INFORMATICA',
        enrolledIn: 2020,
      );
      expect(hit?.url, 'old');
    });

    test('accepts a slightly different name only when nothing else is '
        'found', () {
      expect(
        pickTeaching([hits.last], 'Algoritmi e complessità avanzati')?.url,
        'module',
      );
      expect(pickTeaching(hits, 'Algoritmi e complessità avanzati'), isNull);
      expect(pickTeaching(const [], 'Basi di dati'), isNull);
    });
  });

  test('cohortYears reads single years and ranges', () {
    expect(cohortYears("Informatica-immatricolati nell'a.a. 2025/26"), (
      2025,
      2025,
    ));
    expect(
      cohortYears(
        "Informatica-immatricolati dall'a.a. 2014/2015 fino al 2024/25",
      ),
      (2014, 2024),
    );
    expect(cohortYears('Informatica (Classe LM-18)'), isNull);
  });

  test('plainDegreeName drops what follows the name', () {
    expect(
      plainDegreeName(
        'Informatica (classe lm-18) (codice F94, classe LM-18 - Informatica)',
      ),
      'Informatica',
    );
    expect(plainDegreeName('Informatica musicale'), 'Informatica musicale');
  });

  test('degreeKey keeps only the degree course name', () {
    expect(
      degreeKey("Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26"),
      'INFORMATICA',
    );
    expect(
      degreeKey('Scienze e tecnologie della comunicazione musicale'),
      'SCIENZE E TECNOLOGIE DELLA COMUNICAZIONE MUSICALE',
    );
  });

  test('teachingQuery drops the edition and accents written as '
      'apostrophes', () {
    expect(
      teachingQuery("ALGORITMI E COMPLESSITA'"),
      'ALGORITMI E COMPLESSITA',
    );
    expect(teachingQuery('BASI DI DATI Ediz: Cognomi A-L'), 'BASI DI DATI');
    expect(teachingQuery("Storia dell'arte"), "Storia dell'arte");
  });

  test('academic years go from September to August', () {
    expect(academicEndYear(DateTime(2026, 12, 18)), 2027);
    expect(academicEndYear(DateTime(2026, 9, 1)), 2027);
    expect(academicEndYear(DateTime(2026, 7, 10)), 2026);
    expect(academicYearLabel(2027), '2026/27');
    expect(enrolmentYear(2, 2027), 2025);
    expect(enrolmentYear(0, 2027), isNull);
  });

  test('studentsDegreeType maps unimia degree types', () {
    expect(studentsDegreeType('Laurea Magistrale'), 'M');
    expect(studentsDegreeType('Laurea Magistrale a ciclo unico'), 'C');
    expect(studentsDegreeType('Laurea Triennale'), 'B');
    expect(studentsDegreeType('Laurea'), 'B');
    expect(studentsDegreeType(''), '');
  });

  test('matchStudentsCourse compares names loosely', () {
    const courses = [
      StudentsCourse(name: 'Algoritmi e complessità'),
      StudentsCourse(name: 'Heuristic algorithms'),
    ];
    expect(
      matchStudentsCourse(courses, "ALGORITMI E COMPLESSITA'")?.name,
      'Algoritmi e complessità',
    );
    expect(
      matchStudentsCourse(courses, 'HEURISTICS ALGORITHMS')?.name,
      'Heuristic algorithms',
    );
    expect(matchStudentsCourse(courses, 'Basi di dati'), isNull);
  });

  group('initialTeachingYear', () {
    const years = [2027, 2026, 2025];
    final now = DateTime(2026, 12, 18);

    test('is the current year', () {
      expect(
        initialTeachingYear(years, const CourseRef(name: 'X'), now: now),
        2027,
      );
    });

    test('is the year of a passed exam', () {
      expect(
        initialTeachingYear(
          years,
          CourseRef(name: 'X', takenOn: DateTime(2025, 2, 10)),
          now: now,
        ),
        2025,
      );
    });

    test('is the closest earlier year the catalog has', () {
      expect(
        initialTeachingYear(
          const [2026, 2025],
          const CourseRef(name: 'X'),
          now: now,
        ),
        2026,
      );
      expect(
        initialTeachingYear(
          years,
          CourseRef(name: 'X', takenOn: DateTime(2019, 2, 10)),
          now: now,
        ),
        2025,
      );
    });
  });

  test('prettyCourseName writes accents and sentence case', () {
    expect(
      prettyCourseName("ALGORITMI E COMPLESSITA'"),
      'Algoritmi e complessità',
    );
    expect(
      prettyCourseName("Algoritmi e complessita'"),
      'Algoritmi e complessità',
    );
    expect(
      withAccents("Storia dell'arte e perche'."),
      "Storia dell'arte e perchè.",
    );
  });
}
