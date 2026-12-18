import 'dart:convert';

import 'package:blocs/blocs.dart';
import 'package:contract/contract.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:mapping/mapping.dart';

import 'app_database.dart';

/// [OperationQueue] on SQLite (drift): the queue survives a closed app and a
/// restarted phone. The report travels in the queue in the same form the
/// server sends it back in (`IncidentDto`), and a refusal in the form the
/// server sent it (`ApiErrorDto`), so there is one translation of each.
final class DriftOperationQueue implements OperationQueue {
  DriftOperationQueue(this._db);

  final AppDatabase _db;

  @override
  Future<void> add(PendingOperation operation) async {
    await _db
        .into(_db.queuedOperations)
        .insert(
          QueuedOperationsCompanion.insert(
            operationKey: operation.key,
            owner: operation.owner.value,
            kind: operation.kind.name,
            incidentId: operation.incidentId.value,
            payload: Value(operation.incident == null ? null : jsonEncode(incidentToDto(operation.incident!).toJson())),
            createdAtMs: operation.createdAt.millisecondsSinceEpoch,
            attempts: Value(operation.attempts),
          ),
        );
  }

  SimpleSelectStatement<$QueuedOperationsTable, QueuedOperationRow> _of(UserId owner) =>
      _db.select(_db.queuedOperations)
        ..where((table) => table.owner.equals(owner.value))
        ..orderBy([(table) => OrderingTerm.asc(table.seq)]);

  @override
  Stream<List<PendingOperation>> watch(UserId owner) =>
      _of(owner).watch().map((rows) => [for (final row in rows) ?_decode(row)]);

  @override
  Future<List<PendingOperation>> list(UserId owner) async => [for (final row in await _of(owner).get()) ?_decode(row)];

  @override
  Future<void> recordAttempt(String key) async {
    await _db.customUpdate(
      'UPDATE queued_operations SET attempts = attempts + 1 WHERE operation_key = ?',
      variables: [Variable.withString(key)],
      updates: {_db.queuedOperations},
    );
  }

  @override
  Future<void> reject(String key, OperationRejection rejection) async {
    final rule = rejection.rule;
    final error = rule == null ? const ApiErrorDto(code: 'refused') : domainErrorToDto(rule);
    await (_db.update(_db.queuedOperations)..where((table) => table.operationKey.equals(key))).write(
      QueuedOperationsCompanion(
        rejectedAtMs: Value(rejection.at.millisecondsSinceEpoch),
        rejection: Value(jsonEncode(error.toJson())),
      ),
    );
  }

  @override
  Future<void> remove(String key) async {
    await (_db.delete(_db.queuedOperations)..where((table) => table.operationKey.equals(key))).go();
  }

  /// A row this app cannot read (written by a different version) is left out
  /// of the list rather than taking the queue down; it stays in the table.
  PendingOperation? _decode(QueuedOperationRow row) {
    try {
      final kind = OperationKind.values.byName(row.kind);
      final payload = row.payload;
      final rejectedAt = row.rejectedAtMs;
      final rejection = row.rejection;
      return PendingOperation(
        key: row.operationKey,
        owner: UserId(row.owner),
        kind: kind,
        incidentId: IncidentId(row.incidentId),
        incident: payload == null ? null : incidentFromDto(IncidentDto.fromJson(jsonDecode(payload) as Json)),
        createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAtMs, isUtc: true),
        attempts: row.attempts,
        rejection: rejectedAt == null
            ? null
            : OperationRejection(
                at: DateTime.fromMillisecondsSinceEpoch(rejectedAt, isUtc: true),
                rule: rejection == null
                    ? null
                    : domainErrorFromDto(ApiErrorDto.fromJson(jsonDecode(rejection) as Json)),
              ),
      );
    } on Object {
      return null;
    }
  }
}
