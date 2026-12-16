import 'package:meta/meta.dart';

import 'client_app.dart';
import 'incident/incident_stage.dart';
import 'incident/incident_status.dart';

sealed class DomainError {
  const DomainError();
}

@immutable
final class DescriptionTooShort extends DomainError {
  const DescriptionTooShort(this.length);

  final int length;

  @override
  bool operator ==(Object other) => other is DescriptionTooShort && other.length == length;

  @override
  int get hashCode => Object.hash(DescriptionTooShort, length);

  @override
  String toString() => 'DescriptionTooShort($length)';
}

@immutable
final class DescriptionTooLong extends DomainError {
  const DescriptionTooLong(this.length);

  final int length;

  @override
  bool operator ==(Object other) => other is DescriptionTooLong && other.length == length;

  @override
  int get hashCode => Object.hash(DescriptionTooLong, length);

  @override
  String toString() => 'DescriptionTooLong($length)';
}

@immutable
final class InvalidTurnNumber extends DomainError {
  const InvalidTurnNumber(this.turn);

  final int turn;

  @override
  bool operator ==(Object other) => other is InvalidTurnNumber && other.turn == turn;

  @override
  int get hashCode => Object.hash(InvalidTurnNumber, turn);

  @override
  String toString() => 'InvalidTurnNumber($turn)';
}

@immutable
final class InvalidPenaltyPoints extends DomainError {
  const InvalidPenaltyPoints(this.points);

  final int points;

  @override
  bool operator ==(Object other) => other is InvalidPenaltyPoints && other.points == points;

  @override
  int get hashCode => Object.hash(InvalidPenaltyPoints, points);

  @override
  String toString() => 'InvalidPenaltyPoints($points)';
}

final class ReasonRequired extends DomainError {
  const ReasonRequired();
}

@immutable
final class InvalidTransition extends DomainError {
  const InvalidTransition({required this.from, required this.to});

  final IncidentStatus from;
  final IncidentStatus to;

  @override
  bool operator ==(Object other) =>
      other is InvalidTransition &&
      other.from.runtimeType == from.runtimeType &&
      other.to.runtimeType == to.runtimeType;

  @override
  int get hashCode => Object.hash(InvalidTransition, from.runtimeType, to.runtimeType);

  @override
  String toString() => 'InvalidTransition(${from.runtimeType} -> ${to.runtimeType})';
}

final class NotAllowed extends DomainError {
  const NotAllowed();
}

final class NotFound extends DomainError {
  const NotFound();
}

/// A marshal tried to take back a report that the direction has already acted
/// on. Only a report that is still in the state "reported" can be withdrawn.
///
/// [stage] and [at] say what the direction did and when, so the marshal whose
/// withdrawal lost (it was made without a signal and arrived later) is told
/// why. Both are null when the server that refused is older and did not say.
@immutable
final class NotWithdrawable extends DomainError {
  const NotWithdrawable({this.stage, this.at});

  /// The stage the report was in when the withdrawal arrived.
  final IncidentStage? stage;

  /// When the direction moved it there (server time, UTC).
  final DateTime? at;

  @override
  bool operator ==(Object other) => other is NotWithdrawable && other.stage == stage && other.at == at;

  @override
  int get hashCode => Object.hash(NotWithdrawable, stage, at);

  @override
  String toString() => 'NotWithdrawable(${stage?.name} at $at)';
}

/// A position that is not on Earth, or too imprecise to place the marshal on
/// the track (see `MarshalPosition.maxAccuracyMeters`).
@immutable
final class InvalidPosition extends DomainError {
  const InvalidPosition({required this.accuracyMeters});

  final double accuracyMeters;

  @override
  bool operator ==(Object other) => other is InvalidPosition && other.accuracyMeters == accuracyMeters;

  @override
  int get hashCode => Object.hash(InvalidPosition, accuracyMeters);

  @override
  String toString() => 'InvalidPosition(±${accuracyMeters}m)';
}

/// The user signed in to the wrong application (a marshal in the backoffice,
/// or the direction in the mobile app). [app] is the application that refused.
@immutable
final class WrongApp extends DomainError {
  const WrongApp(this.app);

  final ClientApp app;

  @override
  bool operator ==(Object other) => other is WrongApp && other.app == app;

  @override
  int get hashCode => Object.hash(WrongApp, app);

  @override
  String toString() => 'WrongApp(${app.name})';
}
