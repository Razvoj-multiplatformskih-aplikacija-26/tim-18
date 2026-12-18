import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:marshal_location/marshal_location.dart';

/// The adapter between the port of the shared code ([MarshalLocator]) and our
/// own plugin (`plugins/marshal_location`, Swift on iOS). The screens never
/// see the plugin; on a platform without native code the plugin answers
/// "not supported" and the screen says location is not available.
final class PluginMarshalLocator implements MarshalLocator {
  PluginMarshalLocator({this._source});

  final LocationSource? _source;

  @override
  Future<LocationResult> currentPosition() async {
    final LocationOutcome outcome;
    try {
      outcome = await (_source ?? MarshalLocationPlatform.instance).currentPosition();
    } on Exception {
      return const LocationNotDetermined();
    }
    return switch (outcome) {
      LocationFix(:final latitude, :final longitude, :final accuracyMeters) => _checked(
        latitude,
        longitude,
        accuracyMeters,
      ),
      LocationDenied() => const LocationPermissionDenied(),
      LocationServicesOff() => const LocationSwitchedOff(),
      LocationNotFound() => const LocationNotDetermined(),
      LocationNotSupported() => const LocationUnavailable(),
    };
  }

  /// The domain decides whether the fix is good enough for a report.
  static LocationResult _checked(double latitude, double longitude, double accuracyMeters) {
    final parsed = MarshalPosition.parse(latitude: latitude, longitude: longitude, accuracyMeters: accuracyMeters);
    final position = parsed.valueOrNull;
    return position == null ? LocationTooImprecise(accuracyMeters) : LocationFound(position);
  }
}
