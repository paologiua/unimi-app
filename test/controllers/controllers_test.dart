import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/controllers/library_controller.dart';
import 'package:unimi_app/controllers/student_controller.dart';
import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';

import '../fakes/fake_unimi_data_source.dart';

void main() {
  late FakeUnimiDataSource source;
  late ProviderContainer container;

  ProviderContainer createContainer({bool hasSavedSession = false}) {
    source = FakeUnimiDataSource(hasSavedSession: hasSavedSession);
    final c = ProviderContainer(
      overrides: [unimiDataSourceProvider.overrideWithValue(source)],
    );
    addTearDown(c.dispose);
    return c;
  }

  AuthController auth() => container.read(authControllerProvider.notifier);

  test('starts logged out without a saved session', () async {
    container = createContainer();
    expect(
      await container.read(authControllerProvider.future),
      AuthStatus.loggedOut,
    );
  });

  test('restores a saved session and loads the student data', () async {
    container = createContainer(hasSavedSession: true);
    expect(
      await container.read(authControllerProvider.future),
      AuthStatus.loggedIn,
    );
    final student = await container.read(studentControllerProvider.future);
    expect(student.profile.name, 'Mario Rossi');
  });

  test('logs in with valid credentials', () async {
    container = createContainer();
    await container.read(authControllerProvider.future);

    await auth().login(
      FakeUnimiDataSource.validUsername,
      FakeUnimiDataSource.validPassword,
    );

    expect(container.read(authControllerProvider).value, AuthStatus.loggedIn);
    expect(
      (await container.read(studentControllerProvider.future)).curriculum,
      hasLength(2),
    );
  });

  test('wrong credentials give an error but stay logged out', () async {
    container = createContainer();
    await container.read(authControllerProvider.future);

    await auth().login(FakeUnimiDataSource.validUsername, 'wrong');

    final state = container.read(authControllerProvider);
    expect(state.error, isA<InvalidCredentialsException>());
    expect(state.valueOrNull, AuthStatus.loggedOut);
  });

  test('an expired session logs the user out', () async {
    container = createContainer(hasSavedSession: true);
    await container.read(authControllerProvider.future);
    source.sessionExpired = true;

    // Like the UI: someone watches the student data while it loads.
    final student = container.listen(studentControllerProvider, (_, __) {});
    await pumpEventQueue();

    expect(container.read(authControllerProvider).value, AuthStatus.loggedOut);
    expect(student.read().error, isA<SessionExpiredException>());
    expect(source.fetchCount, 1); // no retry loop after logging out
  });

  test('refresh downloads the data again', () async {
    container = createContainer(hasSavedSession: true);
    await container.read(authControllerProvider.future);
    container.listen(studentControllerProvider, (_, __) {});
    await container.read(studentControllerProvider.future);

    await container.read(studentControllerProvider.notifier).refresh();

    expect(source.fetchCount, 2);
  });

  test('logout clears the session', () async {
    container = createContainer(hasSavedSession: true);
    await container.read(authControllerProvider.future);

    await auth().logout();

    expect(container.read(authControllerProvider).value, AuthStatus.loggedOut);
    expect(source.hasSavedSession, isFalse);
  });

  group('libraries', () {
    test('a booking refreshes the list of bookings', () async {
      container = createContainer(hasSavedSession: true);
      await container.read(authControllerProvider.future);
      container.listen(libraryReservationsProvider, (_, __) {});
      expect(
        await container.read(libraryReservationsProvider.future),
        hasLength(1),
      );

      final room = sampleLibraryCatalog.libraries.first.rooms.first;
      final day = DateTime(2027, 1, 11);
      final slot = (await source.fetchLibrarySlots(
        room,
        day,
        room.durations.first,
      )).first;
      await container
          .read(libraryActionsProvider.notifier)
          .book(slot, recaptchaToken: 'token');

      final bookings = await container.read(libraryReservationsProvider.future);
      expect(bookings, hasLength(2));
      expect(source.recaptchaTokens, ['token']);

      await container
          .read(libraryActionsProvider.notifier)
          .cancel(bookings.first);
      expect(
        await container.read(libraryReservationsProvider.future),
        hasLength(1),
      );
    });

    test('an expired session while loading bookings logs out', () async {
      container = createContainer(hasSavedSession: true);
      await container.read(authControllerProvider.future);
      source.sessionExpired = true;

      final bookings = container.listen(
        libraryReservationsProvider,
        (_, __) {},
      );
      await pumpEventQueue();

      expect(
        container.read(authControllerProvider).value,
        AuthStatus.loggedOut,
      );
      expect(bookings.read().error, isA<SessionExpiredException>());
    });
  });
}
