import 'package:meta/meta.dart';

import '../errors.dart';
import '../result.dart';

/// Where the marshal stood when they made a report, as the phone measured it.
/// It comes from the device (the location plugin), so it is optional: a phone
/// without the capability, or a marshal who did not allow it, still reports.
@immutable
final class MarshalPosition {
  const MarshalPosition._({required this.latitude, required this.longitude, required this.accuracyMeters});

  /// Degrees, -90 to 90.
  final double latitude;

  /// Degrees, -180 to 180.
  final double longitude;

  /// Radius in meters within which the real position is, as the device says.
  final double accuracyMeters;

  /// Accuracy worse than this says nothing about which part of the track it is.
  static const maxAccuracyMeters = 500.0;

  static Result<MarshalPosition> parse({
    required double latitude,
    required double longitude,
    required double accuracyMeters,
  }) {
    final valid =
        latitude.isFinite &&
        longitude.isFinite &&
        accuracyMeters.isFinite &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180 &&
        accuracyMeters >= 0 &&
        accuracyMeters <= maxAccuracyMeters;
    if (!valid) return Failure(InvalidPosition(accuracyMeters: accuracyMeters));
    return Success(MarshalPosition._(latitude: latitude, longitude: longitude, accuracyMeters: accuracyMeters));
  }

  @override
  bool operator ==(Object other) =>
      other is MarshalPosition &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.accuracyMeters == accuracyMeters;

  @override
  int get hashCode => Object.hash(latitude, longitude, accuracyMeters);

  @override
  String toString() => 'MarshalPosition($latitude, $longitude ±${accuracyMeters}m)';
}
