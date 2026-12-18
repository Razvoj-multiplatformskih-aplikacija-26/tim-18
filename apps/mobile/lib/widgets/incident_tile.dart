import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router.dart';
import '../text/labels.dart';
import 'status_chip.dart';

/// What of an incident still waits in the queue on the phone.
enum WaitingMark {
  /// The report itself has not reached the server yet.
  report,

  /// The withdrawal has not reached the server yet.
  withdrawal;

  String get label => switch (this) {
    WaitingMark.report => 'Čeka slanje',
    WaitingMark.withdrawal => 'Povlačenje čeka slanje',
  };
}

class IncidentTile extends StatelessWidget {
  const IncidentTile({super.key, required this.incident, this.waiting});

  final Incident incident;
  final WaitingMark? waiting;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: () => context.goNamed(Routes.incident, pathParameters: {'id': incident.id.value}),
        title: Text(
          '${incident.kind.label} · krivina ${incident.turn.value}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: waiting == null
            ? Text('${riderLabel(incident.riderId)} · ${formatTime(incident.reportedAt)}')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${riderLabel(incident.riderId)} · ${formatTime(incident.reportedAt)}'),
                  Row(
                    key: Key('waiting-${incident.id.value}'),
                    children: [
                      const Icon(Icons.schedule_send, size: 14),
                      const SizedBox(width: 4),
                      Text(waiting!.label, style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
        isThreeLine: waiting != null,
        trailing: StatusChip(status: incident.status),
      ),
    );
  }
}
