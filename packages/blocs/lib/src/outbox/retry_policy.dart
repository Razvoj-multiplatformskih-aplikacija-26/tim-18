import 'dart:math';

import 'package:domain/domain.dart';

import '../incident_repository.dart';
import 'pending_operation.dart';

/// What the queue does after one failed try.
enum RetryDecision {
  /// No answer, or the server could not handle it now: try again later.
  retry,

  /// The login is no longer good. Nothing is sent until the same user signs in
  /// again; the operation stays.
  waitForSignIn,

  /// The server answered no. The operation leaves the queue and is never sent
  /// again; the user is told why.
  reject,

  /// The server said no, but what the user wanted is already true (a report
  /// that is already gone cannot be withdrawn again). Counts as done.
  alreadyDone,
}

/// The retry rule of the queue, in one place. It is also written out in
/// docs/sinhronizacija.md; the two must say the same.
///
/// * Sent again: no answer (no network, server down, timeout after 10 s),
///   server errors (5xx), an answer the app cannot read, and "the first try
///   with this key is still running" (409 idempotency_key_in_use).
/// * Wait: 2 s after the first failure, then twice as long each time, at most
///   60 s. Sending also starts at once when the app starts, when a refresh
///   reaches the server and when the user taps "Pošalji sada".
/// * Stops: when the queue is empty; when the server refuses (4xx with a rule,
///   the operation leaves the queue); when the login runs out (until the same
///   user signs in again). Transient failures never drop an operation.
final class RetryPolicy {
  const RetryPolicy({this.firstDelay = const Duration(seconds: 2), this.maxDelay = const Duration(seconds: 60)});

  final Duration firstDelay;
  final Duration maxDelay;

  /// How long to wait after [failures] failed tries in a row (1 or more).
  Duration delayAfter(int failures) {
    final factor = pow(2, min(max(0, failures - 1), 10)).toInt();
    final delay = firstDelay * factor;
    return delay > maxDelay ? maxDelay : delay;
  }

  RetryDecision decide(PendingOperation operation, RepositoryException failure) {
    switch (failure.failure) {
      case RepositoryFailure.unavailable:
      case RepositoryFailure.other:
        return RetryDecision.retry;
      case RepositoryFailure.sessionExpired:
        return RetryDecision.waitForSignIn;
      case RepositoryFailure.rejected:
        if (operation.kind == OperationKind.withdraw && failure.rule is NotFound) return RetryDecision.alreadyDone;
        return RetryDecision.reject;
    }
  }
}
