import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

import 'outbox/outbox_status.dart';
import 'sync_status.dart';

sealed class IncidentsState extends Equatable {
  const IncidentsState();
}

final class IncidentsLoading extends IncidentsState {
  const IncidentsLoading();

  @override
  List<Object?> get props => const [];
}

final class IncidentsFailure extends IncidentsState {
  const IncidentsFailure();

  @override
  List<Object?> get props => const [];
}

/// Where the report form currently stands.
///
/// [queued]: written to the queue on the device; it goes to the server by
/// itself (see `Outbox`). The screen says it is saved and waits to be sent.
enum SubmissionStatus { idle, inProgress, rejected, failed, succeeded, queued }

final class IncidentsLoaded extends IncidentsState {
  const IncidentsLoaded({
    required this.incidents,
    this.submission = SubmissionStatus.idle,
    this.submissionError,
    this.sync,
    this.outbox = const OutboxStatus(),
  });

  /// Newest first.
  final List<Incident> incidents;
  final SubmissionStatus submission;

  /// Set only when [submission] is [SubmissionStatus.rejected].
  final DomainError? submissionError;

  /// How fresh [incidents] are and whether the server can be reached. Set when
  /// the data comes from the local database (an [IncidentFeed]); null for a
  /// source that has no such notion (the fake repository).
  final SyncStatus? sync;

  /// What waits in the queue on the device and what the server refused.
  /// Empty for a source without a queue.
  final OutboxStatus outbox;

  bool get isEmpty => incidents.isEmpty;

  IncidentsLoaded withSubmission(SubmissionStatus status, {DomainError? error}) {
    return IncidentsLoaded(
      incidents: incidents,
      submission: status,
      submissionError: error,
      sync: sync,
      outbox: outbox,
    );
  }

  @override
  List<Object?> get props => [incidents, submission, submissionError, sync, outbox];
}
