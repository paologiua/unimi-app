import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:unimi_app/models/career_data.dart';
import 'package:unimi_app/models/curriculum_data.dart';
import 'package:unimi_app/models/last_exam.dart';
import 'package:unimi_app/models/profile_data.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/services/unimi_service.dart';

part 'unimi_repository.g.dart';

@Riverpod(keepAlive: true)
class UnimiRepository extends _$UnimiRepository {
  @override
  void build() {}

  late final InAppWebViewController webViewController;
  String? html;
  BeautifulSoup? bs;

  void init(webViewController) {
    this.webViewController = webViewController;
  }

  Future<void> initialize() {
    return ref.read(unimiServiceProvider.notifier).initialize();
  }

  Future<void> login(String username, String password) {
    return ref.read(unimiServiceProvider.notifier).login(username, password);
  }

  void setHtml(String? html) {
    this.html = html;
    if (html != null) bs = BeautifulSoup(html);
  }

  ProfileData getProfileData() {
    String getName() {
      final element = bs?.find('#welcome > h2');
      final name = element?.getText().replaceFirst('Home:', '').trim() ?? '';

      return capitalizeEachWord(name);
    }

    String getDataByKeyword(String keyword) {
      final elements = bs?.findAll('#div_profilo > div > div > ul > li') ?? [];
      for (var element in elements) {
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

  List<CurriculumData> getCurriculumData() {
    // The container id now carries a career-code suffix
    // (e.g. "div_pds_carriera_aperto_16852A"), so match it by prefix.
    final container =
        bs?.find('', selector: 'div[id^="div_pds_carriera_aperto"]');
    final elements =
        container?.findAll('', selector: 'table > tbody > tr') ?? [];
    return elements.map((element) {
      final children = element.children;
      final code = children.isNotEmpty ? children[0].getText().trim() : '';
      final course = children.length > 1 ? children[1].getText().trim() : '';
      final cfu = children.length > 2 ? children[2].getText().trim() : '';

      return CurriculumData(
        code: code,
        course: course,
        cfu: cfu,
      );
    }).toList();
  }

  CareerData getCareerData() {
    String getDataByKeywordCareer(String keyword) {
      final element =
          bs?.find('#pt-portlet-content-225 .portlet_container > div');

      if (element == null) return '';

      final regex = RegExp(
        r'<strong>(.*?)<\/strong>(.*?)<br>',
        multiLine: true,
      );
      final matches = regex.allMatches(element.toString());

      for (final match in matches) {
        final key = match.group(1)?.trim();
        final value = match.group(2)?.trim();

        if (key != null && key.contains(keyword)) {
          return value ?? '';
        }
      }

      return '';
    }

    String data = getDataByKeywordCareer('Ultimo esame in piano registrato');
    final dateMatch = RegExp(r'\b\d{2}-\d{2}-\d{4}\b').firstMatch(data);
    final date = dateMatch?.group(0) ?? '';
    var parts = data.split(', $date,').where((x) => x.isNotEmpty).toList();
    var course = parts.isNotEmpty ? parts[0].trim() : '';
    var vote = parts.length > 1 ? parts[1].trim() : '';
    final voteMatch = RegExp(r'\d+(\.\d+)?').firstMatch(vote);
    vote = voteMatch?.group(0) ?? vote;

    return CareerData(
      recordedExamsNumber: int.tryParse(getDataByKeywordCareer('Esami registrati (in piano)')) ?? 0,
      votesAverage: double.tryParse(getDataByKeywordCareer('Media dei voti (esami in piano)')) ?? 0.0,
      lastRecordedExam: LastRecordedExam(
        course: course,
        date: date,
        vote: vote,
      ),
      totalCfu: double.tryParse(getDataByKeywordCareer('CFU totali (esami e altre attività in piano e fuori piano)')) ?? 0.0,
    );
  }

  StudentData getData() {
    return StudentData(
      profile: getProfileData(),
      curriculum: getCurriculumData(),
      career: getCareerData(),
    );
  }
}

String capitalize(String str) {
  if (str.isEmpty) {
    return str;
  }
  return str[0].toUpperCase() + str.substring(1).toLowerCase();
}

String capitalizeEachWord(String str) {
  return str.split(' ').map((word) => capitalize(word)).join(' ');
}