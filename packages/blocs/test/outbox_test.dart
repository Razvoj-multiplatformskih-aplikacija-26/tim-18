import 'dart:async';

import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fakes.dart';

/// A server for the queue: it answers what the test tells it to and remembers
/// every key it was sent.
class _FakeSender implements OperationSender {
  final sentKeys = <String>[];
  final applied = <String>{};
  final failures = <RepositoryException>[];

  @override
  Future<Incident?> send(PendingOperation operation) async {
    sentKeys.add(operation.key);
    if (failures.isNotEmpty) throw failures.removeAt(0);
    // Like the server: the same key never has a second effect.
    applied.add(operation.key);
    return operation.incident;
  }
}

/// Timers the test fires by hand.
class _ManualScheduler {
  final delays = <Duration>[];
  final _callbacks = <void Function()>[];

  Timer call(Duration delay, void Function() callback) {
    delays.add(delay);
    _callbacks.add(callback);
    return Timer(const Duration(days: 1), () {});
  }

  void fireLast() => _callbacks.removeLast()();
}

const _offline = RepositoryException('no network', failure: RepositoryFailure.unavailable);

void main() {
  late MemoryOperationQueue queue;
  late MemoryIncidentStore store;
  late _FakeSender sender;
  late _ManualScheduler scheduler;
  var keys = 0;

  Outbox outboxFor(User user) {
    final outbox = Outbox(
      queue: queue,
      sender: sender,
      store: store,
      owner: user,
      now: () => raceStart,
      newKey: () => 'key-${++keys}',
      scheduler: scheduler.call,
    );
    addTearDown(outbox.close);
    return outbox;
  }

  setUp(() {
    queue = MemoryOperationQueue();
    store = MemoryIncidentStore();
    sender = _FakeSender();
    scheduler = _ManualScheduler();
    keys = 0;
  });

  test('a report goes to the queue with its key and, when the server takes it, to the database', () async {
    final outbox = outboxFor(marshal);
    await outbox.report(incident('i-1'));
    await outbox.sendNow();

    expect(sender.sentKeys, ['key-1']);
    expect(queue.all, isEmpty);
    expect(store.stored.map((stored) => stored.id.value), ['i-1']);
  });

  test('without a network the report stays, waits, and is sent again with the same key', () async {
    final outbox = outboxFor(marshal);
    sender.failures.addAll([_offline, _offline]);

    await outbox.report(incident('i-1'));
    await outbox.sendNow();
    expect(queue.all.single.isWaiting, isTrue);
    expect(scheduler.delays, [const Duration(seconds: 2)]);

    scheduler.fireLast();
    await pumpEventQueue();
    expect(scheduler.delays.last, const Duration(seconds: 4), reason: 'twice as long each time');

    scheduler.fireLast();
    await pumpEventQueue();
    expect(sender.sentKeys, ['key-1', 'key-1', 'key-1']);
    expect(sender.applied, {'key-1'});
    expect(queue.all, isEmpty);
  });

  test('the wait never grows past a minute', () {
    const policy = RetryPolicy();
    expect(policy.delayAfter(1), const Duration(seconds: 2));
    expect(policy.delayAfter(5), const Duration(seconds: 32));
    expect(policy.delayAfter(6), const Duration(seconds: 60));
    expect(policy.delayAfter(1000), const Duration(seconds: 60));
  });

  test('a queue left by a closed app is sent when the next session starts, without the user', () async {
    final first = outboxFor(marshal);
    sender.failures.add(_offline);
    await first.report(incident('i-1'));
    await first.sendNow();
    await first.close();

    // The app is started again: a new outbox over the same (durable) queue.
    final second = outboxFor(marshal);
    second.start();
    await pumpEventQueue();
    expect(queue.all, isEmpty);
    expect(sender.applied, {'key-1'});
  });

  test('a refused operation leaves the queue, is kept with the reason and is never sent again', () async {
    final outbox = outboxFor(marshal);
    await store.upsert(incident('i-1'));
    final refusal = NotWithdrawable(stage: IncidentStage.confirmed, at: raceStart);
    sender.failures.add(RepositoryException('refused', failure: RepositoryFailure.rejected, rule: refusal));
    var settled = 0;
    outbox.onSettled = () => settled++;

    await outbox.withdraw(const IncidentId('i-1'));
    await pumpEventQueue();
    await outbox.sendNow();

    final kept = queue.all.single;
    expect(kept.isRejected, isTrue);
    expect(kept.rejection!.rule, refusal);
    expect(sender.sentKeys, ['key-1'], reason: 'not sent a second time');
    expect(settled, greaterThan(0), reason: 'the screens read the server again');

    final status = await outbox.watch().first;
    expect(status.waiting, isEmpty);
    expect(status.rejectionFor(const IncidentId('i-1'))?.key, 'key-1');

    await outbox.acknowledge('key-1');
    expect(queue.all, isEmpty);
  });

  test('an expired login stops the queue without losing anything', () async {
    final outbox = outboxFor(marshal);
    sender.failures.add(const RepositoryException('expired', failure: RepositoryFailure.sessionExpired));
    await outbox.report(incident('i-1'));
    await outbox.sendNow();

    expect(queue.all.single.isWaiting, isTrue);
    expect(scheduler.delays, isEmpty, reason: 'nothing is tried until the user signs in again');
    expect((await outbox.watch().first).lastFailure, SyncFailure.sessionExpired);
  });

  test('a report that never left the phone is withdrawn by taking it out of the queue', () async {
    final outbox = outboxFor(marshal);
    // Blocked sending: the report is in the queue, never tried.
    await queue.add(
      PendingOperation(
        key: 'k',
        owner: marshal.id,
        kind: OperationKind.report,
        incidentId: const IncidentId('i-1'),
        incident: incident('i-1'),
        createdAt: raceStart,
      ),
    );
    expect(await outbox.withdraw(const IncidentId('i-1')), WithdrawalOutcome.cancelledLocally);
    expect(queue.all, isEmpty);
    expect(sender.sentKeys, isEmpty);
  });

  test('a report that may have reached the server is withdrawn through the server, after it', () async {
    final outbox = outboxFor(marshal);
    sender.failures.addAll([_offline, _offline]);
    await outbox.report(incident('i-1'));
    await outbox.sendNow();

    expect(await outbox.withdraw(const IncidentId('i-1')), WithdrawalOutcome.queued);
    await pumpEventQueue();
    expect(queue.all.map((operation) => operation.kind), [OperationKind.report, OperationKind.withdraw]);

    await outbox.sendNow();
    expect(sender.applied.toList(), ['key-1', 'key-2'], reason: 'in the order they were made');
    expect(store.stored, isEmpty);
  });

  test('a withdrawal of a report that is already gone counts as done (the same intention)', () async {
    final outbox = outboxFor(marshal);
    sender.failures.add(const RepositoryException('gone', failure: RepositoryFailure.rejected, rule: NotFound()));
    await outbox.withdraw(const IncidentId('i-1'));
    await outbox.sendNow();
    expect(queue.all, isEmpty);
  });

  test('operations of another user are neither shown nor sent', () async {
    await queue.add(
      PendingOperation(
        key: 'theirs',
        owner: otherMarshal.id,
        kind: OperationKind.report,
        incidentId: const IncidentId('i-9'),
        incident: incident('i-9', reporterId: otherMarshal.id),
        createdAt: raceStart,
      ),
    );
    final outbox = outboxFor(marshal);
    await outbox.sendNow();

    expect(sender.sentKeys, isEmpty);
    expect((await outbox.watch().first).isEmpty, isTrue);
    expect(queue.all.single.key, 'theirs', reason: 'kept for their next sign-in');
  });

  group('the feed with a queue', () {
    test('a waiting report is on the list at once and marked as waiting', () async {
      final remote = FakeIncidentRepository([incident('i-1')]);
      final outbox = outboxFor(marshal);
      final feed = OfflineIncidentFeed(
        remote: remote,
        store: store,
        viewer: marshal,
        outbox: outbox,
        now: () => raceStart,
      );
      await feed.refresh();

      sender.failures.add(_offline);
      await outbox.report(incident('i-2', minutes: 10));
      await pumpEventQueue();

      final snapshot = await feed.watch().first;
      expect(snapshot.incidents.map((stored) => stored.id.value), ['i-2', 'i-1']);
      expect(snapshot.outbox.waitingReports, {const IncidentId('i-2')});
    });

    test('a refresh that reaches the server sends what waits', () async {
      final remote = FakeIncidentRepository();
      final outbox = outboxFor(marshal);
      final feed = OfflineIncidentFeed(
        remote: remote,
        store: store,
        viewer: marshal,
        outbox: outbox,
        now: () => raceStart,
      );
      sender.failures.add(_offline);
      await outbox.report(incident('i-1'));
      await outbox.sendNow();
      expect(queue.all, hasLength(1));

      await feed.refresh();
      await pumpEventQueue();
      expect(queue.all, isEmpty);
    });
  });
}
