import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

import '../sync_status.dart';
import 'pending_operation.dart';

/// What the screens show about the queue: what still waits, what the server
/// refused, and why the waiting ones have not gone out yet.
final class OutboxStatus extends Equatable {
  const OutboxStatus({
    this.waiting = const [],
    this.rejected = const [],
    this.sending = false,
    this.lastFailure,
    this.nextAttemptAt,
  });

  /// Oldest first.
  final List<PendingOperation> waiting;

  /// Refused by the server and not yet read by the user, oldest first.
  final List<PendingOperation> rejected;

  /// A try is running right now.
  final bool sending;

  /// Why the last try did not go through: no connection or an expired login.
  /// Null when the last try went through or none was made.
  final SyncFailure? lastFailure;

  /// When the queue tries again by itself (device time); null when it is not
  /// waiting for a timer.
  final DateTime? nextAttemptAt;

  bool get isEmpty => waiting.isEmpty && rejected.isEmpty;

  /// Reports made on this phone that the server has not confirmed yet.
  Set<IncidentId> get waitingReports => {
    for (final operation in waiting)
      if (operation.kind == OperationKind.report) operation.incidentId,
  };

  /// Reports whose withdrawal has not reached the server yet.
  Set<IncidentId> get waitingWithdrawals => {
    for (final operation in waiting)
      if (operation.kind == OperationKind.withdraw) operation.incidentId,
  };

  /// The refusal that concerns [id], if the user has not read it yet.
  PendingOperation? rejectionFor(IncidentId id) {
    for (final operation in rejected.reversed) {
      if (operation.incidentId == id) return operation;
    }
    return null;
  }

  @override
  List<Object?> get props => [waiting, rejected, sending, lastFailure, nextAttemptAt];
}

/// The list the screens show: what the server last sent, plus the reports
/// that wait in the queue (newest first). A report the server already has is
/// not added twice.
List<Incident> withWaitingReports(List<Incident> stored, List<PendingOperation> waiting) {
  final known = {for (final incident in stored) incident.id};
  final merged = [
    ...stored,
    for (final operation in waiting)
      if (operation.kind == OperationKind.report && operation.incident != null && !known.contains(operation.incidentId))
        operation.incident!,
  ];
  merged.sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
  return merged;
}
