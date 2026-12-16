import 'incident_status.dart';

/// The status without its data: what a filter or a column can compare.
enum IncidentStage { reported, confirmed, underReview, penaltyIssued, dismissed }

extension IncidentStatusStage on IncidentStatus {
  IncidentStage get stage => switch (this) {
    Reported() => IncidentStage.reported,
    Confirmed() => IncidentStage.confirmed,
    UnderReview() => IncidentStage.underReview,
    PenaltyIssued() => IncidentStage.penaltyIssued,
    Dismissed() => IncidentStage.dismissed,
  };

  /// When the direction moved the incident to this status; null while it is
  /// only reported.
  DateTime? get decidedAt => switch (this) {
    Reported() => null,
    Confirmed(:final at) || UnderReview(:final at) || PenaltyIssued(:final at) || Dismissed(:final at) => at,
  };
}
