import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../app_dependencies.dart';
import '../router.dart';
import '../text/error_messages.dart';
import '../text/labels.dart';
import '../widgets/incident_tile.dart';
import '../widgets/outbox_panel.dart';
import '../widgets/status_chip.dart';
import '../widgets/sync_status_bar.dart';

class IncidentDetailScreen extends StatelessWidget {
  const IncidentDetailScreen({super.key, required this.incidentId});

  final String incidentId;

  void _onSubmission(BuildContext context, IncidentsState state) {
    if (state is! IncidentsLoaded) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (state.submission) {
      case SubmissionStatus.idle || SubmissionStatus.inProgress:
        break;
      case SubmissionStatus.succeeded:
        messenger.showSnackBar(const SnackBar(content: Text('Prijava je povučena.')));
        context.goNamed(Routes.incidents);
      case SubmissionStatus.queued:
        // Saved on the phone; the server decides when it arrives (the
        // direction may have acted on the report first).
        messenger.showSnackBar(
          const SnackBar(content: Text('Povlačenje je sačuvano i šalje se čim server bude dostupan.')),
        );
      case SubmissionStatus.rejected:
        messenger.showSnackBar(
          SnackBar(content: Text(state.submissionError?.message ?? 'Server nije prihvatio ovu radnju.')),
        );
      case SubmissionStatus.failed:
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Radnja nije izvršena. Proverite vezu i pokušajte ponovo; '
              'ako se ponavlja, ažurirajte aplikaciju.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<IncidentsBloc, IncidentsState>(
      listenWhen: (previous, current) =>
          current is IncidentsLoaded && (previous is! IncidentsLoaded || previous.submission != current.submission),
      listener: _onSubmission,
      child: Scaffold(
        appBar: AppBar(title: const Text('Detalji incidenta')),
        body: BlocBuilder<IncidentsBloc, IncidentsState>(
          builder: (context, state) {
            final content = switch (state) {
              IncidentsLoading() => const Center(child: CircularProgressIndicator()),
              IncidentsFailure() => const Center(child: Text('Incidenti nisu učitani.')),
              final IncidentsLoaded loaded => _Body(
                incidentId: IncidentId(incidentId),
                incident: _find(loaded.incidents),
                busy: loaded.submission == SubmissionStatus.inProgress,
                outbox: loaded.outbox,
              ),
            };
            final sync = state is IncidentsLoaded ? state.sync : null;
            if (sync == null) return content;
            return Column(
              children: [
                SyncStatusBar(
                  status: sync,
                  onRefresh: () => context.read<IncidentsBloc>().add(const IncidentsRequested()),
                ),
                Expanded(child: content),
              ],
            );
          },
        ),
      ),
    );
  }

  Incident? _find(List<Incident> incidents) {
    return incidents.where((incident) => incident.id.value == incidentId).firstOrNull;
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.incidentId, required this.incident, required this.busy, required this.outbox});

  final IncidentId incidentId;
  final Incident? incident;
  final bool busy;
  final OutboxStatus outbox;

  /// Takes back a report of the signed-in marshal. It asks first, because the
  /// report is gone afterwards.
  Future<void> _withdraw(BuildContext context, Incident incident) async {
    final bloc = context.read<IncidentsBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Povući prijavu?'),
        content: const Text('Prijava će biti uklonjena i to se ne može poništiti.'),
        actions: [
          TextButton(
            key: const Key('cancel-withdraw'),
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Odustani'),
          ),
          FilledButton(
            key: const Key('confirm-withdraw'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Povuci'),
          ),
        ],
      ),
    );
    if (confirmed == true) bloc.add(IncidentWithdrawn(incident.id));
  }

  @override
  Widget build(BuildContext context) {
    final incident = this.incident;
    // A refused report is no longer on the list; its refusal still is.
    final refusal = outbox.rejectionFor(incidentId);
    if (incident == null) {
      if (refusal != null) return ListView(children: [RejectedOperationCard(operation: refusal)]);
      return const Center(child: Text('Incident nije pronađen.'));
    }

    final textTheme = Theme.of(context).textTheme;
    final note = statusNote(incident.status);
    final user = context.read<AppDependencies>().user;
    final withdrawalWaits = outbox.waitingWithdrawals.contains(incident.id);
    final waiting = withdrawalWaits
        ? WaitingMark.withdrawal
        : outbox.waitingReports.contains(incident.id)
        ? WaitingMark.report
        : null;
    final canWithdraw = !withdrawalWaits && isWithdrawable(incident) && AccessPolicy.canWithdraw(user, incident);
    final position = incident.position;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (refusal != null) ...[
          RejectedOperationCard(operation: refusal, incident: incident),
          const SizedBox(height: 12),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(status: incident.status),
        ),
        if (waiting != null)
          Padding(
            key: const Key('detail-waiting'),
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                const Icon(Icons.schedule_send, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    waiting == WaitingMark.report
                        ? 'Čeka slanje: sačuvano na telefonu, šalje se čim server bude dostupan.'
                        : 'Povlačenje čeka slanje. Ako direkcija pre toga postupi po prijavi, prijava ostaje.',
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text(incident.kind.label, style: textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text('Krivina ${incident.turn.value}', style: textTheme.titleMedium),
        const SizedBox(height: 24),
        _Field(label: 'Vozač', value: riderLabel(incident.riderId)),
        _Field(label: 'Prijavljeno u', value: formatTime(incident.reportedAt)),
        _Field(label: 'Opis', value: incident.description.text),
        if (position != null) _Field(label: 'Pozicija marshala', value: positionLabel(position)),
        if (note != null) _Field(label: 'Stanje', value: note),
        if (canWithdraw)
          OutlinedButton.icon(
            key: const Key('withdraw-button'),
            onPressed: busy ? null : () => _withdraw(context, incident),
            icon: const Icon(Icons.undo),
            label: const Text('Povuci prijavu'),
          ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
