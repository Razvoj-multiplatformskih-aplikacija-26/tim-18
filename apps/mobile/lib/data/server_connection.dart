import 'package:api_client/api_client.dart';
import 'package:blocs/auth.dart';
import 'package:blocs/blocs.dart';
import 'package:contract/contract.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../auth/secure_session_store.dart';
import 'app_database.dart';
import 'drift_incident_store.dart';
import 'demo_network.dart';
import 'drift_operation_queue.dart';

/// Where the server is, per platform. The Android emulator reaches the
/// computer under 10.0.2.2; the iOS simulator, desktop and the browser use
/// localhost. A phone in the same network passes
/// `--dart-define=API_URL=http://<ip računara>:8080`.
Uri serverUrl() {
  const fromEnvironment = String.fromEnvironment('API_URL');
  if (fromEnvironment.isNotEmpty) return Uri.parse(fromEnvironment);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return Uri.parse('http://10.0.2.2:8080');
  return Uri.parse('http://localhost:8080');
}

/// Everything that talks to the server or keeps data on the device, built once
/// and shared by the screens through the app. Tests pass their own [store],
/// [localStore], [queue] and, instead of the server, their own [repository],
/// [sender] and [gateway].
final class ServerConnection {
  ServerConnection({
    required this.api,
    required this.store,
    required this.localStore,
    OperationQueue? queue,
    IncidentRepository? repository,
    OperationSender? sender,
    AuthGateway? gateway,
    this.demoNetwork,
  }) : queue = queue ?? MemoryOperationQueue(),
       repository = repository ?? ApiIncidentRepository(api),
       sender = sender ?? ApiOperationSender(api),
       gateway = gateway ?? ApiAuthGateway(api);

  factory ServerConnection.real() {
    // One database file for the incidents and the queue.
    final database = AppDatabase(driftDatabase(name: 'race_direction'));
    final network = kDebugMode ? DemoNetwork(http.Client()) : null;
    return ServerConnection(
      api: ApiClient(baseUrl: serverUrl(), clientApp: ClientApps.mobile, httpClient: network),
      demoNetwork: network,
      store: SecureSessionStore(key: 'race_direction.mobile.session'),
      localStore: DriftIncidentStore(database),
      queue: DriftOperationQueue(database),
    );
  }

  final ApiClient api;

  /// The saved login.
  final SessionStore store;

  /// The incidents on the device: what the screens read.
  final LocalIncidentStore localStore;

  /// Reports and withdrawals made on the phone, until the server has them.
  /// Kept across sign-outs, per user.
  final OperationQueue queue;

  /// The server: refreshes read from it.
  final IncidentRepository repository;

  /// The server as the queue reaches it (with the Idempotency-Key).
  final OperationSender sender;
  final AuthGateway gateway;

  /// The demo switch that cuts this app off the network (debug builds only).
  final DemoNetwork? demoNetwork;
}
