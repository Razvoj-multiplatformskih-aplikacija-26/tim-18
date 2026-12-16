import 'package:domain/domain.dart';

import 'incident_repository.dart';
import 'local_incident_store.dart';

/// Writes go to the server first; what the server confirms is then written to
/// the local database, so the screens (which read the database) see it.
///
/// Reads are not used by the screens any more (they read the feed); they stay
/// available for anything that wants the server's list directly.
class OfflineIncidentRepository implements IncidentRepository {
  OfflineIncidentRepository({required this._remote, required this._store});

  final IncidentRepository _remote;
  final LocalIncidentStore _store;

  @override
  Future<List<Incident>> incidentsFor(User viewer) => _remote.incidentsFor(viewer);

  @override
  Future<Incident> save(Incident incident) async {
    final saved = await _remote.save(incident);
    await _store.upsert(saved);
    return saved;
  }

  @override
  Future<Incident> update(Incident incident) async {
    final saved = await _remote.update(incident);
    await _store.upsert(saved);
    return saved;
  }

  @override
  Future<void> withdraw(IncidentId id) async {
    await _remote.withdraw(id);
    await _store.remove(id);
  }
}
