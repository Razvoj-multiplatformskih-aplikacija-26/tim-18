import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_dependencies.dart';

enum _DebugAction { refresh, failNext, showEmpty, toggleNetwork }

/// Menu for the demo: reload the list, make the next request fail, or show the
/// empty list (these two only with a fake repository), and, over the server in
/// a debug build, cut this app off the network (see `DemoNetwork`).
class DebugMenu extends StatelessWidget {
  const DebugMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final dependencies = context.read<AppDependencies>();
    final failNext = dependencies.onFailNextRequest;
    final emptyNext = dependencies.onEmptyNextRequest;
    final network = dependencies.demoNetwork;
    return PopupMenuButton<_DebugAction>(
      key: const Key('debug-menu'),
      tooltip: 'Meni',
      onSelected: (action) {
        final bloc = context.read<IncidentsBloc>();
        switch (action) {
          case _DebugAction.refresh:
            bloc.add(const IncidentsRequested());
          case _DebugAction.failNext:
            failNext?.call();
          case _DebugAction.showEmpty:
            emptyNext?.call();
            bloc.add(const IncidentsRequested());
          case _DebugAction.toggleNetwork:
            if (network == null) return;
            network.cut.value = !network.cut.value;
            // Read the server again: the line on top shows the new state at once.
            bloc.add(const IncidentsRequested());
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: _DebugAction.refresh, child: Text('Osveži')),
        if (failNext != null)
          const PopupMenuItem(value: _DebugAction.failNext, child: Text('Simuliraj grešku sledećeg zahteva')),
        if (emptyNext != null) const PopupMenuItem(value: _DebugAction.showEmpty, child: Text('Prikaži praznu listu')),
        if (network != null)
          PopupMenuItem(
            key: const Key('toggle-network'),
            value: _DebugAction.toggleNetwork,
            child: Text(network.cut.value ? 'Vrati vezu (demo)' : 'Prekini vezu (demo)'),
          ),
      ],
    );
  }
}
