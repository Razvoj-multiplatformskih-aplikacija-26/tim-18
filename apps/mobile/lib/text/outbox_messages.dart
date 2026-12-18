import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';

import 'error_messages.dart';

String _operations(int count) => switch (count) {
  1 => '1 operacija čeka',
  2 || 3 || 4 => '$count operacije čekaju',
  _ => '$count operacija čeka',
};

/// The line over the list while something waits in the queue. It always says
/// whether the phone has no connection or the server refused, never both.
String waitingMessage(OutboxStatus status, {required DateTime now}) {
  final head = '${_operations(status.waiting.length)} slanje';
  if (status.sending) return '$head · šalje se…';
  final next = status.nextAttemptAt;
  final seconds = next?.difference(now).inSeconds;
  final retry = seconds == null ? '' : ' · novi pokušaj za ${seconds < 1 ? 1 : seconds} s';
  return switch (status.lastFailure) {
    SyncFailure.unavailable => '$head · nema veze sa serverom$retry',
    SyncFailure.sessionExpired => '$head · prijava je istekla, šalje se posle nove prijave',
    SyncFailure.rejected || SyncFailure.other => '$head · server trenutno ne odgovara kako treba$retry',
    null => head,
  };
}

/// What the refused operation was, in a few words.
String operationTitle(PendingOperation operation) => switch (operation.kind) {
  OperationKind.report => 'Prijava nije prihvaćena',
  OperationKind.withdraw => 'Povlačenje prijave nije prihvaćeno',
};

/// Why the server refused it. The server sends a code and the figures of the
/// rule; the words are this app's, the same as when the app checks the rule
/// itself. A rule this app does not know gets a plain sentence, never a code.
String rejectionReason(OperationRejection rejection) =>
    rejection.rule?.message ?? 'Server je odbio ovu operaciju. Podaci su vraćeni na stanje sa servera.';

/// What the user can do next, after reading the refusal.
String rejectionAdvice(PendingOperation operation) => switch ((operation.kind, operation.rejection?.rule)) {
  (OperationKind.withdraw, NotWithdrawable()) =>
    'Prijava ostaje kod direkcije. Ako je pogrešna, javite se direkciji trke.',
  (OperationKind.report, _) => 'Prijava nije sačuvana na serveru. Ako je incident i dalje važan, prijavite ga ponovo.',
  _ => 'Na ekranu je stanje sa servera.',
};
