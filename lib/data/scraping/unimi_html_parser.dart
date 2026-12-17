import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/models/career_data.dart';
import 'package:unimi_app/models/curriculum_data.dart';
import 'package:unimi_app/models/last_exam.dart';
import 'package:unimi_app/models/profile_data.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/models/transcript.dart';

/// Turns unimia HTML pages into domain models. Pure functions, no I/O.
class UnimiHtmlParser {
  const UnimiHtmlParser._();

  /// [html] is the portal home page, [careerHtml] the "Carriera" tab.
  static StudentData parseStudentData(String html, {String? careerHtml}) {
    final bs = BeautifulSoup(html);
    return StudentData(
      profile: parseProfile(bs),
      curriculum: parseCurriculum(bs),
      career: parseCareer(bs),
      transcript: careerHtml == null
          ? Transcript.empty
          : parseTranscript(careerHtml),
    );
  }

  /// The table of recorded exams in the "Carriera" tab. Its footer holds the
  /// official weighted average and the CFU total.
  static Transcript parseTranscript(String html) {
    final table = BeautifulSoup(html)
        .find('', selector: '#div_esami_studente table');
    if (table == null) return Transcript.empty;

    String clean(Bs4Element cell) =>
        cell.getText().replaceAll(RegExp(r'\s+'), ' ').trim();
    double? number(String text) => double.tryParse(text.replaceAll(',', '.'));

    final exams = <RecordedExam>[];
    for (final row in table.findAll('', selector: 'tbody > tr')) {
      final cells = row.findAll('td').map(clean).toList();
      if (cells.length < 5 || cells[0].isEmpty) continue;
      exams.add(
        RecordedExam(
          course: cells[0],
          sector: cells[1],
          vote: cells[2],
          date: cells[3],
          cfu: number(cells[4]) ?? 0,
        ),
      );
    }

    // Footer: label | (empty) | average | (empty) | CFU.
    final footer = [
      for (final cell
          in table.find('', selector: 'tfoot > tr')?.findAll('td') ?? [])
        if (number(clean(cell)) case final value?) value,
    ];
    return Transcript(
      exams: exams,
      weightedAverage: footer.isNotEmpty ? footer.first : 0,
      totalCfu: footer.length > 1
          ? footer[1]
          : exams.fold(0, (sum, exam) => sum + exam.cfu),
    );
  }

  static ProfileData parseProfile(BeautifulSoup bs) {
    String getName() {
      final element = bs.find('', selector: '#welcome > h2');
      final name = element?.getText().replaceFirst('Home:', '').trim() ?? '';
      return capitalizeEachWord(name);
    }

    String getDataByKeyword(String keyword) {
      final elements = bs.findAll(
        '',
        selector: '#div_profilo > div > div > ul > li',
      );
      for (final element in elements) {
        final text = element.getText().trim().replaceAll(RegExp(r'\s+'), ' ');
        final parts = text.split(':');
        if (parts[0].contains(keyword)) {
          return parts.sublist(1).join('').trim();
        }
      }
      return '';
    }

    return ProfileData(
      name: getName(),
      degreeType: getDataByKeyword('Tipo di corso'),
      degree: getDataByKeyword('Corso'),
      year: int.tryParse(getDataByKeyword('Anno')) ?? 0,
      entryType: getDataByKeyword('Tipo di iscrizione'),
      serialNumber: getDataByKeyword('Matricola'),
      lastEnrolmentYear: getDataByKeyword('Ultimo anno di iscrizione'),
      residence: capitalizeEachWord(getDataByKeyword('Residenza')),
      residencePhoneNumber: getDataByKeyword('Telefono (residenza)'),
      domicile: capitalizeEachWord(getDataByKeyword('Recapito')),
      domicilePhoneNumber: getDataByKeyword('Telefono (recapito)'),
      mobilePhoneNumber: getDataByKeyword('Cellulare'),
      email: getDataByKeyword('Email'),
    );
  }

  static List<CurriculumData> parseCurriculum(BeautifulSoup bs) {
    // The container id carries a career-code suffix
    // (e.g. "div_pds_carriera_aperto_16852A"), so match it by prefix.
    final container = bs.find(
      '',
      selector: 'div[id^="div_pds_carriera_aperto"]',
    );
    final rows = container?.findAll('', selector: 'table > tbody > tr') ?? [];
    return rows.map((row) {
      final cells = row.children;
      return CurriculumData(
        code: cells.isNotEmpty ? cells[0].getText().trim() : '',
        course: cells.length > 1 ? cells[1].getText().trim() : '',
        cfu: cells.length > 2 ? cells[2].getText().trim() : '',
      );
    }).toList();
  }

  static CareerData parseCareer(BeautifulSoup bs) {
    String getDataByKeyword(String keyword) {
      final element = bs.find(
        '',
        selector: '#pt-portlet-content-225 .portlet_container > div',
      );
      if (element == null) return '';

      final regex = RegExp(
        r'<strong>(.*?)<\/strong>(.*?)<br>',
        multiLine: true,
      );
      for (final match in regex.allMatches(element.toString())) {
        final key = match.group(1)?.trim();
        final value = match.group(2)?.trim();
        if (key != null && key.contains(keyword)) return value ?? '';
      }
      return '';
    }

    final data = getDataByKeyword('Ultimo esame in piano registrato');
    final date =
        RegExp(r'\b\d{2}-\d{2}-\d{4}\b').firstMatch(data)?.group(0) ?? '';
    final parts = data.split(', $date,').where((x) => x.isNotEmpty).toList();
    final course = parts.isNotEmpty ? parts[0].trim() : '';
    var vote = parts.length > 1 ? parts[1].trim() : '';
    vote = RegExp(r'\d+(\.\d+)?').firstMatch(vote)?.group(0) ?? vote;

    return CareerData(
      recordedExamsNumber:
          int.tryParse(getDataByKeyword('Esami registrati (in piano)')) ?? 0,
      votesAverage:
          double.tryParse(
            getDataByKeyword('Media dei voti (esami in piano)'),
          ) ??
          0.0,
      lastRecordedExam: LastRecordedExam(
        course: course,
        date: date,
        vote: vote,
      ),
      totalCfu:
          double.tryParse(
            getDataByKeyword(
              'CFU totali (esami e altre attività in piano e fuori piano)',
            ),
          ) ??
          0.0,
    );
  }

  /// Hidden fields of the CAS login form (execution, lt, service, ...).
  static Map<String, String> parseLoginFormFields(String html) {
    final fields = <String, String>{};
    for (final input in BeautifulSoup(
      html,
    ).findAll('input', attrs: {'type': 'hidden'})) {
      final name = input.attributes['name'];
      if (name != null && name.isNotEmpty) {
        fields[name] = input.attributes['value'] ?? '';
      }
    }
    return fields;
  }

  /// The error shown by the CAS login page, or a generic one.
  static InvalidCredentialsException parseLoginError(String html) {
    final errorEl = BeautifulSoup(html)
        .find('div', class_: 'container-error alert')
        ?.find('div', class_: 'usr-pwd-not-valid');
    final title = errorEl?.find('h4')?.getText().trim() ?? '';
    final message = (errorEl?.findAll('span') ?? [])
        .map((e) => e.getText().trim())
        .where((text) => text.isNotEmpty)
        .join('\n');

    return InvalidCredentialsException(
      title: title.isEmpty ? 'Errore' : title,
      message: message.isEmpty
          ? 'Si è verificato un errore imprevisto'
          : message,
    );
  }
}

String capitalize(String str) {
  if (str.isEmpty) return str;
  return str[0].toUpperCase() + str.substring(1).toLowerCase();
}

String capitalizeEachWord(String str) {
  return str.split(' ').map(capitalize).join(' ');
}
