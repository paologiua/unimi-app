import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';
import 'package:unimi_app/main.dart';

import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/models/student_status.dart';
import 'package:unimi_app/services/file_sharer.dart';
import 'package:unimi_app/services/link_opener.dart';

import 'fakes/fake_file_sharer.dart';
import 'fakes/fake_link_opener.dart';
import 'fakes/fake_unimi_data_source.dart';

Widget app(
  FakeUnimiDataSource source, {
  FakeLinkOpener? links,
  FakeFileSharer? sharer,
}) => ProviderScope(
  overrides: [
    unimiDataSourceProvider.overrideWithValue(source),
    linkOpenerProvider.overrideWithValue(links ?? FakeLinkOpener()),
    fileSharerProvider.overrideWithValue(sharer ?? FakeFileSharer()),
  ],
  child: const UnimiApp(),
);

void main() {
  testWidgets('shows the login form without a saved session', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource()));
    await tester.pumpAndSettle();

    expect(find.text('Accedi'), findsOneWidget);
    expect(find.text('Email di Ateneo'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('shows an error dialog for wrong credentials', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(EditableText).at(0),
      FakeUnimiDataSource.validUsername,
    );
    await tester.enterText(find.byType(EditableText).at(1), 'wrong-password');
    await tester.tap(find.text('Accedi'));
    await tester.pumpAndSettle();

    expect(find.text('Credenziali non valide'), findsOneWidget);
  });

  testWidgets('opens the home page with a saved session', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    expect(find.text('Ciao, Mario'), findsOneWidget);
    expect(find.text('28,20'), findsWidgets);
    expect(find.text('Algoritmi Avanzati'), findsOneWidget);
  });

  testWidgets('switches tabs and logs out from the profile', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    expect(find.text('42 / 45'), findsOneWidget);
    expect(find.text('Media ponderata · 103,40/110'), findsOneWidget);

    await tester.tap(find.text('Profilo').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Esci'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esci'));
    await tester.pumpAndSettle();

    expect(find.text('Accedi'), findsOneWidget);
  });

  testWidgets('opens the transcript, most recent exam first', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    // All tabs stay built in an IndexedStack: scroll the Career list itself.
    final libretto = find.text('Libretto');
    await tester.scrollUntilVisible(
      libretto,
      200,
      scrollable: find
          .ancestor(of: libretto, matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(libretto);
    await tester.pumpAndSettle();

    expect(find.text('2 esami · 15 CFU · media 28,20'), findsOneWidget);
    expect(find.text('30 e lode'), findsOneWidget);
    expect(find.text('27'), findsOneWidget);
    final latest = tester.getTopLeft(find.text('Algoritmi Avanzati')).dy;
    final older = tester.getTopLeft(find.text('Basi di Dati')).dy;
    expect(latest, lessThan(older));
  });

  /// Brings [finder] into view on the Home list, then taps it. If it is not
  /// built yet, the list is found from a tile on screen and pinned once,
  /// since that tile may scroll away.
  Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      final list = find
          .ancestor(
            of: find.text('Esami registrati'),
            matching: find.byType(Scrollable),
          )
          .evaluate()
          .first;
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byElementPredicate((element) => element == list),
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('shows upcoming exams and the fees on the home page', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    expect(find.text('Prossimi esami'), findsOneWidget);
    expect(find.text('Reti di Calcolatori'), findsOneWidget);
    expect(find.text('20/01/2027 · ore 09:30 · Aula 201'), findsOneWidget);
    expect(find.text('Hai esiti da accettare'), findsNothing);

    await scrollAndTap(tester, find.text('Da pagare: 200\u00a0€'));
    expect(find.text('Tasse'), findsOneWidget);
    expect(find.text('Scadenza 02/02/2027'), findsOneWidget);
    expect(find.text('Anno accademico 2026 - 2027'), findsOneWidget);
    expect(find.text('Rata 1 · Pagata il 01-10-2026'), findsOneWidget);
    expect(find.text('Rata 2 · Da pagare'), findsOneWidget);
  });

  testWidgets('warns about exam results to accept', (tester) async {
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: sampleStudent.curriculum,
      career: sampleStudent.career,
      status: const StudentStatus(
        hasPendingResults: true,
        pendingResults: ['ALGORITMI AVANZATI · 28'],
      ),
    );
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true, student: student)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hai esiti da accettare'), findsOneWidget);
    expect(find.text('ALGORITMI AVANZATI · 28'), findsOneWidget);
    expect(find.text('Prossimi esami'), findsNothing);
  });

  testWidgets('opens notices and events from the home page', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Avvisi'));
    expect(find.text('Chiusura biblioteche'), findsOneWidget);
    // Notices open when they have a page or links.
    expect(find.text('Leggi tutto'), findsOneWidget);
    expect(find.text('2 link'), findsOneWidget);
    expect(find.text('15/09/2026'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.back));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Laboratori e seminari'));
    expect(find.text('Laboratorio di Robotica'), findsOneWidget);
    expect(
      find.text('07/01/2027 · Aula 3\nIscrizioni dal 12/10/2026 al 09/11/2026'),
      findsOneWidget,
    );
  });

  testWidgets('opens the full text of a notice', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true);
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Avvisi'));
    await tester.tap(find.text('Graduatoria borse'));
    await tester.pumpAndSettle();

    expect(source.fetchedNotices, [
      'https://www.unimi.it/it/archivio-avvisi/graduatoria',
    ]);
    expect(find.text('Avviso'), findsOneWidget);
    expect(find.text('Venerdì, 4 Dicembre, 2026'), findsOneWidget);
    expect(find.text('Graduatoria borse di studio'), findsOneWidget);
    expect(
      find.text('Sono state pubblicate le graduatorie definitive.'),
      findsOneWidget,
    );
  });

  testWidgets('opens the links and attachments of a notice', (tester) async {
    final links = FakeLinkOpener();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), links: links),
    );
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Avvisi'));
    await tester.tap(find.text('Proroga immatricolazioni'));
    await tester.pumpAndSettle();

    expect(find.text('Link e allegati'), findsOneWidget);
    expect(find.text('Documento PDF'), findsOneWidget);
    await tester.tap(find.text('Avviso proroga'));
    await tester.pumpAndSettle();
    expect(links.opened, ['https://www.unimi.it/files/avviso-proroga.pdf']);

    links.succeeds = false;
    await tester.tap(find.text('Scopri di più'));
    await tester.pumpAndSettle();
    expect(find.text('Impossibile aprire il link'), findsOneWidget);
  });

  testWidgets('lists the exams to take and their sessions', (tester) async {
    final links = FakeLinkOpener();
    final source = FakeUnimiDataSource(hasSavedSession: true);
    await tester.pumpWidget(app(source, links: links));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Appelli'));

    expect(find.text('Iscrizioni aperte'), findsOneWidget);
    expect(find.text('Prossimi appelli'), findsOneWidget);
    expect(find.text('Senza appelli'), findsOneWidget);
    expect(find.text('Aperte'), findsOneWidget);
    expect(find.text('08/01/2099 · Orale · 2 appelli'), findsOneWidget);
    expect(find.text('Nessun appello disponibile'), findsOneWidget);

    await tester.tap(find.text('Algoritmi Avanzati'));
    await tester.pumpAndSettle();

    expect(source.fetchedSessions, ['F1X01']);
    expect(find.text('6 CFU · F1X01'), findsOneWidget);
    expect(find.text('Iscrizioni aperte fino al 01/01/2027'), findsOneWidget);
    expect(find.text('Orale · ore 14:30 · Aula Magna'), findsNWidgets(2));
    expect(find.text('Presidente: Bianchi Luca'), findsNWidgets(2));

    await tester.ensureVisible(find.text('Iscriviti sul sito'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iscriviti sul sito'));
    await tester.pumpAndSettle();
    expect(links.opened, ['https://studente.unimi.it/foIscrizioneEsami/']);
  });

  testWidgets('opens the confirmed registrations from the home page', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Reti di Calcolatori'));

    expect(find.text('Iscrizioni confermate'), findsOneWidget);
    expect(find.text('Basi di Dati'), findsOneWidget);
    expect(find.text('20/01/2099 · ore 09:30'), findsOneWidget);
    expect(find.text('Scritto · Aula Omega'), findsOneWidget);
    expect(find.text('Presidente: Neri Giulia'), findsOneWidget);
    expect(find.text('Iscrizione n. 3'), findsOneWidget);
    expect(find.text('1A23BCDEF4-56GH'), findsOneWidget);
  });

  testWidgets('opens the receipt of a registration', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true);
    final sharer = FakeFileSharer();
    await tester.pumpWidget(app(source, sharer: sharer));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Reti di Calcolatori'));
    await tester.tap(find.text('Ricevuta'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(source.fetchedReceipts, [('F1X04', '20/01/2099')]);
    expect(find.byType(PdfViewer), findsOneWidget);

    await tester.tap(find.text('Salva o condividi'));
    await tester.pump();
    expect(sharer.shared.map((s) => s.$1), [
      'Ricevuta Basi di Dati 20-01-2099.pdf',
    ]);
    expect(String.fromCharCodes(sharer.shared.single.$2), startsWith('%PDF'));

    // Let the viewer's timers finish once it is gone.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('lists and searches the exams of the degree course', (
    tester,
  ) async {
    final source = FakeUnimiDataSource(hasSavedSession: true);
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Esami del corso di laurea'));

    expect(find.text('Nel tuo piano di studi (3)'), findsOneWidget);
    expect(find.text('Altri esami del corso (2)'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'vision');
    await tester.pumpAndSettle();
    expect(find.text('Altri esami del corso (1)'), findsOneWidget);
    expect(find.textContaining('Nel tuo piano'), findsNothing);
    expect(find.text('Informatica Teorica'), findsNothing);

    await tester.tap(find.text('Computer Vision'));
    await tester.pumpAndSettle();
    expect(source.fetchedSessions, ['F1X09']);
    expect(find.text('Nessun appello disponibile.'), findsOneWidget);
  });

  testWidgets('shows study regime and badge in the personal data', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Dati personali'));
    await tester.scrollUntilVisible(
      find.text('Carta La Statale'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    final regime = find.ancestor(
      of: find.text('Regime'),
      matching: find.byType(AppTile),
    );
    expect(
      find.descendant(of: regime, matching: find.text('Tempo pieno')),
      findsOneWidget,
    );
    expect(find.text('Attiva'), findsOneWidget);
  });

  testWidgets('builds in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    expect(find.text('Ciao, Mario'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
