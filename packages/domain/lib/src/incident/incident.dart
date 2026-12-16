import 'package:meta/meta.dart';

import '../identifiers.dart';
import 'description.dart';
import 'incident_kind.dart';
import 'incident_status.dart';
import 'marshal_position.dart';
import 'turn_number.dart';

@immutable
final class Incident {
  const Incident({
    required this.id,
    required this.reporterId,
    required this.riderId,
    required this.kind,
    required this.description,
    required this.turn,
    required this.reportedAt,
    this.status = const Reported(),
    this.position,
  });

  final IncidentId id;
  final UserId reporterId;
  final RiderId riderId;
  final IncidentKind kind;
  final IncidentDescription description;
  final TurnNumber turn;
  final DateTime reportedAt;
  final IncidentStatus status;

  /// Where the marshal was when reporting; null when the phone could not say.
  final MarshalPosition? position;

  bool get isOpen => status.isOpen;

  Incident copyWith({IncidentStatus? status}) {
    return Incident(
      id: id,
      reporterId: reporterId,
      riderId: riderId,
      kind: kind,
      description: description,
      turn: turn,
      reportedAt: reportedAt,
      status: status ?? this.status,
      position: position,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Incident &&
      other.id == id &&
      other.reporterId == reporterId &&
      other.riderId == riderId &&
      other.kind == kind &&
      other.description == description &&
      other.turn == turn &&
      other.reportedAt == reportedAt &&
      other.status == status &&
      other.position == position;

  @override
  int get hashCode => Object.hash(id, reporterId, riderId, kind, description, turn, reportedAt, status, position);

  @override
  String toString() => 'Incident($id, $riderId, ${kind.name}, turn ${turn.value}, $status)';
}
