import 'dart:async';

import 'package:domain/domain.dart';

import 'local_incident_store.dart';

/// A [LocalIncidentStore] that keeps everything in memory. Used by tests and
/// by anything that has no database; it behaves like the real one (streams
/// emit the current value when listened to).
class MemoryIncidentStore implements LocalIncidentStore {
  MemoryIncidentStore();

  /// A store that already holds [incidents], fetched at [refreshedAt]: the
  /// device as it is after an earlier session, for tests.
  MemoryIncidentStore.seeded(List<Incident> incidents, {required DateTime refreshedAt}) {
    for (final incident in incidents) {
      _incidents[incident.id] = incident;
    }
    _lastRefresh = refreshedAt;
  }

  final _incidents = <IncidentId, Incident>{};
  DateTime? _lastRefresh;
  UserId? _owner;
  final _changes = StreamController<void>.broadcast();

  /// The owner the store is bound to, for tests.
  UserId? get owner => _owner;

  /// What is stored right now (newest first), for tests that cannot await a stream.
  List<Incident> get stored => _sorted;

  /// When the server last answered, for tests.
  DateTime? get lastRefresh => _lastRefresh;

  List<Incident> get _sorted {
    final list = _incidents.values.toList()..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
    return list;
  }

  void _changed() => _changes.add(null);

  @override
  Future<void> bindTo(UserId owner) async {
    if (_owner != null && _owner != owner) _wipe();
    _owner = owner;
    _changed();
  }

  void _wipe() {
    _incidents.clear();
    _lastRefresh = null;
    _owner = null;
  }

  @override
  Stream<List<Incident>> watchIncidents() => _watch(() => _sorted);

  @override
  Stream<DateTime?> watchLastRefresh() => _watch(() => _lastRefresh);

  Stream<T> _watch<T>(T Function() read) {
    late final StreamController<T> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        subscription = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> replaceAll(List<Incident> incidents, {required DateTime refreshedAt}) async {
    _incidents
      ..clear()
      ..addEntries([for (final incident in incidents) MapEntry(incident.id, incident)]);
    _lastRefresh = refreshedAt;
    _changed();
  }

  @override
  Future<void> upsert(Incident incident) async {
    _incidents[incident.id] = incident;
    _changed();
  }

  @override
  Future<void> remove(IncidentId id) async {
    _incidents.remove(id);
    _changed();
  }

  @override
  Future<void> clear() async {
    _wipe();
    _changed();
  }
}
