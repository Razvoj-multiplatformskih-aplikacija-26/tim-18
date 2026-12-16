import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/app_database.dart';
import 'package:mobile/data/drift_incident_store.dart';
import 'package:mobile/data/seed_data.dart';

void main() {
  late AppDatabase database;
  late DriftIncidentStore store;
  final refreshed = DateTime.utc(2026, 12, 13, 10);
  final incidents = seedIncidents();

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = DriftIncidentStore(database);
  });

  tearDown(() => database.close());

  Future<List<String>> storedIds() async => [
    for (final incident in await store.watchIncidents().first) incident.id.value,
  ];

  test('what was stored is read back, newest first', () async {
    await store.replaceAll(incidents, refreshedAt: refreshed);

    final read = await store.watchIncidents().first;

    expect(read, hasLength(incidents.length));
    final times = [for (final incident in read) incident.reportedAt];
    expect([...times]..sort((a, b) => b.compareTo(a)), times);
    final original = incidents.first;
    final copy = read.firstWhere((incident) => incident.id == original.id);
    expect(copy.description.text, original.description.text);
    expect(copy.status, original.status);
  });

  test('the time of the last refresh is stored with the data', () async {
    expect(await store.watchLastRefresh().first, isNull);

    await store.replaceAll(incidents, refreshedAt: refreshed);

    expect(await store.watchLastRefresh().first, refreshed);
  });

  test('a refresh replaces what was there', () async {
    await store.replaceAll(incidents, refreshedAt: refreshed);

    await store.replaceAll([incidents.first], refreshedAt: refreshed);

    expect(await storedIds(), [incidents.first.id.value]);
  });

  test('one incident can be added, changed and removed', () async {
    await store.upsert(incidents.first);
    expect(await storedIds(), [incidents.first.id.value]);

    await store.upsert(incidents.first);
    expect(await storedIds(), hasLength(1));

    await store.remove(incidents.first.id);
    expect(await storedIds(), isEmpty);
  });

  test('the stream emits again after every change', () async {
    final emissions = <int>[];
    final firstRead = Completer<void>();
    final subscription = store.watchIncidents().listen((list) {
      emissions.add(list.length);
      if (!firstRead.isCompleted) firstRead.complete();
    });
    addTearDown(subscription.cancel);
    // drift runs the first query of the stream later, on its own turn: wait
    // for it, or it would already see the rows written below.
    await firstRead.future;

    await store.replaceAll(incidents, refreshedAt: refreshed);
    await store.remove(incidents.first.id);
    while (emissions.last != incidents.length - 1) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    expect(emissions.first, 0);
    expect(emissions.last, incidents.length - 1);
  });

  test('data of another user is wiped when a different user binds', () async {
    await store.bindTo(demoMarshal.id);
    await store.replaceAll(incidents, refreshedAt: refreshed);

    await store.bindTo(demoDirector.id);

    expect(await storedIds(), isEmpty);
    expect(await store.watchLastRefresh().first, isNull);
  });

  test('the same user keeps the data when binding again', () async {
    await store.bindTo(demoMarshal.id);
    await store.replaceAll(incidents, refreshedAt: refreshed);

    await store.bindTo(demoMarshal.id);

    expect(await storedIds(), hasLength(incidents.length));
  });

  test('clear removes the incidents and the time of the refresh', () async {
    await store.bindTo(demoMarshal.id);
    await store.replaceAll(incidents, refreshedAt: refreshed);

    await store.clear();

    expect(await storedIds(), isEmpty);
    expect(await store.watchLastRefresh().first, isNull);
  });

  test('a row that cannot be read is skipped, not fatal', () async {
    await store.replaceAll([incidents.first], refreshedAt: refreshed);
    await database
        .into(database.storedIncidents)
        .insert(StoredIncidentsCompanion.insert(id: 'broken', reportedAtMs: 1, payload: 'not json'));

    expect(await storedIds(), [incidents.first.id.value]);
  });
}
