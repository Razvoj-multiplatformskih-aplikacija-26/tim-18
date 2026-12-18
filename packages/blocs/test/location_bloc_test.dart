import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

class _Locator implements MarshalLocator {
  _Locator(this.result);

  final LocationResult result;
  var calls = 0;

  @override
  Future<LocationResult> currentPosition() async {
    calls++;
    return result;
  }
}

void main() {
  final position = MarshalPosition.parse(latitude: 43.99752, longitude: 11.3719, accuracyMeters: 6).valueOrNull!;

  Future<List<LocationState>> statesFor(MarshalLocator locator) async {
    final bloc = LocationBloc(locator);
    addTearDown(bloc.close);
    final states = <LocationState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);
    bloc.add(const LocationRequested());
    await pumpEventQueue();
    return states;
  }

  test('a position from the device reaches the form through the port', () async {
    expect(await statesFor(_Locator(LocationFound(position))), [
      const LocationLocating(),
      LocationKnown(LocationFound(position)),
    ]);
  });

  test('a device without the capability says so, it does not fail', () async {
    expect(await statesFor(const NoMarshalLocator()), [
      const LocationLocating(),
      const LocationKnown(LocationUnavailable()),
    ]);
  });

  test('a refused permission is a state of its own', () async {
    expect(
      (await statesFor(_Locator(const LocationPermissionDenied()))).last,
      const LocationKnown(LocationPermissionDenied()),
    );
  });
}
