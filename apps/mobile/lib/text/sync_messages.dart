import 'package:blocs/blocs.dart';

/// "14:32" for today, "13.12. 14:32" for another day (local time).
String formatSyncTime(DateTime at, {required DateTime now}) {
  final local = at.toLocal();
  final today = now.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  final time = '${two(local.hour)}:${two(local.minute)}';
  final sameDay = local.year == today.year && local.month == today.month && local.day == today.day;
  return sameDay ? time : '${two(local.day)}.${two(local.month)}. $time';
}

/// The line the user reads about the link to the server and the age of the
/// data. A failed refresh keeps the last data on the screen, so the line says
/// both the reason and from when the data is.
String syncMessage(SyncStatus status, {required DateTime now}) {
  final refreshedAt = status.lastRefreshedAt;
  final when = refreshedAt == null ? null : formatSyncTime(refreshedAt, now: now);
  final shown = when == null ? '' : ' · prikazani su podaci od $when';

  if (status.refreshing) {
    return when == null ? 'Osvežavanje…' : 'Osvežavanje… · podaci od $when';
  }
  return switch (status.failure) {
    null => when == null ? 'Povezano' : 'Povezano · poslednje osvežavanje: $when',
    SyncFailure.unavailable => 'Nema veze sa serverom$shown',
    SyncFailure.rejected => 'Server je odbio osvežavanje$shown',
    SyncFailure.sessionExpired => 'Prijava je istekla$shown',
    SyncFailure.other => 'Osvežavanje nije uspelo$shown',
  };
}
