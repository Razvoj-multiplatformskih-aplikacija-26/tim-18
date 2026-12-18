import 'package:flutter/services.dart';

import 'location_api.g.dart';

/// What the phone said about its position. The plugin knows nothing of the
/// race domain; the app's adapter turns this into the domain's position.
sealed class LocationOutcome {
  const LocationOutcome();
}

final class LocationFix extends LocationOutcome {
  const LocationFix({required this.latitude, required this.longitude, required this.accuracyMeters});

  final double latitude;
  final double longitude;
  final double accuracyMeters;
}

/// The user did not allow the app to use location.
final class LocationDenied extends LocationOutcome {
  const LocationDenied();
}

/// Location services are off on the phone.
final class LocationServicesOff extends LocationOutcome {
  const LocationServicesOff();
}

/// No position in time.
final class LocationNotFound extends LocationOutcome {
  const LocationNotFound();
}

/// This platform has no implementation (Android, web, desktop), or the native
/// side did not answer.
final class LocationNotSupported extends LocationOutcome {
  const LocationNotSupported();
}

abstract interface class LocationSource {
  Future<LocationOutcome> currentPosition();
}

/// Chosen per platform when the app starts: [PigeonLocationSource] where there
/// is native code, [UnsupportedLocationSource] everywhere else.
abstract final class MarshalLocationPlatform {
  static LocationSource instance = PigeonLocationSource();
}

/// The native side, through the channel that Pigeon generates.
final class PigeonLocationSource implements LocationSource {
  PigeonLocationSource({LocationApi? api}) : _api = api ?? LocationApi();

  final LocationApi _api;

  @override
  Future<LocationOutcome> currentPosition() async {
    final LocationAnswer answer;
    try {
      answer = await _api.currentPosition();
    } on PlatformException {
      // No handler on the other side of the channel, or it failed.
      return const LocationNotSupported();
    } on MissingPluginException {
      return const LocationNotSupported();
    }
    final reading = answer.reading;
    return switch (answer.status) {
      LocationStatus.ok when reading != null => LocationFix(
        latitude: reading.latitude,
        longitude: reading.longitude,
        accuracyMeters: reading.accuracyMeters,
      ),
      LocationStatus.ok || LocationStatus.failed => const LocationNotFound(),
      LocationStatus.permissionDenied => const LocationDenied(),
      LocationStatus.servicesOff => const LocationServicesOff(),
    };
  }
}

/// Platforms without native code: the app still runs and tells the user.
final class UnsupportedLocationSource implements LocationSource {
  static void registerWith() => MarshalLocationPlatform.instance = UnsupportedLocationSource();

  @override
  Future<LocationOutcome> currentPosition() async => const LocationNotSupported();
}
