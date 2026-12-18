import 'package:flutter_test/flutter_test.dart';
import 'package:marshal_location/marshal_location.dart';
import 'package:marshal_location/src/location_api.g.dart';

const channel = 'dev.flutter.pigeon.marshal_location.LocationApi.currentPosition';

/// Plays the native side: answers on the Pigeon channel.
void answerOnChannel(LocationAnswer answer) {
  const codec = LocationApi.pigeonChannelCodec;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
    channel,
    (message) async => codec.encodeMessage([answer]),
  );
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, null),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a position crosses the channel with every field', () async {
    answerOnChannel(
      LocationAnswer(
        status: LocationStatus.ok,
        reading: LocationReading(latitude: 43.99752, longitude: 11.3719, accuracyMeters: 6),
      ),
    );
    final outcome = await PigeonLocationSource().currentPosition();
    expect(outcome, isA<LocationFix>());
    final fix = outcome as LocationFix;
    expect((fix.latitude, fix.longitude, fix.accuracyMeters), (43.99752, 11.3719, 6.0));
  });

  test('every reason the native side gives has its own outcome', () async {
    answerOnChannel(LocationAnswer(status: LocationStatus.permissionDenied));
    expect(await PigeonLocationSource().currentPosition(), isA<LocationDenied>());

    answerOnChannel(LocationAnswer(status: LocationStatus.servicesOff));
    expect(await PigeonLocationSource().currentPosition(), isA<LocationServicesOff>());

    answerOnChannel(LocationAnswer(status: LocationStatus.failed));
    expect(await PigeonLocationSource().currentPosition(), isA<LocationNotFound>());
  });

  test('without native code on the other side the capability is simply not there', () async {
    // No handler on the channel: what happens on a platform without an implementation.
    expect(await PigeonLocationSource().currentPosition(), isA<LocationNotSupported>());
  });

  test('platforms without native code register the source that says so', () async {
    UnsupportedLocationSource.registerWith();
    expect(MarshalLocationPlatform.instance, isA<UnsupportedLocationSource>());
    expect(await MarshalLocationPlatform.instance.currentPosition(), isA<LocationNotSupported>());
  });
}
