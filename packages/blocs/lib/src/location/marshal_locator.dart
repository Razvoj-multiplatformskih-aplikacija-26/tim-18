import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

/// What the phone could say about where the marshal stands.
sealed class LocationResult extends Equatable {
  const LocationResult();

  @override
  List<Object?> get props => const [];
}

final class LocationFound extends LocationResult {
  const LocationFound(this.position);

  final MarshalPosition position;

  @override
  List<Object?> get props => [position];
}

/// The phone found a position, but too imprecise to place the marshal on the
/// track (the domain rule `MarshalPosition.maxAccuracyMeters`).
final class LocationTooImprecise extends LocationResult {
  const LocationTooImprecise(this.accuracyMeters);

  final double accuracyMeters;

  @override
  List<Object?> get props => [accuracyMeters];
}

/// The user did not allow the app to use location.
final class LocationPermissionDenied extends LocationResult {
  const LocationPermissionDenied();
}

/// Location is switched off on the phone.
final class LocationSwitchedOff extends LocationResult {
  const LocationSwitchedOff();
}

/// No position in time (no view of the sky, for example).
final class LocationNotDetermined extends LocationResult {
  const LocationNotDetermined();
}

/// This device has no such capability (the platform has no implementation).
final class LocationUnavailable extends LocationResult {
  const LocationUnavailable();
}

/// The port to the device's location. The app plugs in an adapter over its
/// own plugin (`plugins/marshal_location`); tests and setups without it use
/// [NoMarshalLocator].
abstract interface class MarshalLocator {
  /// Never throws: every way of not having a position is a [LocationResult].
  Future<LocationResult> currentPosition();
}

/// A device without the capability.
final class NoMarshalLocator implements MarshalLocator {
  const NoMarshalLocator();

  @override
  Future<LocationResult> currentPosition() async => const LocationUnavailable();
}
