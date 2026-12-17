import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

    expect(find.text('Login'), findsWidgets);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('opens the home page with a saved session', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    expect(
        find.textContaining('Mario Rossi', findRichText: true), findsOneWidget);
  });
}
