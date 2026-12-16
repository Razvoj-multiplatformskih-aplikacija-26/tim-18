import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

import 'incident_feed.dart';
import 'incident_repository.dart';
import 'incidents_event.dart';
import 'incidents_state.dart';
import 'sync_status.dart';

class IncidentsBloc extends Bloc<IncidentsEvent, IncidentsState> {
  IncidentsBloc({
    required this._repository,
    required this._user,
    required this._newId,
    this._feed,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const IncidentsLoading()) {
    on<IncidentsRequested>(_onRequested);
    on<IncidentReported>(_onReported);
    on<IncidentWithdrawn>(_onWithdrawn);
    on<IncidentConfirmed>(
      (event, emit) => _decide(event.incidentId, (incident) => confirmIncident(incident, by: _user, now: _now()), emit),
    );
    on<IncidentReviewStarted>(
      (event, emit) => _decide(event.incidentId, (incident) => startReview(incident, by: _user, now: _now()), emit),
    );
    on<IncidentPenalized>((event, emit) => _decide(event.incidentId, (incident) => _penalize(incident, event), emit));
    on<IncidentDismissed>(
      (event, emit) => _decide(
        event.incidentId,
        (incident) => dismissIncident(incident, by: _user, now: _now(), reason: event.reason),
        emit,
      ),
    );
  }

  final IncidentRepository _repository;
  final User _user;
  final IncidentId Function() _newId;
  final DateTime Function() _now;

  /// When set, the list comes from the local database through this feed and
  /// the server only refreshes it. Without it the list is read straight from
  /// the repository (the fake setup).
  final IncidentFeed? _feed;
  var _watching = false;

  Future<void> _onRequested(IncidentsRequested event, Emitter<IncidentsState> emit) async {
    final feed = _feed;
    if (feed != null) {
      // The first request starts listening to the database; every later one
      // only asks the server again, and the result arrives through the stream.
      if (_watching) {
        await feed.refresh();
        return;
      }
      _watching = true;
      unawaited(feed.refresh());
      await emit.forEach<IncidentFeedSnapshot>(
        feed.watch(),
        onData: _fromSnapshot,
        onError: (error, stackTrace) => const IncidentsFailure(),
      );
      return;
    }
    if (state is! IncidentsLoading) emit(const IncidentsLoading());
    try {
      final incidents = await _repository.incidentsFor(_user);
      emit(IncidentsLoaded(incidents: _newestFirst(incidents)));
    } on RepositoryException {
      emit(const IncidentsFailure());
    }
  }

  /// What the screen shows for what the database holds. Nothing stored and
  /// nothing fetched yet is loading, or a failure when the first try failed.
  IncidentsState _fromSnapshot(IncidentFeedSnapshot snapshot) {
    final sync = snapshot.sync;
    if (!sync.hasSynced) {
      return !sync.refreshing && sync.failure != null ? const IncidentsFailure() : const IncidentsLoading();
    }
    final current = state;
    return IncidentsLoaded(
      incidents: snapshot.incidents,
      submission: current is IncidentsLoaded ? current.submission : SubmissionStatus.idle,
      submissionError: current is IncidentsLoaded ? current.submissionError : null,
      sync: sync,
    );
  }

  Future<void> _onReported(IncidentReported event, Emitter<IncidentsState> emit) async {
    final current = state;
    if (current is! IncidentsLoaded || current.submission == SubmissionStatus.inProgress) return;

    final result = reportIncident(
      id: _newId(),
      by: _user,
      riderId: event.riderId,
      kind: event.kind,
      description: event.description,
      turn: event.turn,
      now: _now(),
    );

    final incident = result.valueOrNull;
    if (incident == null) {
      emit(current.withSubmission(SubmissionStatus.rejected, error: result.errorOrNull));
      return;
    }

    emit(current.withSubmission(SubmissionStatus.inProgress));
    try {
      final saved = await _repository.save(incident);
      emit(
        IncidentsLoaded(
          incidents: _newestFirst([saved, ...current.incidents]),
          submission: SubmissionStatus.succeeded,
          sync: current.sync,
        ),
      );
    } on RepositoryException catch (failure) {
      _failed(current, failure, emit);
    }
  }

  /// Every decision of the direction goes through here: the domain function
  /// decides whether it is allowed, the repository stores the result.
  Future<void> _decide(
    IncidentId incidentId,
    Result<Incident> Function(Incident incident) decision,
    Emitter<IncidentsState> emit,
  ) async {
    final current = state;
    if (current is! IncidentsLoaded || current.submission == SubmissionStatus.inProgress) return;

    final incident = current.incidents.where((candidate) => candidate.id == incidentId).firstOrNull;
    if (incident == null) {
      emit(current.withSubmission(SubmissionStatus.rejected, error: const NotFound()));
      return;
    }

    final result = decision(incident);
    final decided = result.valueOrNull;
    if (decided == null) {
      emit(current.withSubmission(SubmissionStatus.rejected, error: result.errorOrNull));
      return;
    }

    emit(current.withSubmission(SubmissionStatus.inProgress));
    try {
      final saved = await _repository.update(decided);
      emit(
        IncidentsLoaded(
          incidents: _newestFirst([for (final stored in current.incidents) stored.id == saved.id ? saved : stored]),
          submission: SubmissionStatus.succeeded,
          sync: current.sync,
        ),
      );
    } on RepositoryException catch (failure) {
      _failed(current, failure, emit);
    }
  }

  Future<void> _onWithdrawn(IncidentWithdrawn event, Emitter<IncidentsState> emit) async {
    final current = state;
    if (current is! IncidentsLoaded || current.submission == SubmissionStatus.inProgress) return;

    final incident = current.incidents.where((candidate) => candidate.id == event.incidentId).firstOrNull;
    if (incident == null) {
      emit(current.withSubmission(SubmissionStatus.rejected, error: const NotFound()));
      return;
    }

    final error = withdrawIncident(incident, by: _user).errorOrNull;
    if (error != null) {
      emit(current.withSubmission(SubmissionStatus.rejected, error: error));
      return;
    }

    emit(current.withSubmission(SubmissionStatus.inProgress));
    try {
      await _repository.withdraw(incident.id);
      emit(
        IncidentsLoaded(
          incidents: [
            for (final stored in current.incidents)
              if (stored.id != incident.id) stored,
          ],
          submission: SubmissionStatus.succeeded,
          sync: current.sync,
        ),
      );
    } on RepositoryException catch (failure) {
      _failed(current, failure, emit);
    }
  }

  /// A call did not go through. When the server refused it with a rule this
  /// client knows, that rule is what the user sees; anything else is a plain
  /// failure. When the server answered with a refusal the list is loaded again,
  /// because what the server holds is what is true (someone else may have
  /// acted first).
  void _failed(IncidentsLoaded current, RepositoryException failure, Emitter<IncidentsState> emit) {
    final rule = failure.rule;
    emit(
      rule != null
          ? current.withSubmission(SubmissionStatus.rejected, error: rule)
          : current.withSubmission(SubmissionStatus.failed),
    );
    if (failure.failure == RepositoryFailure.rejected) add(const IncidentsRequested());
  }

  Result<Incident> _penalize(Incident incident, IncidentPenalized event) {
    final penalty = Penalty.parse(event.kind, event.points);
    final error = penalty.errorOrNull;
    if (error != null) return Failure(error);
    return issuePenalty(incident, by: _user, now: _now(), penalty: penalty.valueOrNull!);
  }

  static List<Incident> _newestFirst(List<Incident> incidents) {
    final sorted = [...incidents];
    sorted.sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
    return sorted;
  }
}
