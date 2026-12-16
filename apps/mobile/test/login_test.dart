import 'package:api_client/api_client.dart';
import 'package:blocs/auth.dart';
import 'package:blocs/blocs.dart';
import 'package:contract/contract.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_incident_repository.dart';
import 'package:mobile/data/seed_data.dart';
import 'package:mobile/data/server_connection.dart';
import 'package:mobile/root_app.dart';
import 'package:mobile/screens/incidents_screen.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/widgets/incident_tile.dart';

class _FakeGateway implements AuthGateway {
  AuthException? failure;

  @override
  Future<Session> signIn({required String username, required String password}) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    return Session(token: 'tok', expiresAt: DateTime.now().add(const Duration(hours: 1)), user: demoMarshal);
  }
}

/// A server that cannot be reached.
class _NoNetwork implements IncidentRepository {
  static const _failure = RepositoryException('no network', failure: RepositoryFailure.unavailable);

  @override
  Future<List<Incident>> incidentsFor(User viewer) async => throw _failure;

  @override
  Future<Incident> save(Incident incident) async => throw _failure;

  @override
  Future<Incident> update(Incident incident) async => throw _failure;

  @override
  Future<void> withdraw(IncidentId id) async => throw _failure;
}

Future<void> _pumpRoot(
  WidgetTester tester, {
  SessionStore? store,
  _FakeGateway? gateway,
  MemoryIncidentStore? localStore,
  IncidentRepository? repository,
}) async {
  final connection = ServerConnection(
    api: ApiClient(baseUrl: Uri.parse('http://localhost:8080'), clientApp: ClientApps.mobile),
    store: store ?? InMemorySessionStore(),
    localStore: localStore ?? MemoryIncidentStore(),
    repository: repository ?? FakeIncidentRepository(latency: const Duration(milliseconds: 10)),
    gateway: gateway ?? _FakeGateway(),
  );
  await tester.pumpWidget(RaceDirectionRoot(connection: connection));
  await tester.pumpAndSettle();
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('username-field')), 'marshal1');
  await tester.enterText(find.byKey(const Key('password-field')), 'demo1234');
  await tester.tap(find.byKey(const Key('sign-in-button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('without a saved login the app starts on the sign-in screen', (tester) async {
    await _pumpRoot(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(IncidentsScreen), findsNothing);
  });

  testWidgets('empty fields are refused with a message', (tester) async {
    await _pumpRoot(tester);
    await tester.tap(find.byKey(const Key('sign-in-button')));
    await tester.pumpAndSettle();
    expect(find.text('Unesite korisničko ime.'), findsOneWidget);
    expect(find.text('Unesite lozinku.'), findsOneWidget);
  });

  testWidgets('wrong credentials are explained and the user stays on the screen', (tester) async {
    await _pumpRoot(tester, gateway: _FakeGateway()..failure = const AuthException(AuthFailure.invalidCredentials));
    await _signIn(tester);
    expect(find.text('Pogrešno korisničko ime ili lozinka.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a server that does not answer is named', (tester) async {
    await _pumpRoot(tester, gateway: _FakeGateway()..failure = const AuthException(AuthFailure.unavailable));
    await _signIn(tester);
    expect(find.text('Server nije dostupan. Proverite vezu i pokušajte ponovo.'), findsOneWidget);
  });

  testWidgets('the wrong application says why', (tester) async {
    await _pumpRoot(
      tester,
      gateway: _FakeGateway()..failure = const AuthException(AuthFailure.wrongApp, rule: WrongApp(ClientApp.mobile)),
    );
    await _signIn(tester);
    expect(find.text('Ova aplikacija je za marshale.'), findsOneWidget);
  });

  testWidgets('signing in opens the list, signing out returns to sign-in', (tester) async {
    await _pumpRoot(tester);
    await _signIn(tester);
    expect(find.byType(IncidentsScreen), findsOneWidget);

    await tester.tap(find.byKey(const Key('sign-out-button')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a saved login survives the restart', (tester) async {
    final saved = Session(token: 'tok', expiresAt: DateTime.now().add(const Duration(hours: 1)), user: demoMarshal);
    await _pumpRoot(tester, store: InMemorySessionStore(saved));
    expect(find.byType(IncidentsScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an expired login sends the user to sign-in and says so', (tester) async {
    final expired = Session(token: 'tok', expiresAt: DateTime.utc(2020), user: demoMarshal);
    await _pumpRoot(tester, store: InMemorySessionStore(expired));
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Prijava je istekla. Prijavite se ponovo.'), findsOneWidget);
  });

  testWidgets('started without a network the app shows the last data and says so', (tester) async {
    final saved = Session(token: 'tok', expiresAt: DateTime.now().add(const Duration(hours: 1)), user: demoMarshal);
    final stored = MemoryIncidentStore.seeded([
      for (final incident in seedIncidents())
        if (AccessPolicy.canView(demoMarshal, incident)) incident,
    ], refreshedAt: DateTime.now().subtract(const Duration(hours: 2)));

    await _pumpRoot(tester, store: InMemorySessionStore(saved), localStore: stored, repository: _NoNetwork());

    expect(find.byType(IncidentTile), findsWidgets);
    expect(find.textContaining('Nema veze sa serverom'), findsOneWidget);
    expect(find.textContaining('prikazani su podaci od'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on the very first start without a network the screen offers a retry', (tester) async {
    final saved = Session(token: 'tok', expiresAt: DateTime.now().add(const Duration(hours: 1)), user: demoMarshal);

    await _pumpRoot(tester, store: InMemorySessionStore(saved), repository: _NoNetwork());

    expect(find.text('Incidenti nisu učitani.'), findsOneWidget);
    expect(find.text('Pokušaj ponovo'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with a network the screen says it is connected and when it last refreshed', (tester) async {
    await _pumpRoot(tester);
    await _signIn(tester);

    expect(find.textContaining('Povezano · poslednje osvežavanje'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('signing out removes the data of the user from the device', (tester) async {
    final stored = MemoryIncidentStore();
    await _pumpRoot(tester, localStore: stored);
    await _signIn(tester);
    expect(stored.stored, isNotEmpty);

    await tester.tap(find.byKey(const Key('sign-out-button')));
    await tester.pumpAndSettle();

    expect(stored.stored, isEmpty);
    expect(stored.lastRefresh, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an expired login keeps the data for the same user to come back to', (tester) async {
    final expired = Session(token: 'tok', expiresAt: DateTime.utc(2020), user: demoMarshal);
    final stored = MemoryIncidentStore.seeded(seedIncidents(), refreshedAt: DateTime.utc(2026, 12, 12, 9));

    await _pumpRoot(tester, store: InMemorySessionStore(expired), localStore: stored);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(stored.stored, isNotEmpty);
  });
}
