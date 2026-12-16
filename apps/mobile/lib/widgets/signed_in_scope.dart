import 'dart:async';

import 'package:blocs/auth.dart';
import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_dependencies.dart';
import '../data/server_connection.dart';

/// Everything that exists only while somebody is signed in: the incident BLoC
/// of that user. A new login (even of another user) builds it again.
class SignedInScope extends StatelessWidget {
  const SignedInScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    if (state is! SignedIn) return const SizedBox.shrink();
    return _SessionScope(key: ValueKey(state.session.token), session: state.session, child: child);
  }
}

class _SessionScope extends StatefulWidget {
  const _SessionScope({super.key, required this.session, required this.child});

  final Session session;
  final Widget child;

  @override
  State<_SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<_SessionScope> {
  AppDependencies? _dependencies;
  IncidentsBloc? _bloc;

  @override
  void initState() {
    super.initState();
    unawaited(_prepare());
  }

  /// The screens read the database, so it has to belong to this user before
  /// anything is shown: data of somebody else is wiped here.
  Future<void> _prepare() async {
    final connection = context.read<ServerConnection>();
    final authBloc = context.read<AuthBloc>();
    final user = widget.session.user;
    // From here on every call carries this login.
    connection.api.token = widget.session.token;
    try {
      await connection.localStore.bindTo(user.id);
    } on Exception {
      // A database that cannot be opened must not lock the user out; the
      // screens then say that the data could not be loaded.
    }
    if (!mounted) return;

    // Writes go to the server and what it confirms goes to the database.
    final repository = OfflineIncidentRepository(remote: connection.repository, store: connection.localStore);
    final dependencies = AppDependencies(
      repository: repository,
      user: user,
      onSignOut: () => authBloc.add(const SignOutRequested()),
    );
    setState(() {
      _dependencies = dependencies;
      _bloc = IncidentsBloc(
        repository: repository,
        feed: OfflineIncidentFeed(remote: connection.repository, store: connection.localStore, viewer: user),
        user: user,
        newId: dependencies.newId,
        now: dependencies.now,
      )..add(const IncidentsRequested());
    });
  }

  @override
  void dispose() {
    unawaited(_bloc?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = _dependencies;
    final bloc = _bloc;
    if (dependencies == null || bloc == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return RepositoryProvider<AppDependencies>.value(
      value: dependencies,
      child: BlocProvider<IncidentsBloc>.value(value: bloc, child: widget.child),
    );
  }
}
