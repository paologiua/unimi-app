import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';
import 'package:unimi_app/main.dart';

import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/course_info/course_info_screen.dart';
import 'package:unimi_app/features/library/library_format.dart';
import 'package:unimi_app/features/timetable/timetable_screen.dart';
import 'package:unimi_app/models/course_info.dart';
import 'package:unimi_app/models/library.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/models/student_status.dart';
import 'package:unimi_app/services/calendar_adder.dart';
import 'package:unimi_app/services/favorite_libraries_store.dart';
import 'package:unimi_app/services/file_sharer.dart';
import 'package:unimi_app/services/link_opener.dart';
import 'package:unimi_app/services/recaptcha_solver.dart';
import 'package:unimi_app/services/timetable_store.dart';

import 'fakes/fake_calendar_adder.dart';
import 'fakes/fake_favorite_libraries_store.dart';
import 'fakes/fake_file_sharer.dart';
import 'fakes/fake_link_opener.dart';
import 'fakes/fake_recaptcha_solver.dart';
import 'fakes/fake_timetable_store.dart';
import 'fakes/fake_unimi_data_source.dart';

Widget app(
  FakeUnimiDataSource source, {
  FakeLinkOpener? links,
  FakeFileSharer? sharer,
  FakeRecaptchaSolver? recaptcha,
  FakeCalendarAdder? calendar,
  FakeFavoriteLibrariesStore? favorites,
  FakeTimetableStore? timetable,
}) => ProviderScope(
  overrides: [
    unimiDataSourceProvider.overrideWithValue(source),
    linkOpenerProvider.overrideWithValue(links ?? FakeLinkOpener()),
    fileSharerProvider.overrideWithValue(sharer ?? FakeFileSharer()),
    recaptchaSolverProvider.overrideWithValue(
      recaptcha ?? FakeRecaptchaSolver(),
    ),
    calendarAdderProvider.overrideWithValue(calendar ?? FakeCalendarAdder()),
    favoriteLibrariesStoreProvider.overrideWithValue(
      favorites ?? FakeFavoriteLibrariesStore(),
    ),
    timetableStoreProvider.overrideWithValue(timetable ?? FakeTimetableStore()),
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

  testWidgets('switches tabs and logs out from the profile on Home', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    expect(find.text('42 / 45'), findsOneWidget);
    expect(find.text('Media ponderata · 103,40/110'), findsOneWidget);

    // The profile opens from the avatar on Home.
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    expect(find.text('Dati personali'), findsWidgets);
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
  /// Scrolls the Home list until [finder] is built and on screen.
  Future<void> scrollHomeTo(WidgetTester tester, Finder finder) async {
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
  }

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

    await scrollHomeTo(tester, find.text('Prossimi esami'));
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

  group('libraries', () {
    /// Scrolls the page in front until [finder] shows, then taps it.
    /// [page] is a text of the page, to scroll its list and not another.
    Future<void> tapVisible(
      WidgetTester tester,
      Finder finder, {
      String? page,
    }) async {
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          finder,
          200,
          scrollable: page == null
              ? find.byType(Scrollable).last
              : find
                    .ancestor(
                      of: find.text(page),
                      matching: find.byType(Scrollable),
                    )
                    .first,
        );
      }
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      await tester.tap(finder.hitTestable().first);
      await tester.pumpAndSettle();
    }

    Future<FakeUnimiDataSource> openLibraries(
      WidgetTester tester, {
      FakeFileSharer? sharer,
      FakeRecaptchaSolver? recaptcha,
      FakeCalendarAdder? calendar,
      FakeFavoriteLibrariesStore? favorites,
      LibraryCatalog catalog = sampleLibraryCatalog,
    }) async {
      final source = FakeUnimiDataSource(hasSavedSession: true)
        ..libraryCatalog = catalog;
      await tester.pumpWidget(
        app(
          source,
          sharer: sharer,
          recaptcha: recaptcha,
          calendar: calendar,
          favorites: favorites,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Biblioteche').last);
      await tester.pumpAndSettle();
      return source;
    }

    testWidgets('lists the rooms by library and how to enter', (tester) async {
      await openLibraries(tester);

      expect(find.text('Nessuna prenotazione in programma.'), findsOneWidget);
      expect(find.text('Accesso con QR code'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(sampleFreeRoom.name),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Biblioteca di Egittologia'), findsOneWidget);
      expect(find.text('Su prenotazione'), findsOneWidget);
      expect(find.text('Accesso libero'), findsOneWidget);
    });

    testWidgets('books a seat and shows its QR code', (tester) async {
      final recaptcha = FakeRecaptchaSolver();
      final source = await openLibraries(tester, recaptcha: recaptcha);

      await tapVisible(tester, find.text(sampleBookableRoom.name));
      expect(find.text('Durata'), findsOneWidget);
      expect(find.text(formatLongDay(DateTime(2027, 1, 11))), findsOneWidget);
      // 10:00 is full: only the free times are offered.
      expect(find.text('10:00 – 11:00'), findsNothing);

      await tester.tap(find.text('mar 12'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 ore'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('09:00 – 11:00'));
      expect(find.text('Prenoti un posto?'), findsOneWidget);
      await tester.tap(find.text('Prenota'));
      await tester.pumpAndSettle();

      expect(recaptcha.solved, 1);
      expect(source.recaptchaTokens, ['test-token']);
      final booking = source.libraryReservations.last;
      expect(booking.start, DateTime(2027, 1, 12, 9));
      expect(booking.end, DateTime(2027, 1, 12, 11));
      expect(find.text('Prenotazione'), findsOneWidget);
      expect(find.text(booking.code), findsWidgets);
      expect(
        find.bySemanticsLabel('QR code della prenotazione'),
        findsOneWidget,
      );
    });

    testWidgets('does not book when the reCAPTCHA is abandoned', (
      tester,
    ) async {
      final source = await openLibraries(
        tester,
        recaptcha: FakeRecaptchaSolver(token: null),
      );
      await tapVisible(tester, find.text(sampleBookableRoom.name));
      await tapVisible(tester, find.text('09:00 – 10:00'));
      await tester.tap(find.text('Prenota'));
      await tester.pumpAndSettle();

      expect(source.recaptchaTokens, isEmpty);
      expect(find.text('Durata'), findsOneWidget);
    });

    testWidgets('explains free access and generates the QR pass', (
      tester,
    ) async {
      final source = await openLibraries(tester);
      await tapVisible(tester, find.text(sampleFreeRoom.name));

      expect(find.textContaining("l'accesso alla Sala Centrale"), findsOne);
      expect(find.text('Durata'), findsNothing);
      await tapVisible(tester, find.text('Genera QR code'));

      expect(source.libraryReservations.last.code, 'QRPASS');
      expect(find.text('QRPASS'), findsWidgets);
      expect(find.text('Pass di accesso'), findsOneWidget);
      // Not a seat: nothing to cancel or put in the calendar.
      expect(find.text('Annulla prenotazione'), findsNothing);
      expect(find.text('Aggiungi al calendario'), findsNothing);

      // Back on the room, the pass of today is shown again, not made anew.
      await tester
          .state<NavigatorState>(find.byType(Navigator).last)
          .maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Genera QR code'), findsNothing);
      await tapVisible(tester, find.text('Mostra il QR code'));
      expect(find.text('Pass di accesso'), findsOneWidget);
      expect(source.recaptchaTokens, hasLength(1));
    });

    testWidgets('shows the starred libraries first', (tester) async {
      // Tall enough for every library to be built at once.
      tester.view.physicalSize = const Size(1200, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final favorites = FakeFavoriteLibrariesStore();
      await openLibraries(tester, favorites: favorites);
      final [first, second] = [
        for (final l in sampleLibraryCatalog.libraries) l.name,
      ];
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      Future<void> star(String name) async {
        // The group's label merges its semantics: find the button itself.
        await tester.tap(
          find.byWidgetPredicate(
            (w) => w is AppPressable && w.semanticLabel == name,
          ),
        );
        await tester.pumpAndSettle();
      }

      expect(top(first), lessThan(top(second)));
      await star('Metti $second tra le preferite');
      expect(top(second), lessThan(top(first)));
      expect(favorites.saved, {sampleLibraryCatalog.libraries.last.id});

      await star('Togli $second dalle preferite');
      expect(top(first), lessThan(top(second)));
      expect(favorites.saved, isEmpty);
    });

    testWidgets('hides the QR pass when no room has free access', (
      tester,
    ) async {
      await openLibraries(
        tester,
        catalog: LibraryCatalog(
          libraries: [
            for (final library in sampleLibraryCatalog.libraries)
              if (library.rooms.every((r) => r.access != RoomAccess.free))
                library,
          ],
          accessPass: sampleLibraryCatalog.accessPass,
        ),
      );

      expect(find.text(sampleBookableRoom.name), findsOneWidget);
      expect(find.text('Accesso con QR code'), findsNothing);
    });

    testWidgets('adds a booking to the calendar and cancels it', (
      tester,
    ) async {
      final calendar = FakeCalendarAdder();
      final source = await openLibraries(tester, calendar: calendar);
      await tapVisible(tester, find.text(sampleBookableRoom.name));
      await tapVisible(tester, find.text('09:00 – 10:00'));
      await tester.tap(find.text('Prenota'));
      await tester.pumpAndSettle();
      final code = source.libraryReservations.last.code;

      await tapVisible(
        tester,
        find.text('Aggiungi al calendario'),
        page: 'Dettagli',
      );
      final event = calendar.events.single;
      final booking = source.libraryReservations.last;
      expect(event.title, sampleBookableRoom.name);
      expect((event.start, event.end), (booking.start, booking.end));
      expect(event.location, booking.libraryName);
      expect(event.notes, contains(code));

      await tester.ensureVisible(find.text('Annulla prenotazione'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annulla prenotazione'));
      // The button spins while the dialog is open: no pumpAndSettle.
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Annulli la prenotazione?'), findsOneWidget);
      await tester.tap(find.text('Annulla prenotazione').last);
      await tester.pumpAndSettle();
      expect(source.cancelled, [code]);
      expect(find.text('Durata'), findsOneWidget);
    });

    testWidgets('points to the PDF when the QR code is not known', (
      tester,
    ) async {
      final source = await openLibraries(tester);
      source.qrKnown = false;
      await tester.tap(find.text('Tutte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('BICF - 1° Piano'));
      await tester.pumpAndSettle();

      expect(find.textContaining('è nel PDF'), findsOneWidget);
      expect(find.text('Apri il PDF con il QR code'), findsOneWidget);
    });

    testWidgets('lists past bookings', (tester) async {
      await openLibraries(tester);
      await tester.tap(find.text('Tutte'));
      await tester.pumpAndSettle();

      expect(find.text('Passate'), findsOneWidget);
      expect(find.text('BICF - 1° Piano'), findsOneWidget);
      expect(find.text('In programma'), findsNothing);
    });
  });

  group('timetable', () {
    /// Scrolls the page on top until [finder] shows, then taps it.
    Future<void> scrollAndTapIn(WidgetTester tester, Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openTimetable(WidgetTester tester) async {
      await tester.tap(find.text('Lezioni').last);
      await tester.pumpAndSettle();
    }

    testWidgets('shows today\'s lessons of the plan courses', (tester) async {
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      await openTimetable(tester);

      expect(find.text(formatLongDay(DateTime.now())), findsOneWidget);
      expect(find.text('Algoritmi avanzati'), findsNWidgets(2));
      expect(find.text('Algoritmi avanzati ediz: cognomi m-z'), findsNothing);
      expect(find.text('Annullata'), findsOneWidget);
      expect(find.text('Aula Magna · Settore didattico'), findsOneWidget);
      // Not in the plan.
      expect(find.text('Computer vision'), findsNothing);
    });

    testWidgets('changes day and week', (tester) async {
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      await openTimetable(tester);

      final now = DateTime.now();
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      await tester.fling(
        find.text('Aula Magna · Settore didattico'),
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text(formatLongDay(tomorrow)), findsOneWidget);
      expect(find.text('Sistemi distribuiti'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Settimana successiva'));
      await tester.pumpAndSettle();
      expect(find.text('Nessuna lezione'), findsOneWidget);

      await tester.tap(find.text('Oggi'));
      await tester.pumpAndSettle();
      expect(find.text(formatLongDay(now)), findsOneWidget);
      expect(find.text('Oggi'), findsNothing);
    });

    testWidgets('opens a lesson with its details and actions', (tester) async {
      final links = FakeLinkOpener();
      final calendar = FakeCalendarAdder();
      final source = FakeUnimiDataSource(hasSavedSession: true);
      await tester.pumpWidget(app(source, links: links, calendar: calendar));
      await tester.pumpAndSettle();
      await openTimetable(tester);

      // A lesson still to come, whatever the time of the test.
      final lesson = sampleLessons(DateTime.now().add(const Duration(days: 2)))
          .first;
      Navigator.of(tester.element(find.byType(TimetableScreen)))
          .pushNamed('/lesson', arguments: lesson);
      await tester.pumpAndSettle();

      expect(find.text('Algoritmi avanzati'), findsOneWidget);
      expect(find.text('Aula · 300 posti'), findsOneWidget);
      expect(find.text('Via Celoria, 20, Milano'), findsOneWidget);
      expect(find.text('anna.bianchi@unimi.it'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Portare il portatile'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Portare il portatile'), findsOneWidget);

      await scrollAndTapIn(tester, find.text('Aggiungi al calendario'));
      expect(calendar.events.single.title, 'Algoritmi avanzati');
      expect(calendar.events.single.start, lesson.start);
      expect(calendar.events.single.location, contains('Aula Magna'));

      await scrollAndTapIn(tester, find.text('Apri la mappa'));
      expect(links.maps.single, 'Settore didattico, Via Celoria, 20, Milano');

      await scrollAndTapIn(tester, find.text('Scrivi al docente'));
      expect(links.opened.last, startsWith('mailto:anna.bianchi@unimi.it'));
    });

    testWidgets('hides a plan course and adds another one', (tester) async {
      final store = FakeTimetableStore();
      await tester.pumpWidget(
        app(FakeUnimiDataSource(hasSavedSession: true), timetable: store),
      );
      await tester.pumpAndSettle();
      await openTimetable(tester);

      await tester.tap(find.bySemanticsLabel('Scegli i corsi'));
      await tester.pumpAndSettle();
      expect(find.text('Dal piano di studi'), findsOneWidget);
      expect(find.text('Senza orario'), findsOneWidget);
      expect(find.text('Crittografia'), findsOneWidget);

      await tester.tap(find.text('Algoritmi avanzati').first);
      await tester.pumpAndSettle();
      expect(store.selection.hidden, {sampleAlgorithms.id});

      await tester.enterText(find.byType(EditableText), 'vision');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Computer vision'));
      await tester.pumpAndSettle();
      expect(store.selection.extra, [sampleVision]);

      await tester.enterText(find.byType(EditableText), '');
      await tester.pumpAndSettle();
      expect(find.text('Altri corsi'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Indietro'));
      await tester.pumpAndSettle();
      expect(find.text('Computer vision'), findsOneWidget);
      expect(find.text('Algoritmi avanzati'), findsNothing);
    });

    testWidgets('shows today\'s lessons on Home', (tester) async {
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();

      expect(find.text('Lezioni di oggi'), findsOneWidget);
      await tester.tap(find.text('Orario'));
      await tester.pumpAndSettle();
      expect(find.text(formatLongDay(DateTime.now())), findsOneWidget);
    });
  });

  group('course info', () {
    /// A source whose catalog has the current year, not the one before, and
    /// the one before that, whenever the test runs.
    FakeUnimiDataSource courseSource() {
      final current = academicEndYear(DateTime.now());
      return FakeUnimiDataSource(hasSavedSession: true)
        ..teachingYears = [current, current - 1, current - 2]
        ..teachingCatalog = {
          current: sampleTeachingCatalog[2027]!,
          current - 2: sampleTeachingCatalog[2025]!,
        };
    }

    /// The page's vertical list, not the years scrolling sideways.
    final pageScrollable = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .last;

    Future<void> scrollAndTapIn(WidgetTester tester, Finder finder) async {
      await tester.scrollUntilVisible(finder, 200, scrollable: pageScrollable);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openStudyPlanCourse(WidgetTester tester) async {
      Navigator.of(tester.element(find.text('Carriera').last))
          .pushNamed('/curriculum');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Algoritmi Avanzati'));
      await tester.pumpAndSettle();
    }

    testWidgets('opens a course page from the study plan', (tester) async {
      final links = FakeLinkOpener();
      final source = courseSource();
      await tester.pumpWidget(app(source, links: links));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(find.byType(CourseInfoScreen), findsOneWidget);
      expect(source.teachingSearches.single.$2, 'ALGORITMI AVANZATI');
      expect(find.text('Algoritmi avanzati'), findsOneWidget);
      expect(find.text('6 CFU · 48 ore · INF/01 · Italiano'), findsOneWidget);
      expect(
        find.text('Saper progettare algoritmi efficienti.'),
        findsOneWidget,
      );
      // The program of a single edition starts open, the rest closed.
      await tester.scrollUntilVisible(
        find.text('* Algoritmi di approssimazione'),
        200,
        scrollable: pageScrollable,
      );
      expect(find.text('Esame orale.'), findsNothing);
      await scrollAndTapIn(
        tester,
        find.text('Modalità di verifica dell’apprendimento'),
      );
      expect(find.text('Esame orale.'), findsOneWidget);

      await scrollAndTapIn(tester, find.text('MyAriel'));
      expect(
        links.opened.last,
        'https://myariel.unimi.it/course/view.php?id=1',
      );
      await scrollAndTapIn(tester, find.text('Gruppo Telegram'));
      expect(links.opened.last, 'https://t.me/+algoritmi');
      // The university lists a MyAriel site: no older Ariel site.
      expect(find.text('Ariel'), findsNothing);
    });

    testWidgets('shows the course in earlier academic years', (tester) async {
      final current = academicEndYear(DateTime.now());
      final source = courseSource();
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      await tester.tap(find.text(academicYearLabel(current - 1)));
      await tester.pumpAndSettle();
      expect(
        find.text('Non presente nel ${academicYearLabel(current - 1)}'),
        findsOneWidget,
      );

      await tester.tap(find.text(academicYearLabel(current - 2)));
      await tester.pumpAndSettle();
      expect(find.text('Responsabile: Neri Carlo'), findsOneWidget);
      expect(find.text('Grafi e flussi.'), findsOneWidget);
      // No site from the university that year: the one the students know.
      await tester.scrollUntilVisible(
        find.text('Ariel'),
        200,
        scrollable: pageScrollable,
      );
      expect(find.text('Ariel'), findsOneWidget);

      // Back to a year already seen: not downloaded again.
      await tester.tap(find.text(academicYearLabel(current)));
      await tester.pumpAndSettle();
      expect(source.teachingSearches, hasLength(3));
    });

    testWidgets('works without the StudentiUniMi network', (tester) async {
      final source = courseSource()..studentsCoursesError = StateError('down');
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(find.text('6 CFU · 48 ore · INF/01 · Italiano'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Pagina su unimi.it'),
        200,
        scrollable: pageScrollable,
      );
      expect(find.text('Gruppo Telegram'), findsNothing);
    });

    testWidgets('opens the course of a lesson by its timetable code', (
      tester,
    ) async {
      final current = academicEndYear(DateTime.now());
      final source = courseSource()
        ..teachingsByCode = {
          (current, 'F1X-01'): sampleTeachingPages.values.first,
        };
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lezioni').last);
      await tester.pumpAndSettle();

      final lesson = sampleLessons(DateTime.now()).first;
      Navigator.of(tester.element(find.byType(TimetableScreen)))
          .pushNamed('/lesson', arguments: lesson);
      await tester.pumpAndSettle();
      await scrollAndTapIn(tester, find.text('Informazioni sul corso'));

      expect(find.byType(CourseInfoScreen), findsOneWidget);
      expect(find.text('6 CFU · 48 ore · INF/01 · Italiano'), findsOneWidget);
      expect(source.teachingSearches, isEmpty);
    });
  });
}
