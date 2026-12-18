import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unimi_app/controllers/timetable_controller.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';
import 'package:unimi_app/models/timetable.dart';
import 'package:unimi_app/services/timetable_store.dart';

import '../fakes/fake_timetable_store.dart';
import '../fakes/fake_unimi_data_source.dart';

void main() {
  late FakeUnimiDataSource source;
  late FakeTimetableStore store;

  ProviderContainer createContainer() {
    final c = ProviderContainer(
      overrides: [
        unimiDataSourceProvider.overrideWithValue(source),
        timetableStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    source = FakeUnimiDataSource(hasSavedSession: true);
    store = FakeTimetableStore();
  });

  test('matches the plan exams to their courses', () async {
    final plan = await createContainer().read(planTimetableProvider.future);
    expect(plan.courses, [
      sampleAlgorithms,
      sampleAlgorithmsSecondEdition,
      sampleDistributed,
    ]);
    expect(plan.unmatched.map((e) => e.name), ['CRITTOGRAFIA']);
  });

  test('loads the lessons of the visible courses in one request', () async {
    final lessons = await createContainer().read(lessonsProvider.future);
    expect(source.fetchedLessons, [
      [
        sampleAlgorithms.id,
        sampleAlgorithmsSecondEdition.id,
        sampleDistributed.id,
      ],
    ]);
    expect(lessons.map((l) => l.courseId), isNot(contains(sampleVision.id)));
    expect(
      lessons.map((l) => l.start),
      orderedEquals([...lessons.map((l) => l.start)]..sort()),
    );
    expect(store.lessons, lessons);
  });

  test('hides plan courses and adds others', () async {
    final container = createContainer();
    final courses = container.read(timetableCoursesProvider.notifier);
    await container.read(timetableCoursesProvider.future);

    await courses.setVisible(sampleAlgorithmsSecondEdition, false);
    await courses.add(sampleVision);
    final lessons = await container.read(lessonsProvider.future);

    expect(lessons.map((l) => l.courseId).toSet(), {
      sampleAlgorithms.id,
      sampleDistributed.id,
      sampleVision.id,
    });
    expect(store.selection.hidden, {sampleAlgorithmsSecondEdition.id});
    expect(store.selection.extra, [sampleVision]);

    await courses.setVisible(sampleAlgorithmsSecondEdition, true);
    await courses.remove(sampleVision);
    expect(store.selection.hidden, isEmpty);
    expect(store.selection.extra, isEmpty);
  });

  test('uses the saved catalog while it is recent', () async {
    store.catalog = (
      courses: const [sampleVision],
      savedAt: DateTime.now().subtract(const Duration(days: 1)),
    );
    final catalog = await createContainer().read(
      timetableCatalogProvider.future,
    );
    expect(catalog, [sampleVision]);
    expect(source.catalogFetchCount, 0);
  });

  test('downloads an old catalog again, keeps it when offline', () async {
    store.catalog = (
      courses: const [sampleVision],
      savedAt: DateTime.now().subtract(catalogMaxAge * 2),
    );
    expect(
      await createContainer().read(timetableCatalogProvider.future),
      sampleTimetableCourses,
    );

    store.catalog = (
      courses: const [sampleVision],
      savedAt: DateTime.now().subtract(catalogMaxAge * 2),
    );
    source.timetableOffline = true;
    expect(await createContainer().read(timetableCatalogProvider.future), [
      sampleVision,
    ]);
  });

  test('shows the last lessons when offline', () async {
    final saved = [sampleLessons().first];
    store
      ..lessons = saved
      ..catalog = (courses: sampleTimetableCourses, savedAt: DateTime.now());
    source.timetableOffline = true;
    expect(await createContainer().read(lessonsProvider.future), saved);
  });

  test('finds the lessons of a day and the Monday of its week', () {
    final today = DateTime(2026, 12, 18);
    final lessons = sampleLessons(today);
    expect(lessonsOn(lessons, today), hasLength(4));
    expect(
      lessonsOn(lessons, DateTime(2026, 12, 19)).single.courseId,
      sampleDistributed.id,
    );
    expect(weekStart(today), DateTime(2026, 12, 14));
    expect(weekStart(DateTime(2026, 12, 14, 9)), DateTime(2026, 12, 14));
    // Across the end of daylight saving time (25 Oct 2026).
    expect(weekStart(DateTime(2026, 10, 27)), DateTime(2026, 10, 26));
    expect(weekStart(DateTime(2026, 10, 25)), DateTime(2026, 10, 19));
  });

  test('keeps the selection empty by default', () async {
    final selection = await createContainer().read(
      timetableCoursesProvider.future,
    );
    expect(selection.extra, isEmpty);
    expect(selection.hidden, isEmpty);
    expect(
      const TimetableSelection().visibleIds(const PlanTimetable()),
      isEmpty,
    );
  });
}
