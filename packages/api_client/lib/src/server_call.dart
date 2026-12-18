import 'package:blocs/blocs.dart';
import 'package:contract/contract.dart';
import 'package:mapping/mapping.dart';

import 'api_client.dart';

/// Turns whatever went wrong in one call to the server into the
/// [RepositoryException] the shared code understands. One place for both
/// apps, for the repository and for the queue: the queue decides whether to
/// try again only from [RepositoryException.failure].
Future<T> guardServerCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on ServerUnavailable {
    throw const RepositoryException('Server nije dostupan.', failure: RepositoryFailure.unavailable);
  } on ApiFailure catch (failure) {
    if (failure.status >= 500) {
      throw const RepositoryException('Server ne radi.', failure: RepositoryFailure.unavailable);
    }
    if (failure.status == 401) {
      throw const RepositoryException('Prijava više ne važi.', failure: RepositoryFailure.sessionExpired);
    }
    // The first try with this key is still being handled: not a refusal,
    // the answer simply is not ready. Try again.
    if (failure.error.code == ErrorCodes.idempotencyKeyInUse) {
      throw const RepositoryException('Prethodni pokušaj je još u obradi.', failure: RepositoryFailure.unavailable);
    }
    throw RepositoryException(
      'Server je odbio zahtev (${failure.error.code}).',
      failure: RepositoryFailure.rejected,
      rule: domainErrorFromDto(failure.error),
    );
  } on FormatException {
    throw const RepositoryException('Neočekivan odgovor servera.');
  } on MappingException {
    throw const RepositoryException('Neočekivan odgovor servera.');
  } on TypeError {
    throw const RepositoryException('Neočekivan odgovor servera.');
  }
}
