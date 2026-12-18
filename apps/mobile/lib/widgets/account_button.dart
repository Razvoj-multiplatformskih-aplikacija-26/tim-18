import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_dependencies.dart';

/// Sign-out for the signed-in user. Without a server (the fake setup) there
/// is nobody to sign out, so nothing is drawn.
///
/// Signing out removes the data of this login from the phone, but never the
/// operations that wait to be sent: they stay, are sent only with this user's
/// next login, and nobody else who signs in on the phone sees them. When some
/// wait, the user is told so before signing out, with or without a network.
class AccountButton extends StatelessWidget {
  const AccountButton({super.key});

  Future<void> _signOut(BuildContext context, AppDependencies dependencies, void Function() onSignOut) async {
    final state = context.read<IncidentsBloc>().state;
    final waiting = state is IncidentsLoaded ? state.outbox.waiting.length : 0;
    if (waiting == 0) {
      onSignOut();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Neposlate operacije'),
        content: Text(
          '${_notArrived(waiting)} Ništa se ne briše: ostaje na ovom telefonu i biće poslato '
          'kada se ponovo prijavite kao ${dependencies.user.username}. '
          'Niko drugi neće to videti ni poslati.',
        ),
        actions: [
          TextButton(
            key: const Key('stay-signed-in'),
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Ostani prijavljen'),
          ),
          FilledButton(
            key: const Key('confirm-sign-out'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Odjavi se'),
          ),
        ],
      ),
    );
    if (confirmed == true) onSignOut();
  }

  static String _notArrived(int count) => switch (count) {
    1 => 'Jedna operacija još nije stigla do servera.',
    2 || 3 || 4 => '$count operacije još nisu stigle do servera.',
    _ => '$count operacija još nije stiglo do servera.',
  };

  @override
  Widget build(BuildContext context) {
    final dependencies = context.read<AppDependencies>();
    final onSignOut = dependencies.onSignOut;
    if (onSignOut == null) return const SizedBox.shrink();
    return IconButton(
      key: const Key('sign-out-button'),
      tooltip: 'Odjavi se (${dependencies.user.username})',
      icon: const Icon(Icons.logout),
      onPressed: () => _signOut(context, dependencies, onSignOut),
    );
  }
}
