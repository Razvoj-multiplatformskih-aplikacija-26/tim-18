import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

import 'outbox/outbox_status.dart';

/// Why the last refresh did not bring fresh data.
enum SyncFailure {
  /// No answer: no network, the server is down or too slow.
  unavailable,

  /// The login ran out.
  sessionExpired,

  /// The server answered and refused.
  rejected,

  /// Anything else (for example, the local database failed).
  other,
}

/// What the user is told about the link to the server.
enum ServerLink {
  /// Nothing has been tried or stored yet.
  unknown,
  online,
  offline,
}

/// How fresh the data on the screen is. The screen shows it all the time.
final class SyncStatus extends Equatable {
  const SyncStatus({this.lastRefreshedAt, this.refreshing = false, this.failure});

  /// When the server last answered a refresh successfully. Kept on the device,
  /// so it is known after a restart too. Null: nothing was ever stored.
  final DateTime? lastRefreshedAt;

  /// A refresh is running right now.
  final bool refreshing;

  /// Why the last refresh failed; null when it succeeded or none has run yet.
  /// The previous data stays on the screen either way.
  final SyncFailure? failure;

  bool get hasSynced => lastRefreshedAt != null;

  /// A refused request still means the server was reached.
  ServerLink get link {
    if (failure == SyncFailure.unavailable) return ServerLink.offline;
    return hasSynced ? ServerLink.online : ServerLink.unknown;
  }

  @override
  List<Object?> get props => [lastRefreshedAt, refreshing, failure];
}

/// What a screen needs in one piece: the stored incidents (newest first), how
/// fresh they are, and what waits in the queue on the device.
final class IncidentFeedSnapshot extends Equatable {
  const IncidentFeedSnapshot({required this.incidents, required this.sync, this.outbox = const OutboxStatus()});

  /// What the server last sent, plus the reports that wait to be sent.
  final List<Incident> incidents;
  final SyncStatus sync;
  final OutboxStatus outbox;

  @override
  List<Object?> get props => [incidents, sync, outbox];
}
