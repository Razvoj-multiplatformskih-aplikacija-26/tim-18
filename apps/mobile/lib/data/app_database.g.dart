// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StoredIncidentsTable extends StoredIncidents with TableInfo<$StoredIncidentsTable, StoredIncident> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredIncidentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportedAtMsMeta = const VerificationMeta('reportedAtMs');
  @override
  late final GeneratedColumn<int> reportedAtMs = GeneratedColumn<int>(
    'reported_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, reportedAtMs, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_incidents';
  @override
  VerificationContext validateIntegrity(Insertable<StoredIncident> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('reported_at_ms')) {
      context.handle(_reportedAtMsMeta, reportedAtMs.isAcceptableOrUnknown(data['reported_at_ms']!, _reportedAtMsMeta));
    } else if (isInserting) {
      context.missing(_reportedAtMsMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredIncident map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredIncident(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      reportedAtMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}reported_at_ms'])!,
      payload: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
    );
  }

  @override
  $StoredIncidentsTable createAlias(String alias) {
    return $StoredIncidentsTable(attachedDatabase, alias);
  }
}

class StoredIncident extends DataClass implements Insertable<StoredIncident> {
  final String id;

  /// Milliseconds since epoch, to sort newest first.
  final int reportedAtMs;

  /// `IncidentDto` as JSON.
  final String payload;
  const StoredIncident({required this.id, required this.reportedAtMs, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['reported_at_ms'] = Variable<int>(reportedAtMs);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  StoredIncidentsCompanion toCompanion(bool nullToAbsent) {
    return StoredIncidentsCompanion(id: Value(id), reportedAtMs: Value(reportedAtMs), payload: Value(payload));
  }

  factory StoredIncident.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredIncident(
      id: serializer.fromJson<String>(json['id']),
      reportedAtMs: serializer.fromJson<int>(json['reportedAtMs']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reportedAtMs': serializer.toJson<int>(reportedAtMs),
      'payload': serializer.toJson<String>(payload),
    };
  }

  StoredIncident copyWith({String? id, int? reportedAtMs, String? payload}) => StoredIncident(
    id: id ?? this.id,
    reportedAtMs: reportedAtMs ?? this.reportedAtMs,
    payload: payload ?? this.payload,
  );
  StoredIncident copyWithCompanion(StoredIncidentsCompanion data) {
    return StoredIncident(
      id: data.id.present ? data.id.value : this.id,
      reportedAtMs: data.reportedAtMs.present ? data.reportedAtMs.value : this.reportedAtMs,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredIncident(')
          ..write('id: $id, ')
          ..write('reportedAtMs: $reportedAtMs, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, reportedAtMs, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredIncident &&
          other.id == this.id &&
          other.reportedAtMs == this.reportedAtMs &&
          other.payload == this.payload);
}

class StoredIncidentsCompanion extends UpdateCompanion<StoredIncident> {
  final Value<String> id;
  final Value<int> reportedAtMs;
  final Value<String> payload;
  final Value<int> rowid;
  const StoredIncidentsCompanion({
    this.id = const Value.absent(),
    this.reportedAtMs = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredIncidentsCompanion.insert({
    required String id,
    required int reportedAtMs,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reportedAtMs = Value(reportedAtMs),
       payload = Value(payload);
  static Insertable<StoredIncident> custom({
    Expression<String>? id,
    Expression<int>? reportedAtMs,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reportedAtMs != null) 'reported_at_ms': reportedAtMs,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredIncidentsCompanion copyWith({
    Value<String>? id,
    Value<int>? reportedAtMs,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return StoredIncidentsCompanion(
      id: id ?? this.id,
      reportedAtMs: reportedAtMs ?? this.reportedAtMs,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reportedAtMs.present) {
      map['reported_at_ms'] = Variable<int>(reportedAtMs.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredIncidentsCompanion(')
          ..write('id: $id, ')
          ..write('reportedAtMs: $reportedAtMs, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncEntriesTable extends SyncEntries with TableInfo<$SyncEntriesTable, SyncEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_entries';
  @override
  VerificationContext validateIntegrity(Insertable<SyncEntry> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEntry(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SyncEntriesTable createAlias(String alias) {
    return $SyncEntriesTable(attachedDatabase, alias);
  }
}

class SyncEntry extends DataClass implements Insertable<SyncEntry> {
  final String key;
  final String value;
  const SyncEntry({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncEntriesCompanion(key: Value(key), value: Value(value));
  }

  factory SyncEntry.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEntry(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  SyncEntry copyWith({String? key, String? value}) => SyncEntry(key: key ?? this.key, value: value ?? this.value);
  SyncEntry copyWithCompanion(SyncEntriesCompanion data) {
    return SyncEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEntry(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is SyncEntry && other.key == this.key && other.value == this.value);
}

class SyncEntriesCompanion extends UpdateCompanion<SyncEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncEntriesCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<SyncEntry> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncEntriesCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SyncEntriesCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoredIncidentsTable storedIncidents = $StoredIncidentsTable(this);
  late final $SyncEntriesTable syncEntries = $SyncEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [storedIncidents, syncEntries];
}

typedef $$StoredIncidentsTableCreateCompanionBuilder = StoredIncidentsCompanion Function({
  required String id,
  required int reportedAtMs,
  required String payload,
  Value<int> rowid,
});
typedef $$StoredIncidentsTableUpdateCompanionBuilder = StoredIncidentsCompanion Function({
  Value<String> id,
  Value<int> reportedAtMs,
  Value<String> payload,
  Value<int> rowid,
});

class $$StoredIncidentsTableFilterComposer extends Composer<_$AppDatabase, $StoredIncidentsTable> {
  $$StoredIncidentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reportedAtMs =>
      $composableBuilder(column: $table.reportedAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));
}

class $$StoredIncidentsTableOrderingComposer extends Composer<_$AppDatabase, $StoredIncidentsTable> {
  $$StoredIncidentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reportedAtMs =>
      $composableBuilder(column: $table.reportedAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));
}

class $$StoredIncidentsTableAnnotationComposer extends Composer<_$AppDatabase, $StoredIncidentsTable> {
  $$StoredIncidentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get reportedAtMs => $composableBuilder(column: $table.reportedAtMs, builder: (column) => column);

  GeneratedColumn<String> get payload => $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$StoredIncidentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoredIncidentsTable,
          StoredIncident,
          $$StoredIncidentsTableFilterComposer,
          $$StoredIncidentsTableOrderingComposer,
          $$StoredIncidentsTableAnnotationComposer,
          $$StoredIncidentsTableCreateCompanionBuilder,
          $$StoredIncidentsTableUpdateCompanionBuilder,
          (StoredIncident, BaseReferences<_$AppDatabase, $StoredIncidentsTable, StoredIncident>),
          StoredIncident,
          PrefetchHooks Function()
        > {
  $$StoredIncidentsTableTableManager(_$AppDatabase db, $StoredIncidentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredIncidentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredIncidentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredIncidentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> reportedAtMs = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredIncidentsCompanion(id: id, reportedAtMs: reportedAtMs, payload: payload, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required int reportedAtMs,
            required String payload,
            Value<int> rowid = const Value.absent(),
          }) => StoredIncidentsCompanion.insert(id: id, reportedAtMs: reportedAtMs, payload: payload, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoredIncidentsTable, StoredIncident>(table),
                  BaseReferences<_$AppDatabase, $StoredIncidentsTable, StoredIncident>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredIncidentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoredIncidentsTable,
      StoredIncident,
      $$StoredIncidentsTableFilterComposer,
      $$StoredIncidentsTableOrderingComposer,
      $$StoredIncidentsTableAnnotationComposer,
      $$StoredIncidentsTableCreateCompanionBuilder,
      $$StoredIncidentsTableUpdateCompanionBuilder,
      (StoredIncident, BaseReferences<_$AppDatabase, $StoredIncidentsTable, StoredIncident>),
      StoredIncident,
      PrefetchHooks Function()
    >;
typedef $$SyncEntriesTableCreateCompanionBuilder = SyncEntriesCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SyncEntriesTableUpdateCompanionBuilder = SyncEntriesCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncEntriesTableFilterComposer extends Composer<_$AppDatabase, $SyncEntriesTable> {
  $$SyncEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SyncEntriesTableOrderingComposer extends Composer<_$AppDatabase, $SyncEntriesTable> {
  $$SyncEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SyncEntriesTableAnnotationComposer extends Composer<_$AppDatabase, $SyncEntriesTable> {
  $$SyncEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncEntriesTable,
          SyncEntry,
          $$SyncEntriesTableFilterComposer,
          $$SyncEntriesTableOrderingComposer,
          $$SyncEntriesTableAnnotationComposer,
          $$SyncEntriesTableCreateCompanionBuilder,
          $$SyncEntriesTableUpdateCompanionBuilder,
          (SyncEntry, BaseReferences<_$AppDatabase, $SyncEntriesTable, SyncEntry>),
          SyncEntry,
          PrefetchHooks Function()
        > {
  $$SyncEntriesTableTableManager(_$AppDatabase db, $SyncEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SyncEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SyncEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SyncEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncEntriesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SyncEntriesCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncEntriesTable, SyncEntry>(table),
                  BaseReferences<_$AppDatabase, $SyncEntriesTable, SyncEntry>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncEntriesTable,
      SyncEntry,
      $$SyncEntriesTableFilterComposer,
      $$SyncEntriesTableOrderingComposer,
      $$SyncEntriesTableAnnotationComposer,
      $$SyncEntriesTableCreateCompanionBuilder,
      $$SyncEntriesTableUpdateCompanionBuilder,
      (SyncEntry, BaseReferences<_$AppDatabase, $SyncEntriesTable, SyncEntry>),
      SyncEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoredIncidentsTableTableManager get storedIncidents =>
      $$StoredIncidentsTableTableManager(_db, _db.storedIncidents);
  $$SyncEntriesTableTableManager get syncEntries => $$SyncEntriesTableTableManager(_db, _db.syncEntries);
}
