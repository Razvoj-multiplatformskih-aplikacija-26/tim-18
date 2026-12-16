import 'dart:async';

import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fakes.dart';

/// A server that answers only when the test lets it.
class _GatedRepository extends FakeIncidentRepository {
  _GatedRepository(this.gate, super.seed);

  final Completer<void> gate;

  @override
  Future<List<Incident>> incidentsFor(User viewer) async {
    await gate.future;
    return super.incidentsFor(viewer);
  }
}

void main() {
  late FakeIncidentRepository remote;
  late MemoryIncidentStore store;
  late OfflineIncidentFeed feed;
  final now = DateTime.utc(2026, 12, 13, 10);

  setUp(() {
    remote = FakeIncidentRepository([incident('i-1'), incident('i-2', minutes: 5)]);
    store = MemoryIncidentStore();
    feed = OfflineIncidentFeed(remote: remote, store: store, viewer: marshal, now: () => now);
  });

  test('before the first refresh nothing is stored and nothing is known about the server', () async {
    final first = await feed.watch().first;
    expect(first.incidents, isEmpty);
    expect(first.sync.hasSynced, isFalse);
    expect(first.sync.link, ServerLink.unknown);
  });

  test('a refresh writes the server answer to the database and the stream follows', () async {
    final snapshots = <IncidentFeedSnapshot>[];
    final subscription = feed.watch().listen(snapshots.add);
    addTearDown(subscription.cancel);

    await feed.refresh();
    await pumpEventQueue();

    final last = snapshots.last;
    expect(last.incidents.map((stored) => stored.id.value), ['i-2', 'i-1']);
    expect(last.sync, SyncStatus(lastRefreshedAt: now));
    expect(last.sync.link, ServerLink.online);
  });

  test('without a network the last data stays and the reason is given', () async {
    await feed.refresh();
    remote
      ..failNext = true
      ..failWith = const RepositoryException('no network', failure: RepositoryFailure.unavailable);

    await feed.refresh();

    final snapshot = await feed.watch().first;
    expect(snapshot.incidents, hasLength(2));
    expect(snapshot.sync.failure, SyncFailure.unavailable);
    expect(snapshot.sync.link, ServerLink.offline);
    expect(snapshot.sync.lastRefreshedAt, now);
  });

  test('a server that refuses is still a server that was reached', () async {
    await feed.refresh();
    remote
      ..failNext = true
      ..failWith = const RepositoryException('no', failure: RepositoryFailure.rejected);

    await feed.refresh();

    final snapshot = await feed.watch().first;
    expect(snapshot.sync.failure, SyncFailure.rejected);
    expect(snapshot.sync.link, ServerLink.online);
  });

  test('what the server no longer has disappears with the next refresh', () async {
    await feed.refresh();
    await remote.withdraw(const IncidentId('i-1'));

    await feed.refresh();

    final snapshot = await feed.watch().first;
    expect(snapshot.incidents.map((stored) => stored.id.value), ['i-2']);
  });

  test('a later successful refresh clears the failure', () async {
    remote
      ..failNext = true
      ..failWith = const RepositoryException('no network', failure: RepositoryFailure.unavailable);
    await feed.refresh();

    await feed.refresh();

    final snapshot = await feed.watch().first;
    expect(snapshot.sync.failure, isNull);
    expect(snapshot.sync.hasSynced, isTrue);
  });

  test('while a refresh runs the status says so', () async {
    final gate = Completer<void>();
    final slowFeed = OfflineIncidentFeed(
      remote: _GatedRepository(gate, [incident('i-1')]),
      store: store,
      viewer: marshal,
      now: () => now,
    );
    final snapshots = <IncidentFeedSnapshot>[];
    final subscription = slowFeed.watch().listen(snapshots.add);
    addTearDown(subscription.cancel);

    final running = slowFeed.refresh();
    await pumpEventQueue();
    expect(snapshots.last.sync.refreshing, isTrue);

    gate.complete();
    await running;
    await pumpEventQueue();
    expect(snapshots.last.sync.refreshing, isFalse);
    expect(snapshots.last.incidents, hasLength(1));
  });

  group('the in-memory store behaves like the real one', () {
    test('data of another user is wiped when a different user binds', () async {
      await store.bindTo(marshal.id);
      await store.replaceAll([incident('i-1')], refreshedAt: now);

      await store.bindTo(otherMarshal.id);

      expect(await store.watchIncidents().first, isEmpty);
      expect(await store.watchLastRefresh().first, isNull);
    });

    test('the same user keeps the data when binding again', () async {
      await store.bindTo(marshal.id);
      await store.replaceAll([incident('i-1')], refreshedAt: now);

      await store.bindTo(marshal.id);

      expect(await store.watchIncidents().first, hasLength(1));
      expect(await store.watchLastRefresh().first, now);
    });

    test('clear removes everything', () async {
      await store.bindTo(marshal.id);
      await store.replaceAll([incident('i-1')], refreshedAt: now);

      await store.clear();

      expect(await store.watchIncidents().first, isEmpty);
      expect(await store.watchLastRefresh().first, isNull);
    });
  });
}
