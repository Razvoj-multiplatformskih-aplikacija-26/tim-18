import 'package:blocs/blocs.dart';
import 'package:contract/contract.dart';
import 'package:domain/domain.dart';
import 'package:mapping/mapping.dart';

import 'api_client.dart';
import 'server_call.dart';

/// Sends one operation of the queue to the server, with its Idempotency-Key.
/// The key was made when the operation entered the queue; every try sends
/// the same one, so a try whose answer was lost does not act twice.
final class ApiOperationSender implements OperationSender {
  ApiOperationSender(this._api);

  final ApiClient _api;

  @override
  Future<Incident?> send(PendingOperation operation) => guardServerCall(() async {
    switch (operation.kind) {
      case OperationKind.report:
        final incident = operation.incident;
        if (incident == null) throw const FormatException('Prijava u redu nema sadržaj.');
        final json = await _api.send(
          'POST',
          ApiPaths.incidents,
          body: reportRequestFromIncident(incident).toJson(),
          idempotencyKey: operation.key,
        );
        return incidentFromDto(IncidentDto.fromJson(json! as Json));
      case OperationKind.withdraw:
        await _api.send('DELETE', ApiPaths.incident(operation.incidentId.value), idempotencyKey: operation.key);
        return null;
    }
  });
}
