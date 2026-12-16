import 'sync_status.dart';

/// What the incident screens read: the data from the local database and the
/// state of the link to the server. The screens never wait for the network.
abstract interface class IncidentFeed {
  /// Emits when the stored incidents or the sync state change. The first
  /// event comes as soon as the database has answered.
  Stream<IncidentFeedSnapshot> watch();

  /// Asks the server for fresh data and writes it to the local database.
  /// Never throws: the outcome is part of [SyncStatus] in [watch].
  Future<void> refresh();
}
