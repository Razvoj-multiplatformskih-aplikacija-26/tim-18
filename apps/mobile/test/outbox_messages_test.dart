import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/seed_data.dart';
import 'package:mobile/text/outbox_messages.dart';

void main() {
  final now = DateTime.utc(2026, 12, 20, 14, 30);

  PendingOperation waiting(String key, {OperationKind kind = OperationKind.report, OperationRejection? rejection}) =>
      PendingOperation(
        key: key,
        owner: demoMarshal.id,
        kind: kind,
        incidentId: const IncidentId('i-1'),
        createdAt: now,
        rejection: rejection,
      );

  group('waitingMessage', () {
    test('no connection is said as such, with the next try', () {
      final status = OutboxStatus(
        waiting: [waiting('a'), waiting('b')],
        lastFailure: SyncFailure.unavailable,
        nextAttemptAt: now.add(const Duration(seconds: 8)),
      );
      expect(
        waitingMessage(status, now: now),
        '2 operacije čekaju slanje · nema veze sa serverom · novi pokušaj za 8 s',
      );
    });

    test('an expired login says the queue waits for the next sign-in', () {
      final status = OutboxStatus(waiting: [waiting('a')], lastFailure: SyncFailure.sessionExpired);
      expect(waitingMessage(status, now: now), contains('prijava je istekla'));
    });

    test('while sending, it says so', () {
      final status = OutboxStatus(waiting: [waiting('a')], sending: true);
      expect(waitingMessage(status, now: now), '1 operacija čeka slanje · šalje se…');
    });
  });

  group('a refusal', () {
    test('a late withdrawal says what the direction did and when, without a code', () {
      final rule = NotWithdrawable(stage: IncidentStage.confirmed, at: DateTime.utc(2026, 12, 20, 14, 25));
      final refused = waiting(
        'a',
        kind: OperationKind.withdraw,
        rejection: OperationRejection(at: now, rule: rule),
      );
      final reason = rejectionReason(refused.rejection!);
      expect(reason, 'Direkcija je u 14:25 potvrdila ovu prijavu, pre nego što je povlačenje stiglo. Prijava ostaje.');
      expect(operationTitle(refused), 'Povlačenje prijave nije prihvaćeno');
      expect(rejectionAdvice(refused), contains('direkciji'));
    });

    test('a rule from a newer server gets a plain sentence', () {
      final reason = rejectionReason(OperationRejection(at: now));
      expect(reason, isNot(contains('_')));
      expect(reason, contains('Server je odbio'));
    });
  });
}
