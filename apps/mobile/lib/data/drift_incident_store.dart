import 'dart:convert';

import 'package:blocs/blocs.dart';
import 'package:contract/contract.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:mapping/mapping.dart';

import 'app_database.dart';

/// [LocalIncidentStore] on SQLite (drift). The database lives on the device;
/// the screens read it through streams that drift re-emits on every change.
final class DriftIncidentStore implements LocalIncidentStore {
  DriftIncidentStore(this._db);

  final AppDatabase _db;

  static const _ownerKey = 'owner';
  static const _refreshedKey = 'lastRefreshedAt';

  @override
  Future<void> bindTo(UserId owner) {
    return _db.transaction(() async {
      final current = await _readEntry(_ownerKey);
      if (current != null && current != owner.value) await _wipe();
      await _writeEntry(_ownerKey, owner.value);
    });
  }

  @override
  Stream<List<Incident>> watchIncidents() {
    final query = _db.select(_db.storedIncidents)..orderBy([(table) => OrderingTerm.desc(table.reportedAtMs)]);
    return query.watch().map((rows) => [for (final row in rows) ?_decode(row.payload)]);
  }

  @override
  Stream<DateTime?> watchLastRefresh() {
    final query = _db.select(_db.syncEntries)..where((table) => table.key.equals(_refreshedKey));
    return query.watchSingleOrNull().map((row) => row == null ? null : DateTime.tryParse(row.value));
  }

  @override
  Future<void> replaceAll(List<Incident> incidents, {required DateTime refreshedAt}) {
    return _db.transaction(() async {
      await _db.delete(_db.storedIncidents).go();
      await _db.batch(
        (batch) => batch.insertAll(_db.storedIncidents, [
          for (final incident in incidents) _companion(incident),
        ], mode: InsertMode.insertOrReplace),
      );
      await _writeEntry(_refreshedKey, refreshedAt.toUtc().toIso8601String());
    });
  }

  @override
  Future<void> upsert(Incident incident) async {
    await _db.into(_db.storedIncidents).insertOnConflictUpdate(_companion(incident));
  }

  @override
  Future<void> remove(IncidentId id) async {
    await (_db.delete(_db.storedIncidents)..where((table) => table.id.equals(id.value))).go();
  }

  @override
  Future<void> clear() => _db.transaction(_wipe);

  Future<void> _wipe() async {
    await _db.delete(_db.storedIncidents).go();
    await _db.delete(_db.syncEntries).go();
  }

  Future<String?> _readEntry(String key) async {
    final row = await (_db.select(_db.syncEntries)..where((table) => table.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> _writeEntry(String key, String value) async {
    await _db.into(_db.syncEntries).insertOnConflictUpdate(SyncEntriesCompanion.insert(key: key, value: value));
  }

  StoredIncidentsCompanion _companion(Incident incident) {
    return StoredIncidentsCompanion.insert(
      id: incident.id.value,
      reportedAtMs: incident.reportedAt.millisecondsSinceEpoch,
      payload: jsonEncode(incidentToDto(incident).toJson()),
    );
  }

  /// A row that cannot be read back (a stored form from an older app, say) is
  /// skipped instead of taking the whole list down; the next refresh replaces it.
  Incident? _decode(String payload) {
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Json) return null;
      return incidentFromDto(IncidentDto.fromJson(decoded));
    } on Exception {
      return null;
    }
  }
}
