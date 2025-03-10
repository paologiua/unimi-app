import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:beautiful_soup_dart/beautiful_soup.dart';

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

  Future<dynamic> login(String username, String password) async {
    webViewController.evaluateJavascript(source: """
document.getElementById("username").value = "$username";
document.getElementById("password").value = "$password";
document.querySelector('input[type="submit"]').click();
""");
  }

  setHtml(String? html) {
    this.html = html;
    if (html != null) bs = BeautifulSoup(html);
  }

  String _getName() {
    String capitalize(String str) {
      if (str.isEmpty) {
        return str;
      }
      return str[0].toUpperCase() + str.substring(1).toLowerCase();
    }

    String capitalizeEachWord(String str) {
      return str.split(' ').map((word) => capitalize(word)).join(' ');
    }

    final element = bs?.find('#welcome > h2');
    final name = element?.getText().replaceFirst('Home:', '').trim() ?? '';

    return capitalizeEachWord(name);
  }

  String _getDataByKeyword(String keyword) {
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

  Map<String, dynamic> getProfileData() {
    return {
      'name': _getName(),
      'degreeType': _getDataByKeyword('Tipo di corso'),
      'degree': _getDataByKeyword('Corso'),
      'year': int.tryParse(_getDataByKeyword('Anno')) ?? 0,
      'entryType': _getDataByKeyword('Tipo di iscrizione'),
      'serialNumber': _getDataByKeyword('Matricola'),
      'lastEnrolmentYear': _getDataByKeyword('Ultimo anno di iscrizione'),
      'residence': _getDataByKeyword('Residenza'),
      'residencePhoneNumber': _getDataByKeyword('Telefono (residenza)'),
      'domicile': _getDataByKeyword('Recapito'),
      'domicilePhoneNumber': _getDataByKeyword('Telefono (recapito)'),
      'mobilePhoneNumber': _getDataByKeyword('Cellulare'),
      'email': _getDataByKeyword('Email'),
    };
  }

  List<Map<String, String>> getCurriculumData() {
    final elements =
        bs?.findAll('#div_pds_carriera_aperto > table > tbody > tr') ?? [];
    return elements.map((element) {
      final children = element.children;
      final code = children.isNotEmpty ? children[0].getText().trim() : '';
      final course = children.length > 1 ? children[1].getText().trim() : '';
      final cfu = children.length > 2 ? children[2].getText().trim() : '';
      return {'code': code, 'course': course, 'cfu': cfu};
    }).toList();
  }

  Map<String, dynamic> getCareerData() {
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

    return {
      'recordedExamsNumber':
          int.tryParse(getDataByKeywordCareer('Esami registrati (in piano)')) ??
              0,
      'votesAverage': double.tryParse(
              getDataByKeywordCareer('Media dei voti (esami in piano)')) ??
          0.0,
      'lastRecordedExam': {'course': course, 'date': date, 'vote': vote},
      'totalCfu': double.tryParse(getDataByKeywordCareer(
              'CFU totali (esami e altre attività in piano e fuori piano)')) ??
          0.0,
    };
  }

  Map<String, dynamic> getData() {
    return {
      'profile': getProfileData(),
      'curriculum': getCurriculumData(),
      'career': getCareerData(),
    };
  }
}
