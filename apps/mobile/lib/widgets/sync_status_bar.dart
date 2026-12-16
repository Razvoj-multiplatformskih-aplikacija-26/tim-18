import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';

import '../text/sync_messages.dart';

/// The line over the incident screens: is the server reachable and how old is
/// the data. Always on screen, so the user never has to guess.
class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({super.key, required this.status, required this.onRefresh, this.now});

  final SyncStatus status;
  final VoidCallback onRefresh;

  /// The clock, for tests.
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final offline = status.link == ServerLink.offline;
    final problem = offline || (status.failure != null && !status.refreshing);
    final foreground = problem ? scheme.onErrorContainer : scheme.onSurfaceVariant;

    return Material(
      color: problem ? scheme.errorContainer : scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(offline ? Icons.cloud_off : Icons.cloud_done_outlined, size: 18, color: foreground),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                syncMessage(status, now: (now ?? DateTime.now)()),
                key: const Key('sync-status'),
                style: TextStyle(color: foreground, fontSize: 13),
              ),
            ),
            if (status.refreshing)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else
              IconButton(
                key: const Key('sync-refresh'),
                tooltip: 'Osveži',
                icon: Icon(Icons.refresh, color: foreground),
                onPressed: onRefresh,
              ),
          ],
        ),
      ),
    );
  }
}
