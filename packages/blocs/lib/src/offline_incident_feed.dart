import 'dart:async';

import 'package:domain/domain.dart';

import 'incident_feed.dart';
import 'incident_repository.dart';
import 'local_incident_store.dart';
import 'sync_status.dart';

/// The [IncidentFeed] of the app: the local database is the source of the
/// screens, the server only fills it.
///
///   server --refresh()--> LocalIncidentStore --watch()--> IncidentsBloc --> screen
class OfflineIncidentFeed implements IncidentFeed {
  OfflineIncidentFeed({required this._remote, required this._store, required this._viewer, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final IncidentRepository _remote;
  final LocalIncidentStore _store;
  final User _viewer;
  final DateTime Function() _now;

  final _attempts = StreamController<_Attempt>.broadcast();
  _Attempt _attempt = const _Attempt();

  void _setAttempt(_Attempt attempt) {
    _attempt = attempt;
    if (!_attempts.isClosed) _attempts.add(attempt);
  }

  @override
  Future<void> refresh() async {
    if (_attempt.refreshing) return;
    // The failure of the previous try stays visible while the next one runs.
    _setAttempt(_Attempt(refreshing: true, failure: _attempt.failure));
    try {
      final incidents = await _remote.incidentsFor(_viewer);
      await _store.replaceAll(incidents, refreshedAt: _now());
      _setAttempt(const _Attempt());
    } on RepositoryException catch (failure) {
      _setAttempt(_Attempt(failure: _failureOf(failure.failure)));
    } on Exception {
      // The local database failed: the old data stays, the user is told.
      _setAttempt(const _Attempt(failure: SyncFailure.other));
    }
  }

  static SyncFailure _failureOf(RepositoryFailure failure) => switch (failure) {
    RepositoryFailure.unavailable => SyncFailure.unavailable,
    RepositoryFailure.sessionExpired => SyncFailure.sessionExpired,
    RepositoryFailure.rejected => SyncFailure.rejected,
    RepositoryFailure.other => SyncFailure.other,
  };

  @override
  Stream<IncidentFeedSnapshot> watch() {
    late final StreamController<IncidentFeedSnapshot> controller;
    StreamSubscription<List<Incident>>? incidentsSubscription;
    StreamSubscription<DateTime?>? refreshedSubscription;
    StreamSubscription<_Attempt>? attemptSubscription;

    List<Incident>? incidents;
    var refreshedKnown = false;
    DateTime? refreshedAt;
    var attempt = _attempt;

    // Nothing is emitted before the database has answered both questions.
    void emitIfReady() {
      final stored = incidents;
      if (stored == null || !refreshedKnown || controller.isClosed) return;
      controller.add(
        IncidentFeedSnapshot(
          incidents: stored,
          sync: SyncStatus(lastRefreshedAt: refreshedAt, refreshing: attempt.refreshing, failure: attempt.failure),
        ),
      );
    }

    controller = StreamController<IncidentFeedSnapshot>(
      onListen: () {
        attempt = _attempt;
        incidentsSubscription = _store.watchIncidents().listen((value) {
          incidents = value;
          emitIfReady();
        }, onError: controller.addError);
        refreshedSubscription = _store.watchLastRefresh().listen((value) {
          refreshedAt = value;
          refreshedKnown = true;
          emitIfReady();
        }, onError: controller.addError);
        attemptSubscription = _attempts.stream.listen((value) {
          attempt = value;
          emitIfReady();
        });
      },
      onCancel: () async {
        await incidentsSubscription?.cancel();
        await refreshedSubscription?.cancel();
        await attemptSubscription?.cancel();
      },
    );
    return controller.stream;
  }
}

final class _Attempt {
  const _Attempt({this.refreshing = false, this.failure});

  final bool refreshing;
  final SyncFailure? failure;
}
