import 'dart:async';

import 'package:blocs/auth.dart';
import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_dependencies.dart';
import '../data/plugin_marshal_locator.dart';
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

class _SessionScopeState extends State<_SessionScope> with WidgetsBindingObserver {
  AppDependencies? _dependencies;
  IncidentsBloc? _bloc;
  Outbox? _outbox;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_prepare());
  }

  /// Back in the app (from the lock screen, another app, a place without
  /// signal): read the server again, which also sends what waits in the queue.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _bloc?.add(const IncidentsRequested());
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

    // Reports and withdrawals go to the queue on the device first, and from
    // there to the server, so they work without a signal. Only this user's
    // operations are sent, with this user's login.
    final outbox = Outbox(
      queue: connection.queue,
      sender: connection.sender,
      store: connection.localStore,
      owner: user,
    );
    final repository = OfflineIncidentRepository(remote: connection.repository, store: connection.localStore);
    final feed = OfflineIncidentFeed(
      remote: connection.repository,
      store: connection.localStore,
      viewer: user,
      outbox: outbox,
    );
    // After the server accepted or refused something, read it again: someone
    // else may have changed the same report in the meantime.
    outbox.onSettled = () => unawaited(feed.refresh());
    final dependencies = AppDependencies(
      repository: repository,
      user: user,
      onSignOut: () => authBloc.add(const SignOutRequested()),
      locator: PluginMarshalLocator(),
      demoNetwork: connection.demoNetwork,
    );
    setState(() {
      _dependencies = dependencies;
      _outbox = outbox;
      _bloc = IncidentsBloc(
        repository: repository,
        feed: feed,
        outbox: outbox,
        user: user,
        newId: dependencies.newId,
        now: dependencies.now,
      )..add(const IncidentsRequested());
    });
    // What was left in the queue by an earlier session goes out now.
    outbox.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // The queue stays in the database; only the timer of this session stops.
    unawaited(_outbox?.close());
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
