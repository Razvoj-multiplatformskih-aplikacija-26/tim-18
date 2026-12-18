import 'package:domain/domain.dart';

import 'pending_operation.dart';

/// The port to the durable queue on the device. The app supplies it on SQLite
/// (drift); tests use [MemoryOperationQueue].
///
/// Operations of every user who signed in on the device can be in it at once;
/// each call names whose operations it means, so nothing of one user is ever
/// shown to or sent for another.
abstract interface class OperationQueue {
  /// Writes a new operation at the end of the queue.
  Future<void> add(PendingOperation operation);

  /// The operations of [owner], oldest first, the refused ones included.
  /// Emits the current list when listened to and again after every change.
  Stream<List<PendingOperation>> watch(UserId owner);

  /// The same, read once.
  Future<List<PendingOperation>> list(UserId owner);

  /// Counts one more try of the operation with [key].
  Future<void> recordAttempt(String key);

  /// Marks the operation with [key] as refused by the server.
  Future<void> reject(String key, OperationRejection rejection);

  /// Removes the operation with [key]: it went through, the user cancelled it
  /// before it left the phone, or the user has read why it was refused.
  Future<void> remove(String key);
}
