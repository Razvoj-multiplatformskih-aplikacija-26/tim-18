import 'package:domain/domain.dart';

/// Serbian wording for every domain error. The rules themselves live in the
/// domain package; this file only decides what the user reads.
extension DomainErrorMessage on DomainError {
  String get message => switch (this) {
    DescriptionTooShort(:final length) =>
      'Opis mora imati bar ${IncidentDescription.minLength} znakova (uneto: $length).',
    DescriptionTooLong() => 'Opis može imati najviše ${IncidentDescription.maxLength} znakova.',
    InvalidTurnNumber() => 'Broj krivine mora biti od ${TurnNumber.min} do ${TurnNumber.max}.',
    InvalidPenaltyPoints() => 'Kazneni poeni moraju biti od 0 do ${Penalty.maxPoints}.',
    ReasonRequired() => 'Razlog je obavezan.',
    InvalidTransition() => 'Ova promena stanja nije dozvoljena.',
    NotAllowed() => 'Nemate dozvolu za ovu akciju.',
    NotFound() => 'Traženi zapis ne postoji.',
    NotWithdrawable(:final stage, :final at) => _notWithdrawable(stage, at),
    InvalidPosition() =>
      'Pozicija nije dovoljno tačna (dozvoljeno do ${MarshalPosition.maxAccuracyMeters.round()} m). Prijava može i bez nje.',
    WrongApp(:final app) => switch (app) {
      ClientApp.backoffice => 'Backoffice je za osoblje trke.',
      ClientApp.mobile => 'Ova aplikacija je za marshale.',
    },
  };
}

/// The direction acted first. Said with what it did and when (the same clock as
/// "Potvrđen u" on the incident: `formatTime`, UTC), so
/// a marshal whose withdrawal arrived late knows why it does not count.
String _notWithdrawable(IncidentStage? stage, DateTime? at) {
  final done = switch (stage) {
    IncidentStage.confirmed => 'potvrdila ovu prijavu',
    IncidentStage.underReview => 'uzela ovu prijavu u razmatranje',
    IncidentStage.penaltyIssued => 'izrekla kaznu po ovoj prijavi',
    IncidentStage.dismissed => 'odbacila ovu prijavu',
    IncidentStage.reported || null => null,
  };
  if (done == null) return 'Prijava je već u obradi i ne može da se povuče.';
  final when = at == null ? '' : ' u ${_clock(at.toUtc())}';
  return 'Direkcija je$when $done, pre nego što je povlačenje stiglo. Prijava ostaje.';
}

String _clock(DateTime time) => '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
