import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unimi_app/data/scraping/unimi_html_parser.dart';

// Synthetic pages with the same structure as unimia/CAS. All data invented.
const homeHtml = '''
<html><body>
<div id="welcome"><h2>Home: MARIO ROSSI</h2></div>
<div id="div_profilo"><div><div><ul>
  <li>Tipo di corso: Laurea Magistrale</li>
  <li>Corso: INFORMATICA</li>
  <li>Anno: 2</li>
  <li>Matricola: 123456</li>
  <li>Residenza: VIA ESEMPIO 1 MILANO</li>
  <li>Email: mario.rossi@studenti.unimi.it</li>
</ul></div></div></div>
<div id="pt-portlet-content-225"><div class="portlet_container"><div>
<strong>Esami registrati (in piano):</strong> 5<br>
<strong>Media dei voti (esami in piano):</strong> 28.5<br>
<strong>Ultimo esame in piano registrato:</strong> ALGORITMI AVANZATI, 15-02-2026, 30<br>
<strong>CFU totali (esami e altre attività in piano e fuori piano):</strong> 42<br>
</div></div></div>
<div id="div_pds_carriera_chiuso_99999X"></div>
<div id="div_pds_carriera_aperto_99999X" style="display:none">
  <table id="tabella_pds_carriera_99999X">
    <thead><tr><th>Codice</th><th>Insegnamento</th><th>CFU</th></tr></thead>
    <tbody>
      <tr><td>X0001-</td><td>ALGORITMI AVANZATI</td><td>6</td></tr>
      <tr><td>X0002-</td><td>PROVA FINALE</td><td>39</td></tr>
    </tbody>
  </table>
</div>
</body></html>
''';

const loginErrorHtml = '''
<html><body><form>
<input type="hidden" name="execution" value="abc123" />
<input type="hidden" name="_eventId" value="submit" />
<input type="text" name="username" value="" />
</form>
<div class="container-error alert"><div class="usr-pwd-not-valid">
  <h4>Credenziali non valide</h4>
  <span>Controlla email e password</span><span></span>
</div></div>
</body></html>
''';

void main() {
  test('parses the profile', () {
    final profile = UnimiHtmlParser.parseProfile(BeautifulSoup(homeHtml));
    expect(profile.name, 'Mario Rossi');
    expect(profile.degreeType, 'Laurea Magistrale');
    expect(profile.degree, 'INFORMATICA');
    expect(profile.year, 2);
    expect(profile.serialNumber, '123456');
    expect(profile.residence, 'Via Esempio 1 Milano');
    expect(profile.email, 'mario.rossi@studenti.unimi.it');
  });

  test('parses the curriculum from a container with a career suffix', () {
    final rows = UnimiHtmlParser.parseCurriculum(BeautifulSoup(homeHtml));
    expect(rows.map((r) => [r.code, r.course, r.cfu]), [
      ['X0001-', 'ALGORITMI AVANZATI', '6'],
      ['X0002-', 'PROVA FINALE', '39'],
    ]);
  });

  test('parses the career summary', () {
    final career = UnimiHtmlParser.parseCareer(BeautifulSoup(homeHtml));
    expect(career.recordedExamsNumber, 5);
    expect(career.votesAverage, 28.5);
    expect(career.totalCfu, 42);
    expect(career.lastRecordedExam.course, 'ALGORITMI AVANZATI');
    expect(career.lastRecordedExam.date, '15-02-2026');
    expect(career.lastRecordedExam.vote, '30');
  });

  test('returns empty data for an unrelated page', () {
    final data = UnimiHtmlParser.parseStudentData('<html></html>');
    expect(data.profile.name, '');
    expect(data.curriculum, isEmpty);
    expect(data.career.recordedExamsNumber, 0);
  });

  test('reads only the hidden fields of the login form', () {
    expect(UnimiHtmlParser.parseLoginFormFields(loginErrorHtml),
        {'execution': 'abc123', '_eventId': 'submit'});
  });

  test('reads the CAS login error', () {
    final error = UnimiHtmlParser.parseLoginError(loginErrorHtml);
    expect(error.title, 'Credenziali non valide');
    expect(error.message, 'Controlla email e password');
  });

  test('falls back to a generic login error', () {
    final error = UnimiHtmlParser.parseLoginError('<html></html>');
    expect(error.title, 'Errore');
    expect(error.message, isNotEmpty);
  });
}
