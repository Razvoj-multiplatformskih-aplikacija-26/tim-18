import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  late FakeIncidentRepository remote;
  late MemoryIncidentStore store;
  final now = DateTime.utc(2026, 12, 13, 10);

  IncidentsBloc build() {
    final bloc = IncidentsBloc(
      repository: OfflineIncidentRepository(remote: remote, store: store),
      feed: OfflineIncidentFeed(remote: remote, store: store, viewer: marshal, now: () => now),
      user: marshal,
      newId: () => const IncidentId('new'),
      now: () => now,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  setUp(() {
    remote = FakeIncidentRepository([incident('i-1')]);
    store = MemoryIncidentStore();
  });

  test('the list is read from the database after the first refresh', () async {
    final bloc = build();
    final expectation = expectLater(
      bloc.stream,
      emitsThrough(
        isA<IncidentsLoaded>()
            .having((state) => state.incidents, 'incidents', hasLength(1))
            .having((state) => state.sync?.link, 'link', ServerLink.online)
            .having((state) => state.sync?.lastRefreshedAt, 'refreshed', now),
      ),
    );
    bloc.add(const IncidentsRequested());
    await expectation;
  });

  test('without a network the stored data stays on the screen, with the reason', () async {
    await store.replaceAll([incident('i-9')], refreshedAt: DateTime.utc(2026, 12, 12, 8));
    remote
      ..failNext = true
      ..failWith = const RepositoryException('offline', failure: RepositoryFailure.unavailable);
    final bloc = build();
    final expectation = expectLater(
      bloc.stream,
      emitsThrough(
        isA<IncidentsLoaded>()
            .having((state) => state.sync?.failure, 'failure', SyncFailure.unavailable)
            .having((state) => state.sync?.link, 'link', ServerLink.offline)
            .having((state) => state.incidents.single.id, 'id', const IncidentId('i-9')),
      ),
    );
    bloc.add(const IncidentsRequested());
    await expectation;
  });

  test('offline on the very first start is a failure, and a retry loads the data', () async {
    remote
      ..failNext = true
      ..failWith = const RepositoryException('offline', failure: RepositoryFailure.unavailable);
    final bloc = build();
    final failed = expectLater(bloc.stream, emitsThrough(isA<IncidentsFailure>()));
    bloc.add(const IncidentsRequested());
    await failed;

    final loaded = expectLater(
      bloc.stream,
      emitsThrough(isA<IncidentsLoaded>().having((state) => state.incidents, 'incidents', hasLength(1))),
    );
    bloc.add(const IncidentsRequested());
    await loaded;
  });

  test('a saved report is written to the database', () async {
    final bloc = build();
    final loaded = expectLater(bloc.stream, emitsThrough(isA<IncidentsLoaded>()));
    bloc.add(const IncidentsRequested());
    await loaded;

    final saved = expectLater(
      bloc.stream,
      emitsThrough(
        isA<IncidentsLoaded>()
            .having((state) => state.submission, 'submission', SubmissionStatus.succeeded)
            .having((state) => state.incidents, 'incidents', hasLength(2)),
      ),
    );
    bloc.add(
      const IncidentReported(
        riderId: rider93,
        kind: IncidentKind.trackLimits,
        description: 'Vozač je prešao liniju staze u krivini.',
        turn: 5,
      ),
    );
    await saved;

    expect(await store.watchIncidents().first, hasLength(2));
  });

  test('a withdrawn report is removed from the database', () async {
    final bloc = build();
    final loaded = expectLater(bloc.stream, emitsThrough(isA<IncidentsLoaded>()));
    bloc.add(const IncidentsRequested());
    await loaded;

    final withdrawn = expectLater(
      bloc.stream,
      emitsThrough(
        isA<IncidentsLoaded>().having((state) => state.submission, 'submission', SubmissionStatus.succeeded),
      ),
    );
    bloc.add(const IncidentWithdrawn(IncidentId('i-1')));
    await withdrawn;

    expect(await store.watchIncidents().first, isEmpty);
  });
}
