import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../text/labels.dart';
import '../text/outbox_messages.dart';

/// Under the connection line: what waits to be sent, and every operation the
/// server refused, until the user has read it. The refusals are stored on the
/// phone, so they are here after a restart too, and on whatever screen of
/// the list the user is when the answer comes.
class OutboxPanel extends StatelessWidget {
  const OutboxPanel({super.key, required this.status, this.incidents = const [], this.now});

  final OutboxStatus status;

  /// The list on the screen, to name the report a refused withdrawal was about.
  final List<Incident> incidents;

  /// The clock, for tests.
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) {
    if (status.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (status.waiting.isNotEmpty) _WaitingLine(status: status, now: (now ?? DateTime.now)()),
        for (final operation in status.rejected)
          RejectedOperationCard(
            operation: operation,
            incident: incidents.where((incident) => incident.id == operation.incidentId).firstOrNull,
          ),
      ],
    );
  }
}

class _WaitingLine extends StatelessWidget {
  const _WaitingLine({required this.status, required this.now});

  final OutboxStatus status;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Row(
          children: [
            Icon(Icons.schedule_send, size: 18, color: scheme.onSecondaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                waitingMessage(status, now: now),
                key: const Key('outbox-waiting'),
                style: TextStyle(color: scheme.onSecondaryContainer, fontSize: 13),
              ),
            ),
            TextButton(
              key: const Key('outbox-send-now'),
              onPressed: status.sending ? null : () => context.read<IncidentsBloc>().add(const OutboxSendRequested()),
              child: const Text('Pošalji sada'),
            ),
          ],
        ),
      ),
    );
  }
}

/// One refused operation: what it was, why it does not count, and what the
/// user can do. It stays until the user taps "U redu".
class RejectedOperationCard extends StatelessWidget {
  const RejectedOperationCard({super.key, required this.operation, this.incident});

  final PendingOperation operation;

  /// The report as the server has it now, when it is still on the list.
  final Incident? incident;

  @override
  Widget build(BuildContext context) {
    final rejection = operation.rejection;
    if (rejection == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final incident = operation.incident ?? this.incident;
    final about = incident == null
        ? null
        : '${incident.kind.label} · krivina ${incident.turn.value} · ${riderLabel(incident.riderId)}';
    return Card(
      key: Key('rejected-${operation.key}'),
      color: scheme.errorContainer,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.block, size: 18, color: scheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    operationTitle(operation),
                    style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
            if (about != null) Text(about, style: TextStyle(color: scheme.onErrorContainer)),
            const SizedBox(height: 4),
            Text(rejectionReason(rejection), style: TextStyle(color: scheme.onErrorContainer)),
            Text(rejectionAdvice(operation), style: TextStyle(color: scheme.onErrorContainer, fontSize: 13)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: Key('acknowledge-${operation.key}'),
                onPressed: () => context.read<IncidentsBloc>().add(RejectionAcknowledged(operation.key)),
                child: const Text('U redu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
