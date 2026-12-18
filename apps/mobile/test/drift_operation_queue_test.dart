import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/app_database.dart';
import 'package:mobile/data/drift_incident_store.dart';
import 'package:mobile/data/drift_operation_queue.dart';
import 'package:mobile/data/seed_data.dart';

void main() {
  late AppDatabase database;
  late DriftOperationQueue queue;
  final made = DateTime.utc(2026, 12, 20, 14, 30);
  final report = seedIncidents().first;
  const otherMarshal = UserId('u-marshal-2');

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    queue = DriftOperationQueue(database);
  });

  tearDown(() => database.close());

  PendingOperation operation(String key, {UserId? owner, OperationKind kind = OperationKind.report}) =>
      PendingOperation(
        key: key,
        owner: owner ?? demoMarshal.id,
        kind: kind,
        incidentId: report.id,
        incident: kind == OperationKind.report ? report : null,
        createdAt: made,
      );

  test('operations come back in the order they were made, with the whole report', () async {
    await queue.add(operation('k-1'));
    await queue.add(operation('k-2', kind: OperationKind.withdraw));

    final read = await queue.list(demoMarshal.id);
    expect(read.map((stored) => stored.key), ['k-1', 'k-2']);
    expect(read.first.incident, report);
    expect(read.first.createdAt, made);
    expect(read.last.kind, OperationKind.withdraw);
  });

  test('every try is counted and the key never changes', () async {
    await queue.add(operation('k-1'));
    await queue.recordAttempt('k-1');
    await queue.recordAttempt('k-1');
    final read = (await queue.list(demoMarshal.id)).single;
    expect(read.attempts, 2);
    expect(read.key, 'k-1');
  });

  test('a refusal is kept with its rule, also across a restart of the app', () async {
    await queue.add(operation('k-1', kind: OperationKind.withdraw));
    final rule = NotWithdrawable(stage: IncidentStage.confirmed, at: DateTime.utc(2026, 12, 20, 14, 35));
    await queue.reject('k-1', OperationRejection(at: made, rule: rule));

    // A new queue over the same database is what the app sees after a restart.
    final read = (await DriftOperationQueue(database).list(demoMarshal.id)).single;
    expect(read.isRejected, isTrue);
    expect(read.rejection!.rule, rule);
  });

  test('a refusal by a rule this app does not know is kept without one', () async {
    await queue.add(operation('k-1'));
    await queue.reject('k-1', OperationRejection(at: made));
    final read = (await queue.list(demoMarshal.id)).single;
    expect(read.isRejected, isTrue);
    expect(read.rejection!.rule, isNull);
  });

  test('each user sees only their own operations', () async {
    await queue.add(operation('mine'));
    await queue.add(operation('theirs', owner: otherMarshal));
    expect((await queue.list(demoMarshal.id)).map((stored) => stored.key), ['mine']);
    expect((await queue.list(otherMarshal)).map((stored) => stored.key), ['theirs']);
  });

  test('signing out and another user signing in do not touch the queue', () async {
    final store = DriftIncidentStore(database);
    await store.bindTo(demoMarshal.id);
    await queue.add(operation('k-1'));

    await store.clear();
    await store.bindTo(otherMarshal);

    expect((await queue.list(demoMarshal.id)).single.key, 'k-1');
  });

  test('the stream follows every change', () async {
    final lengths = <int>[];
    final subscription = queue.watch(demoMarshal.id).listen((list) => lengths.add(list.length));
    addTearDown(subscription.cancel);

    // drift answers a stream on its own turn: wait for each answer before the
    // next change, or two changes may come out as one.
    Future<void> seen(int length) async {
      while (lengths.isEmpty || lengths.last != length) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    await seen(0);
    await queue.add(operation('k-1'));
    await seen(1);
    await queue.remove('k-1');
    await seen(0);

    expect(lengths.first, 0);
    expect(lengths, contains(1));
    expect(lengths.last, 0);
  });
}
