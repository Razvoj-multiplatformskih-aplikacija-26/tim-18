import 'package:domain/domain.dart';

import 'pending_operation.dart';

/// The port through which the queue reaches the server. The app supplies it
/// (`ApiOperationSender` in the api_client package); every try of one
/// operation carries the same [PendingOperation.key].
abstract interface class OperationSender {
  /// Sends [operation] once. Gives back the report as the server stored it,
  /// or null for a withdrawal.
  ///
  /// Throws `RepositoryException`: its failure says whether to try again
  /// (see [RetryPolicy]).
  Future<Incident?> send(PendingOperation operation);
}
