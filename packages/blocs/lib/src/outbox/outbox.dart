import 'dart:async';
import 'dart:math';

import 'package:domain/domain.dart';

import '../incident_repository.dart';
import '../local_incident_store.dart';
import '../sync_status.dart';
import 'operation_queue.dart';
import 'operation_sender.dart';
import 'outbox_status.dart';
import 'pending_operation.dart';
import 'retry_policy.dart';

/// Schedules a callback; tests pass one they can fire by hand.
typedef Scheduler = Timer Function(Duration delay, void Function() callback);

/// What happened to a withdrawal the user asked for.
enum WithdrawalOutcome {
  /// The report never left the phone: it was taken out of the queue and the
  /// server will never hear of it.
  cancelledLocally,

  /// The withdrawal waits in the queue and goes out with the next try.
  queued,
}

/// The queue of operations of one signed-in user: writes them to the device
/// first, sends them in order, and keeps trying by the [RetryPolicy].
///
///   screen --report/withdraw--> OperationQueue (SQLite) --send--> server
///                                     |                             |
///                                     +---- watch() ---> screen <---+ (answer to LocalIncidentStore)
///
/// Every operation gets its Idempotency-Key when it enters the queue, so a try
/// whose answer was lost can be repeated without a second effect.
class Outbox {
  Outbox({
    required this._queue,
    required this._sender,
    required this._store,
    required this._owner,
    this._policy = const RetryPolicy(),
    DateTime Function()? now,
    String Function()? newKey,
    Scheduler? scheduler,
  }) : _now = now ?? DateTime.now,
       _newKey = newKey ?? newOperationKey,
       _schedule = scheduler ?? Timer.new;

  final OperationQueue _queue;
  final OperationSender _sender;
  final LocalIncidentStore _store;
  final User _owner;
  final RetryPolicy _policy;
  final DateTime Function() _now;
  final String Function() _newKey;
  final Scheduler _schedule;

  /// Called after a run in which the server accepted or refused something, so
  /// the screens can read the server's state again (someone else may have
  /// changed it in the meantime).
  void Function()? onSettled;

  Future<void>? _running;
  var _runAgain = false;
  var _failuresInRow = 0;
  Timer? _timer;
  var _closed = false;

  final _runs = StreamController<_Run>.broadcast();
  _Run _run = const _Run();

  void _setRun(_Run run) {
    _run = run;
    if (!_runs.isClosed) _runs.add(run);
  }

  /// Starts sending what waits from an earlier session (the app was closed
  /// with operations in the queue). No action of the user is needed.
  void start() => unawaited(sendNow());

  /// Puts a new report in the queue and tries to send it right away. The
  /// report is on the screen as soon as this returns, marked as waiting.
  Future<void> report(Incident incident) async {
    await _queue.add(
      PendingOperation(
        key: _newKey(),
        owner: _owner.id,
        kind: OperationKind.report,
        incidentId: incident.id,
        incident: incident,
        createdAt: incident.reportedAt,
      ),
    );
    unawaited(sendNow());
  }

  /// Takes back a report of the user. A report that has not left the phone yet
  /// is simply removed from the queue; otherwise the withdrawal is queued after
  /// it, and the server decides (the direction may have acted first).
  Future<WithdrawalOutcome> withdraw(IncidentId id) async {
    final operations = await _queue.list(_owner.id);
    final unsent = operations
        .where(
          (operation) => operation.isWaiting && operation.kind == OperationKind.report && operation.incidentId == id,
        )
        .firstOrNull;
    // A report that was tried once may have reached the server even if the
    // answer did not reach the phone, so only a report never tried is dropped.
    if (unsent != null && unsent.attempts == 0 && !_isBeingSent(unsent)) {
      await _queue.remove(unsent.key);
      return WithdrawalOutcome.cancelledLocally;
    }
    await _queue.add(
      PendingOperation(
        key: _newKey(),
        owner: _owner.id,
        kind: OperationKind.withdraw,
        incidentId: id,
        createdAt: _now(),
      ),
    );
    unawaited(sendNow());
    return WithdrawalOutcome.queued;
  }

  String? _inFlight;
  bool _isBeingSent(PendingOperation operation) => _inFlight == operation.key;

  /// The user has read why the server refused an operation; it leaves the device.
  Future<void> acknowledge(String key) async {
    final operations = await _queue.list(_owner.id);
    if (operations.any((operation) => operation.key == key && operation.isRejected)) await _queue.remove(key);
  }

  /// How many operations of the user still wait to be sent.
  Future<int> waitingCount() async => (await _queue.list(_owner.id)).where((operation) => operation.isWaiting).length;

  /// Sends everything that waits, in order. Only one run at a time; a call
  /// during a run makes the run look at the queue once more at its end.
  Future<void> sendNow() {
    if (_closed) return Future.value();
    _timer?.cancel();
    _timer = null;
    if (_running != null) {
      _runAgain = true;
      return _running!;
    }
    return _running = _sendAll().whenComplete(() => _running = null);
  }

  Future<void> _sendAll() async {
    var settled = false;
    do {
      _runAgain = false;
      while (!_closed) {
        final step = await _sendNext();
        if (step == _Step.idle) break;
        if (step == _Step.settled) {
          settled = true;
          continue;
        }
        // Stopped: a timer or a new sign-in starts the next run.
        _runAgain = false;
        break;
      }
    } while (_runAgain && !_closed);
    if (settled) onSettled?.call();
  }

  Future<_Step> _sendNext() async {
    final operations = await _queue.list(_owner.id);
    final next = operations.where((operation) => operation.isWaiting).firstOrNull;
    if (next == null) {
      _failuresInRow = 0;
      _setRun(const _Run());
      return _Step.idle;
    }

    _setRun(_Run(sending: true, failure: _run.failure));
    await _queue.recordAttempt(next.key);
    _inFlight = next.key;
    try {
      final stored = await _sender.send(next);
      await _done(next, stored);
      return _Step.settled;
    } on RepositoryException catch (failure) {
      switch (_policy.decide(next, failure)) {
        case RetryDecision.retry:
          _failuresInRow++;
          final delay = _policy.delayAfter(_failuresInRow);
          _setRun(
            _Run(
              failure: failure.failure == RepositoryFailure.unavailable ? SyncFailure.unavailable : SyncFailure.other,
              nextAttemptAt: _now().add(delay),
            ),
          );
          if (!_closed) _timer = _schedule(delay, () => unawaited(sendNow()));
          return _Step.stopped;
        case RetryDecision.waitForSignIn:
          _setRun(const _Run(failure: SyncFailure.sessionExpired));
          return _Step.stopped;
        case RetryDecision.alreadyDone:
          await _done(next, null);
          return _Step.settled;
        case RetryDecision.reject:
          await _queue.reject(next.key, OperationRejection(at: _now(), rule: failure.rule));
          _failuresInRow = 0;
          return _Step.settled;
      }
    } finally {
      _inFlight = null;
    }
  }

  /// The server has it. The queue forgets the operation and the local
  /// database gets the server's version.
  Future<void> _done(PendingOperation operation, Incident? stored) async {
    _failuresInRow = 0;
    await _queue.remove(operation.key);
    try {
      switch (operation.kind) {
        case OperationKind.report:
          if (stored != null) await _store.upsert(stored);
        case OperationKind.withdraw:
          await _store.remove(operation.incidentId);
      }
    } on Exception {
      // The next refresh brings the server's state anyway.
    }
  }

  /// The queue of the user as the screens show it.
  Stream<OutboxStatus> watch() {
    late final StreamController<OutboxStatus> controller;
    StreamSubscription<List<PendingOperation>>? queueSubscription;
    StreamSubscription<_Run>? runSubscription;
    List<PendingOperation>? operations;
    var run = _run;

    void emit() {
      final current = operations;
      if (current == null || controller.isClosed) return;
      controller.add(
        OutboxStatus(
          waiting: [
            for (final operation in current)
              if (operation.isWaiting) operation,
          ],
          rejected: [
            for (final operation in current)
              if (operation.isRejected) operation,
          ],
          sending: run.sending,
          lastFailure: run.failure,
          nextAttemptAt: run.nextAttemptAt,
        ),
      );
    }

    controller = StreamController<OutboxStatus>(
      onListen: () {
        run = _run;
        queueSubscription = _queue.watch(_owner.id).listen((value) {
          operations = value;
          emit();
        }, onError: controller.addError);
        runSubscription = _runs.stream.listen((value) {
          run = value;
          emit();
        });
      },
      onCancel: () async {
        await queueSubscription?.cancel();
        await runSubscription?.cancel();
      },
    );
    return controller.stream;
  }

  /// Stops the timer. What waits stays in the queue for the next session.
  Future<void> close() async {
    _closed = true;
    _timer?.cancel();
    await _runs.close();
  }
}

enum _Step { idle, settled, stopped }

final class _Run {
  const _Run({this.sending = false, this.failure, this.nextAttemptAt});

  final bool sending;
  final SyncFailure? failure;
  final DateTime? nextAttemptAt;
}

final _random = Random.secure();

/// A random UUID (version 4): the Idempotency-Key of one operation.
String newOperationKey() {
  final bytes = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}
