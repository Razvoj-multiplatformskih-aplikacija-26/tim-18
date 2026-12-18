// The one place where Dart and the native code agree on the messages.
// After a change, generate both sides again (from plugins/marshal_location):
//
//   dart run pigeon --input pigeons/location_api.dart
//
// It writes lib/src/location_api.g.dart and
// ios/marshal_location/Sources/marshal_location/LocationApi.g.swift.
import 'package:pigeon/pigeon.dart';

// LocationReading: one position fix, as CoreLocation gives it.

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/location_api.g.dart',
    swiftOut: 'ios/marshal_location/Sources/marshal_location/LocationApi.g.swift',
  ),
)
class LocationReading {
  LocationReading({required this.latitude, required this.longitude, required this.accuracyMeters});

  /// Degrees.
  double latitude;

  /// Degrees.
  double longitude;

  /// Radius in meters within which the real position is.
  double accuracyMeters;
}

/// Why there is, or is not, a position.
enum LocationStatus {
  /// [LocationAnswer.reading] holds the position.
  ok,

  /// The user did not allow the app to use location.
  permissionDenied,

  /// Location services are switched off on the phone.
  servicesOff,

  /// The phone did not find a position in time (indoors, no sky view).
  failed,
}

class LocationAnswer {
  LocationAnswer({required this.status, this.reading});

  LocationStatus status;
  LocationReading? reading;
}

@HostApi()
abstract class LocationApi {
  /// Asks for permission the first time, then for one fresh position.
  @async
  LocationAnswer currentPosition();
}
