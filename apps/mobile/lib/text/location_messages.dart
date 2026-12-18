import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';

import 'labels.dart';

/// What the report form says about the position. Every case where there is
/// none says why, and that the report goes without it.
String locationMessage(LocationResult result) => switch (result) {
  LocationFound(:final position) => positionLabel(position),
  LocationTooImprecise(:final accuracyMeters) =>
    'Pozicija je previše netačna (±${accuracyMeters.round()} m, dozvoljeno '
        '${MarshalPosition.maxAccuracyMeters.round()} m). Prijava ide bez nje.',
  LocationPermissionDenied() =>
    'Pristup lokaciji nije dozvoljen. Prijava ide bez pozicije; '
        'dozvolu možete dati u Podešavanjima telefona.',
  LocationSwitchedOff() => 'Lokacija je isključena na telefonu. Prijava ide bez pozicije.',
  LocationNotDetermined() => 'Pozicija nije određena (nema signala sa satelita). Prijava ide bez nje.',
  LocationUnavailable() => 'Lokacija nije dostupna na ovom uređaju. Prijava ide bez pozicije.',
};
