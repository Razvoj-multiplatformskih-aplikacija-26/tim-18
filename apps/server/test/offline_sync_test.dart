// Server tests for KT3: repeated operations (Idempotency-Key), the conflict
// between a withdrawal made without a signal and a decision of the direction,
// and the same intention recorded by two marshals.
//
// They run against the real database, because the locks and the unique keys
// that decide the outcome live there. Start it first:
//
//   docker compose up -d db
//   cd apps/server && dart test test/offline_sync_test.dart
//
// Without a database the tests are skipped, not failed.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:contract/contract.dart';
import 'package:domain/domain.dart';
import 'package:mapping/mapping.dart';
import 'package:postgres/postgres.dart';
import 'package:server/src/api.dart';
import 'package:server/src/http.dart';
import 'package:server/src/store.dart';
import 'package:server/src/token.dart';
import 'package:test/test.dart';

void main() {
  Pool<void>? pool;
  late Api api;
  late Store store;
  String? skip;

  final tokens = TokenService(secret: 'secret-for-tests-0123456789abcdef', lifetime: const Duration(hours: 1));
  final marshal1 = tokens.issue(const UserId('u-marshal-1'), app: ClientApp.mobile).token;
  final marshal2 = tokens.issue(const UserId('u-marshal-2'), app: ClientApp.mobile).token;
  final director = tokens.issue(const UserId('u-director-1'), app: ClientApp.backoffice).token;

  setUpAll(() async {
    final env = Platform.environment;
    final candidate = Pool<void>.withEndpoints([
      Endpoint(
        host: env['DB_HOST'] ?? 'localhost',
        port: int.parse(env['DB_PORT'] ?? '5432'),
        database: env['DB_NAME'] ?? 'race_direction',
        username: env['DB_USER'] ?? 'race',
        password: env['DB_PASSWORD'] ?? 'race_dev_password',
      ),
    ], settings: const PoolSettings(maxConnectionCount: 4, sslMode: SslMode.disable));
    try {
      await candidate.execute('SELECT 1 FROM idempotency_keys LIMIT 1');
      pool = candidate;
      store = Store(candidate);
      api = Api(store: store, tokens: tokens);
    } on Object catch (error) {
      skip = 'Baza nije dostupna ili nema šemu KT3 ($error). Pokrenuti: docker compose up -d db';
      await candidate.close();
    }
  });

  tearDownAll(() async => pool?.close());

  bool skipped() {
    final reason = skip;
    if (reason == null) return false;
    markTestSkipped(reason);
    return true;
  }

  final random = Random();
  String unique(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(1 << 32)}';

  Future<ApiResponse> call(
    String method,
    String path,
    String token, {
    Object? body,
    String? key,
    Map<String, String> query = const {},
  }) {
    return api.handle(
      ApiRequest(
        method: method,
        path: path,
        query: query,
        headers: {
          'authorization': 'Bearer $token',
          'content-type': 'application/json',
          ApiHeaders.idempotencyKey: ?key,
        },
        body: body == null ? '' : jsonEncode(body),
      ),
    );
  }

  Map<String, Object?> report(String id, {String rider = 'r-90', int turn = 4, String kind = 'trackLimits'}) => {
    'id': id,
    'riderId': rider,
    'kind': kind,
    'description': 'Prelazak linije staze u krivini, test sinhronizacije.',
    'turn': turn,
    'reportedAt': DateTime.now().toUtc().toIso8601String(),
  };

  Map<String, Object?> decoded(ApiResponse response) => jsonDecode(response.body) as Map<String, Object?>;

  group('Idempotency-Key', () {
    test('the same report twice with the same key: the same answer and one row', () async {
      if (skipped()) return;
      final id = unique('i-key');
      final key = unique('k');
      final body = report(id);

      final first = await call('POST', ApiPaths.incidents, marshal1, body: body, key: key);
      final second = await call('POST', ApiPaths.incidents, marshal1, body: body, key: key);

      expect(first.status, 201);
      expect(second.status, 201, reason: 'the kept answer, not a new one');
      expect(second.body, first.body);
      expect(second.headers[ApiHeaders.idempotentReplayed], 'true');
      expect(await store.countIncidentsWithId(id), 1);
    });

    test('the same key with another body is refused and changes nothing', () async {
      if (skipped()) return;
      final key = unique('k');
      final first = await call('POST', ApiPaths.incidents, marshal1, body: report(unique('i-a')), key: key);
      final otherId = unique('i-b');
      final second = await call('POST', ApiPaths.incidents, marshal1, body: report(otherId), key: key);

      expect(first.status, 201);
      expect(second.status, 422);
      expect(decoded(second)['code'], ErrorCodes.idempotencyKeyReused);
      expect(await store.countIncidentsWithId(otherId), 0);
    });

    test('a refusal is kept too: the same request with the same key is refused the same way', () async {
      if (skipped()) return;
      final key = unique('k');
      final bad = {...report(unique('i-bad')), 'turn': 31};
      final first = await call('POST', ApiPaths.incidents, marshal1, body: bad, key: key);
      final second = await call('POST', ApiPaths.incidents, marshal1, body: bad, key: key);
      expect(first.status, 422);
      expect(second.status, 422);
      expect(second.body, first.body);
    });

    test('a key belongs to its user: another marshal with the same key is a new request', () async {
      if (skipped()) return;
      final key = unique('k');
      final a = await call('POST', ApiPaths.incidents, marshal1, body: report(unique('i-m1')), key: key);
      final b = await call('POST', ApiPaths.incidents, marshal2, body: report(unique('i-m2')), key: key);
      expect(a.status, 201);
      expect(b.status, 201);
      expect(b.headers[ApiHeaders.idempotentReplayed], isNull);
    });

    test('a withdrawal sent again after its answer was lost: the same 204, not "not found"', () async {
      if (skipped()) return;
      final id = unique('i-w');
      await call('POST', ApiPaths.incidents, marshal1, body: report(id), key: unique('k'));
      final key = unique('k');
      final first = await call('DELETE', ApiPaths.incident(id), marshal1, key: key);
      final again = await call('DELETE', ApiPaths.incident(id), marshal1, key: key);
      expect(first.status, 204);
      expect(again.status, 204);
      expect(await store.countIncidentsWithId(id), 0);
    });

    test('a report sent again with a new key (the key was lost) is still recorded once, by its id', () async {
      if (skipped()) return;
      final id = unique('i-id');
      final body = report(id);
      final first = await call('POST', ApiPaths.incidents, marshal1, body: body, key: unique('k'));
      final second = await call('POST', ApiPaths.incidents, marshal1, body: body, key: unique('k'));
      expect(first.status, 201);
      expect(second.status, 200);
      expect(await store.countIncidentsWithId(id), 1);
    });
  });

  group('conflict: withdrawal made without a signal against a decision of the direction', () {
    test('the change that reaches the server first stands; the withdrawal is refused with what happened', () async {
      if (skipped()) return;
      final id = unique('i-c');
      expect((await call('POST', ApiPaths.incidents, marshal1, body: report(id), key: unique('k'))).status, 201);

      // The marshal withdraws without a signal (it waits in the queue on the
      // phone); meanwhile the direction confirms the report online.
      final confirmed = await call('POST', ApiPaths.decision(id), director, body: {'action': 'confirm'});
      expect(confirmed.status, 200);
      final confirmedAt = ((decoded(confirmed)['status']! as Map<String, Object?>)['at'])! as String;

      // The signal comes back and the queued withdrawal arrives.
      final withdrawal = await call('DELETE', ApiPaths.incident(id), marshal1, key: unique('k'));

      expect(withdrawal.status, 409);
      final error = decoded(withdrawal);
      expect(error['code'], ErrorCodes.notWithdrawable);
      final data = error['data']! as Map<String, Object?>;
      expect(data[ErrorKeys.stage], 'confirmed');
      expect(DateTime.parse(data[ErrorKeys.at]! as String), DateTime.parse(confirmedAt));
      expect(await store.countIncidentsWithId(id), 1, reason: 'the report stays');
    });

    test('the other order: the withdrawal arrives first, the decision finds nothing', () async {
      if (skipped()) return;
      final id = unique('i-c2');
      await call('POST', ApiPaths.incidents, marshal1, body: report(id), key: unique('k'));
      expect((await call('DELETE', ApiPaths.incident(id), marshal1, key: unique('k'))).status, 204);
      final afterwards = await call('POST', ApiPaths.decision(id), director, body: {'action': 'confirm'});
      expect(afterwards.status, 404);
      expect(decoded(afterwards)['code'], ErrorCodes.notFound);
    });

    test('a withdrawal and a decision at the same moment: exactly one of them goes through', () async {
      if (skipped()) return;
      final id = unique('i-c3');
      await call('POST', ApiPaths.incidents, marshal1, body: report(id), key: unique('k'));
      final results = await Future.wait([
        call('DELETE', ApiPaths.incident(id), marshal1, key: unique('k')),
        call('POST', ApiPaths.decision(id), director, body: {'action': 'confirm'}),
      ]);
      final withdrawn = results[0].status == 204;
      final confirmed = results[1].status == 200;
      expect(withdrawn != confirmed, isTrue, reason: 'one wins: ${results.map((r) => r.status)}');
      expect(await store.countIncidentsWithId(id), withdrawn ? 0 : 1);
    });
  });

  group('the same intention: two marshals record the same event', () {
    test('both reports are kept and the direction sees them as possible duplicates', () async {
      if (skipped()) return;
      final first = unique('i-same-1');
      final second = unique('i-same-2');
      final a = await call('POST', ApiPaths.incidents, marshal1, body: report(first, turn: 12), key: unique('k'));
      final b = await call('POST', ApiPaths.incidents, marshal2, body: report(second, turn: 12), key: unique('k'));
      expect(a.status, 201);
      expect(b.status, 201, reason: 'not a conflict: nobody overwrites anybody');

      final listed = await call('GET', ApiPaths.incidents, director, query: {QueryParams.limit: '200'});
      final page = IncidentPageDto.fromJson(decoded(listed));
      final incidents = [for (final item in page.items) incidentFromDto(item)];
      final mine = incidents.firstWhere((incident) => incident.id.value == first);
      expect(possibleDuplicates(mine, incidents).map((incident) => incident.id.value), contains(second));
    });
  });

  group('position from the phone', () {
    test('a report keeps the position it was made with', () async {
      if (skipped()) return;
      final id = unique('i-pos');
      final body = {
        ...report(id),
        'position': {'latitude': 43.9975, 'longitude': 11.3719, 'accuracyMeters': 8},
      };
      final created = await call('POST', ApiPaths.incidents, marshal1, body: body, key: unique('k'));
      expect(created.status, 201);
      expect(IncidentDto.fromJson(decoded(created)).position?.latitude, 43.9975);
    });

    test('a position too imprecise is refused with the rule', () async {
      if (skipped()) return;
      final body = {
        ...report(unique('i-pos-bad')),
        'position': {'latitude': 43.9975, 'longitude': 11.3719, 'accuracyMeters': 2000},
      };
      final refused = await call('POST', ApiPaths.incidents, marshal1, body: body, key: unique('k'));
      expect(refused.status, 422);
      expect(decoded(refused)['code'], ErrorCodes.invalidPosition);
    });
  });
}
