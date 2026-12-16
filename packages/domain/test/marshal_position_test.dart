import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('MarshalPosition.parse', () {
    test('a position on the track with a few meters of accuracy is accepted', () {
      final position = MarshalPosition.parse(latitude: 43.7962, longitude: 11.3700, accuracyMeters: 8);
      expect(position.valueOrNull?.latitude, 43.7962);
    });

    test('a position that is not on Earth is refused', () {
      expect(
        MarshalPosition.parse(latitude: 91, longitude: 0, accuracyMeters: 5).errorOrNull,
        const InvalidPosition(accuracyMeters: 5),
      );
      expect(
        MarshalPosition.parse(latitude: 0, longitude: -181, accuracyMeters: 5).errorOrNull,
        isA<InvalidPosition>(),
      );
    });

    test('a position too imprecise to place the marshal on the track is refused', () {
      expect(
        MarshalPosition.parse(
          latitude: 43.79,
          longitude: 11.37,
          accuracyMeters: MarshalPosition.maxAccuracyMeters + 1,
        ).errorOrNull,
        isA<InvalidPosition>(),
      );
    });
  });

  test('a report keeps the position it was made with', () {
    final position = MarshalPosition.parse(latitude: 43.7962, longitude: 11.37, accuracyMeters: 8).valueOrNull!;
    final report = reportIncident(
      id: const IncidentId('i-9'),
      by: marshal,
      riderId: rider93,
      kind: IncidentKind.crash,
      description: 'Pad u izlazu iz krivine, vozač je ustao.',
      turn: 9,
      now: raceStart,
      position: position,
    );
    expect(report.valueOrNull?.position, position);
  });
}
