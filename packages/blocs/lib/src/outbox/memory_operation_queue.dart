import 'dart:async';

import 'package:domain/domain.dart';

import 'operation_queue.dart';
import 'pending_operation.dart';

/// An [OperationQueue] in memory, for tests and for setups without a database.
/// It behaves like the real one: streams emit the current list when listened to.
class MemoryOperationQueue implements OperationQueue {
  final _operations = <PendingOperation>[];
  final _changes = StreamController<void>.broadcast();

  /// Everything in the queue, of every user, for tests.
  List<PendingOperation> get all => List.unmodifiable(_operations);

  List<PendingOperation> _of(UserId owner) => [
    for (final operation in _operations)
      if (operation.owner == owner) operation,
  ];

  void _replace(String key, PendingOperation Function(PendingOperation operation) change) {
    final index = _operations.indexWhere((operation) => operation.key == key);
    if (index < 0) return;
    _operations[index] = change(_operations[index]);
    _changes.add(null);
  }

  @override
  Future<void> add(PendingOperation operation) async {
    _operations.add(operation);
    _changes.add(null);
  }

  @override
  Stream<List<PendingOperation>> watch(UserId owner) {
    late final StreamController<List<PendingOperation>> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<List<PendingOperation>>(
      onListen: () {
        controller.add(_of(owner));
        subscription = _changes.stream.listen((_) => controller.add(_of(owner)));
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<List<PendingOperation>> list(UserId owner) async => _of(owner);

  @override
  Future<void> recordAttempt(String key) async =>
      _replace(key, (operation) => operation.copyWith(attempts: operation.attempts + 1));

  @override
  Future<void> reject(String key, OperationRejection rejection) async =>
      _replace(key, (operation) => operation.copyWith(rejection: rejection));

  @override
  Future<void> remove(String key) async {
    _operations.removeWhere((operation) => operation.key == key);
    _changes.add(null);
  }
}
