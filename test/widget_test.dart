import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';
import 'package:unimi_app/main.dart';

import 'fakes/fake_unimi_data_source.dart';

Widget app(FakeUnimiDataSource source) => ProviderScope(
  overrides: [unimiDataSourceProvider.overrideWithValue(source)],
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

  testWidgets('builds in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    expect(find.text('Ciao, Mario'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
