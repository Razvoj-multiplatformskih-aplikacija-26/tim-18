import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

/// What a marshal can do without a signal. Both concern their own reports:
/// nothing here takes a place or money that only the server can hand out.
enum OperationKind {
  /// A new report. Made on the phone with the phone's time, sent later.
  report,

  /// Taking back a report of one's own. The direction may act on the report in
  /// the meantime; then the server refuses (see docs/sinhronizacija.md).
  withdraw,
}

/// Why the server refused an operation. It leaves the queue and is never sent
/// again; it stays on the device only until the user has read why.
final class OperationRejection extends Equatable {
  const OperationRejection({required this.at, this.rule});

  /// When the refusal arrived (device time).
  final DateTime at;

  /// The rule the server refused it by; null for a refusal this app does not
  /// know (a newer server), which the app words in general.
  final DomainError? rule;

  @override
  List<Object?> get props => [at, rule];
}

/// One operation in the queue on the device. It is written to the local
/// database before anything is sent, so it survives a closed app, a dead
/// battery and a lost signal.
final class PendingOperation extends Equatable {
  const PendingOperation({
    required this.key,
    required this.owner,
    required this.kind,
    required this.incidentId,
    required this.createdAt,
    this.incident,
    this.attempts = 0,
    this.rejection,
  });

  /// The Idempotency-Key. Made once, when the operation enters the queue, and
  /// sent with every try: the server applies the operation at most once.
  final String key;

  /// Who made it. It is sent only with this user's login, and only this user
  /// sees it.
  final UserId owner;

  final OperationKind kind;
  final IncidentId incidentId;

  /// The report itself, for [OperationKind.report].
  final Incident? incident;

  /// When the user made it (device time). For a report this is also the time of
  /// the incident: a report made without a signal keeps its own time.
  final DateTime createdAt;

  /// How many times sending was tried.
  final int attempts;

  /// Set when the server refused it.
  final OperationRejection? rejection;

  bool get isRejected => rejection != null;

  /// Still to be sent.
  bool get isWaiting => rejection == null;

  PendingOperation copyWith({int? attempts, OperationRejection? rejection}) => PendingOperation(
    key: key,
    owner: owner,
    kind: kind,
    incidentId: incidentId,
    createdAt: createdAt,
    incident: incident,
    attempts: attempts ?? this.attempts,
    rejection: rejection ?? this.rejection,
  );

  @override
  List<Object?> get props => [key, owner, kind, incidentId, incident, createdAt, attempts, rejection];
}
