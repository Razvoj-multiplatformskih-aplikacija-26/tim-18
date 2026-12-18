import 'package:blocs/blocs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marshal_location/marshal_location.dart';
import 'package:mobile/data/plugin_marshal_locator.dart';
import 'package:mobile/text/location_messages.dart';

class _Source implements LocationSource {
  _Source(this.outcome);

  final LocationOutcome outcome;

  @override
  Future<LocationOutcome> currentPosition() async => outcome;
}

void main() {
  Future<LocationResult> resultFor(LocationOutcome outcome) =>
      PluginMarshalLocator(source: _Source(outcome)).currentPosition();

  test('a good fix becomes the domain position and is shown on the form', () async {
    final result = await resultFor(const LocationFix(latitude: 43.99752, longitude: 11.3719, accuracyMeters: 6));
    expect(result, isA<LocationFound>());
    expect(locationMessage(result), '43.99752, 11.37190 (±6 m)');
  });

  test('a fix too imprecise for the track is not attached, and the form says why', () async {
    final result = await resultFor(const LocationFix(latitude: 43.99, longitude: 11.37, accuracyMeters: 1500));
    expect(result, const LocationTooImprecise(1500));
    expect(locationMessage(result), contains('Prijava ide bez nje'));
  });

  test('a platform without native code: the app works and says location is not available', () async {
    final result = await resultFor(const LocationNotSupported());
    expect(result, const LocationUnavailable());
    expect(locationMessage(result), 'Lokacija nije dostupna na ovom uređaju. Prijava ide bez pozicije.');
  });

  test('a refused permission is told apart from location switched off', () async {
    expect(locationMessage(await resultFor(const LocationDenied())), contains('nije dozvoljen'));
    expect(locationMessage(await resultFor(const LocationServicesOff())), contains('isključena'));
  });
}
