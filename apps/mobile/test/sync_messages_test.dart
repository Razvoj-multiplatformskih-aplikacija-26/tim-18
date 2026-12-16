import 'package:blocs/blocs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/text/sync_messages.dart';

void main() {
  final now = DateTime(2026, 12, 13, 15);
  final today = DateTime(2026, 12, 13, 14, 32);
  final yesterday = DateTime(2026, 12, 12, 9, 5);

  group('formatSyncTime', () {
    test('today is only the time', () => expect(formatSyncTime(today, now: now), '14:32'));
    test('another day has the date too', () => expect(formatSyncTime(yesterday, now: now), '12.12. 09:05'));
  });

  group('syncMessage', () {
    test('connected says when the data was last refreshed', () {
      expect(syncMessage(SyncStatus(lastRefreshedAt: today), now: now), 'Povezano · poslednje osvežavanje: 14:32');
    });

    test('no network keeps the data and says from when it is', () {
      final status = SyncStatus(lastRefreshedAt: yesterday, failure: SyncFailure.unavailable);
      expect(syncMessage(status, now: now), 'Nema veze sa serverom · prikazani su podaci od 12.12. 09:05');
    });

    test('a refusal is told apart from a missing network', () {
      final status = SyncStatus(lastRefreshedAt: today, failure: SyncFailure.rejected);
      expect(syncMessage(status, now: now), 'Server je odbio osvežavanje · prikazani su podaci od 14:32');
    });

    test('an expired login and any other failure have their own lines', () {
      expect(
        syncMessage(
          SyncStatus(lastRefreshedAt: today, failure: SyncFailure.sessionExpired),
          now: now,
        ),
        'Prijava je istekla · prikazani su podaci od 14:32',
      );
      expect(
        syncMessage(
          SyncStatus(lastRefreshedAt: today, failure: SyncFailure.other),
          now: now,
        ),
        'Osvežavanje nije uspelo · prikazani su podaci od 14:32',
      );
    });

    test('a running refresh says so and keeps the age of the data', () {
      expect(
        syncMessage(SyncStatus(lastRefreshedAt: today, refreshing: true), now: now),
        'Osvežavanje… · podaci od 14:32',
      );
      expect(syncMessage(const SyncStatus(refreshing: true), now: now), 'Osvežavanje…');
    });
  });
}
