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

class $QueuedOperationsTable extends QueuedOperations with TableInfo<$QueuedOperationsTable, QueuedOperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QueuedOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _operationKeyMeta = const VerificationMeta('operationKey');
  @override
  late final GeneratedColumn<String> operationKey = GeneratedColumn<String>(
    'operation_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incidentIdMeta = const VerificationMeta('incidentId');
  @override
  late final GeneratedColumn<String> incidentId = GeneratedColumn<String>(
    'incident_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta('createdAtMs');
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rejectedAtMsMeta = const VerificationMeta('rejectedAtMs');
  @override
  late final GeneratedColumn<int> rejectedAtMs = GeneratedColumn<int>(
    'rejected_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rejectionMeta = const VerificationMeta('rejection');
  @override
  late final GeneratedColumn<String> rejection = GeneratedColumn<String>(
    'rejection',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    operationKey,
    owner,
    kind,
    incidentId,
    payload,
    createdAtMs,
    attempts,
    rejectedAtMs,
    rejection,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queued_operations';
  @override
  VerificationContext validateIntegrity(Insertable<QueuedOperationRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(_seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    }
    if (data.containsKey('operation_key')) {
      context.handle(_operationKeyMeta, operationKey.isAcceptableOrUnknown(data['operation_key']!, _operationKeyMeta));
    } else if (isInserting) {
      context.missing(_operationKeyMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(_ownerMeta, owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta));
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('incident_id')) {
      context.handle(_incidentIdMeta, incidentId.isAcceptableOrUnknown(data['incident_id']!, _incidentIdMeta));
    } else if (isInserting) {
      context.missing(_incidentIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(_createdAtMsMeta, createdAtMs.isAcceptableOrUnknown(data['created_at_ms']!, _createdAtMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('rejected_at_ms')) {
      context.handle(_rejectedAtMsMeta, rejectedAtMs.isAcceptableOrUnknown(data['rejected_at_ms']!, _rejectedAtMsMeta));
    }
    if (data.containsKey('rejection')) {
      context.handle(_rejectionMeta, rejection.isAcceptableOrUnknown(data['rejection']!, _rejectionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  QueuedOperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueuedOperationRow(
      seq: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      operationKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}operation_key'])!,
      owner: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      incidentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}incident_id'])!,
      payload: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payload']),
      createdAtMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at_ms'])!,
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      rejectedAtMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}rejected_at_ms']),
      rejection: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}rejection']),
    );
  }

  @override
  $QueuedOperationsTable createAlias(String alias) {
    return $QueuedOperationsTable(attachedDatabase, alias);
  }
}

class QueuedOperationRow extends DataClass implements Insertable<QueuedOperationRow> {
  /// The order the operations were made in; they are sent in this order.
  final int seq;

  /// The Idempotency-Key, made when the operation entered the queue.
  final String operationKey;

  /// The user who made it (`UserId`).
  final String owner;

  /// `report` or `withdraw` (`OperationKind`).
  final String kind;
  final String incidentId;

  /// For a report: the incident as `IncidentDto` JSON.
  final String? payload;

  /// When the user made it, milliseconds since epoch (device time).
  final int createdAtMs;
  final int attempts;

  /// Set when the server refused it: when, and the error as `ApiErrorDto` JSON.
  final int? rejectedAtMs;
  final String? rejection;
  const QueuedOperationRow({
    required this.seq,
    required this.operationKey,
    required this.owner,
    required this.kind,
    required this.incidentId,
    this.payload,
    required this.createdAtMs,
    required this.attempts,
    this.rejectedAtMs,
    this.rejection,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['operation_key'] = Variable<String>(operationKey);
    map['owner'] = Variable<String>(owner);
    map['kind'] = Variable<String>(kind);
    map['incident_id'] = Variable<String>(incidentId);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || rejectedAtMs != null) {
      map['rejected_at_ms'] = Variable<int>(rejectedAtMs);
    }
    if (!nullToAbsent || rejection != null) {
      map['rejection'] = Variable<String>(rejection);
    }
    return map;
  }

  QueuedOperationsCompanion toCompanion(bool nullToAbsent) {
    return QueuedOperationsCompanion(
      seq: Value(seq),
      operationKey: Value(operationKey),
      owner: Value(owner),
      kind: Value(kind),
      incidentId: Value(incidentId),
      payload: payload == null && nullToAbsent ? const Value.absent() : Value(payload),
      createdAtMs: Value(createdAtMs),
      attempts: Value(attempts),
      rejectedAtMs: rejectedAtMs == null && nullToAbsent ? const Value.absent() : Value(rejectedAtMs),
      rejection: rejection == null && nullToAbsent ? const Value.absent() : Value(rejection),
    );
  }

  factory QueuedOperationRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueuedOperationRow(
      seq: serializer.fromJson<int>(json['seq']),
      operationKey: serializer.fromJson<String>(json['operationKey']),
      owner: serializer.fromJson<String>(json['owner']),
      kind: serializer.fromJson<String>(json['kind']),
      incidentId: serializer.fromJson<String>(json['incidentId']),
      payload: serializer.fromJson<String?>(json['payload']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      attempts: serializer.fromJson<int>(json['attempts']),
      rejectedAtMs: serializer.fromJson<int?>(json['rejectedAtMs']),
      rejection: serializer.fromJson<String?>(json['rejection']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'operationKey': serializer.toJson<String>(operationKey),
      'owner': serializer.toJson<String>(owner),
      'kind': serializer.toJson<String>(kind),
      'incidentId': serializer.toJson<String>(incidentId),
      'payload': serializer.toJson<String?>(payload),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'attempts': serializer.toJson<int>(attempts),
      'rejectedAtMs': serializer.toJson<int?>(rejectedAtMs),
      'rejection': serializer.toJson<String?>(rejection),
    };
  }

  QueuedOperationRow copyWith({
    int? seq,
    String? operationKey,
    String? owner,
    String? kind,
    String? incidentId,
    Value<String?> payload = const Value.absent(),
    int? createdAtMs,
    int? attempts,
    Value<int?> rejectedAtMs = const Value.absent(),
    Value<String?> rejection = const Value.absent(),
  }) => QueuedOperationRow(
    seq: seq ?? this.seq,
    operationKey: operationKey ?? this.operationKey,
    owner: owner ?? this.owner,
    kind: kind ?? this.kind,
    incidentId: incidentId ?? this.incidentId,
    payload: payload.present ? payload.value : this.payload,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    attempts: attempts ?? this.attempts,
    rejectedAtMs: rejectedAtMs.present ? rejectedAtMs.value : this.rejectedAtMs,
    rejection: rejection.present ? rejection.value : this.rejection,
  );
  QueuedOperationRow copyWithCompanion(QueuedOperationsCompanion data) {
    return QueuedOperationRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      operationKey: data.operationKey.present ? data.operationKey.value : this.operationKey,
      owner: data.owner.present ? data.owner.value : this.owner,
      kind: data.kind.present ? data.kind.value : this.kind,
      incidentId: data.incidentId.present ? data.incidentId.value : this.incidentId,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAtMs: data.createdAtMs.present ? data.createdAtMs.value : this.createdAtMs,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      rejectedAtMs: data.rejectedAtMs.present ? data.rejectedAtMs.value : this.rejectedAtMs,
      rejection: data.rejection.present ? data.rejection.value : this.rejection,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueuedOperationRow(')
          ..write('seq: $seq, ')
          ..write('operationKey: $operationKey, ')
          ..write('owner: $owner, ')
          ..write('kind: $kind, ')
          ..write('incidentId: $incidentId, ')
          ..write('payload: $payload, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('attempts: $attempts, ')
          ..write('rejectedAtMs: $rejectedAtMs, ')
          ..write('rejection: $rejection')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(seq, operationKey, owner, kind, incidentId, payload, createdAtMs, attempts, rejectedAtMs, rejection);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueuedOperationRow &&
          other.seq == this.seq &&
          other.operationKey == this.operationKey &&
          other.owner == this.owner &&
          other.kind == this.kind &&
          other.incidentId == this.incidentId &&
          other.payload == this.payload &&
          other.createdAtMs == this.createdAtMs &&
          other.attempts == this.attempts &&
          other.rejectedAtMs == this.rejectedAtMs &&
          other.rejection == this.rejection);
}

class QueuedOperationsCompanion extends UpdateCompanion<QueuedOperationRow> {
  final Value<int> seq;
  final Value<String> operationKey;
  final Value<String> owner;
  final Value<String> kind;
  final Value<String> incidentId;
  final Value<String?> payload;
  final Value<int> createdAtMs;
  final Value<int> attempts;
  final Value<int?> rejectedAtMs;
  final Value<String?> rejection;
  const QueuedOperationsCompanion({
    this.seq = const Value.absent(),
    this.operationKey = const Value.absent(),
    this.owner = const Value.absent(),
    this.kind = const Value.absent(),
    this.incidentId = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rejectedAtMs = const Value.absent(),
    this.rejection = const Value.absent(),
  });
  QueuedOperationsCompanion.insert({
    this.seq = const Value.absent(),
    required String operationKey,
    required String owner,
    required String kind,
    required String incidentId,
    this.payload = const Value.absent(),
    required int createdAtMs,
    this.attempts = const Value.absent(),
    this.rejectedAtMs = const Value.absent(),
    this.rejection = const Value.absent(),
  }) : operationKey = Value(operationKey),
       owner = Value(owner),
       kind = Value(kind),
       incidentId = Value(incidentId),
       createdAtMs = Value(createdAtMs);
  static Insertable<QueuedOperationRow> custom({
    Expression<int>? seq,
    Expression<String>? operationKey,
    Expression<String>? owner,
    Expression<String>? kind,
    Expression<String>? incidentId,
    Expression<String>? payload,
    Expression<int>? createdAtMs,
    Expression<int>? attempts,
    Expression<int>? rejectedAtMs,
    Expression<String>? rejection,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (operationKey != null) 'operation_key': operationKey,
      if (owner != null) 'owner': owner,
      if (kind != null) 'kind': kind,
      if (incidentId != null) 'incident_id': incidentId,
      if (payload != null) 'payload': payload,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (attempts != null) 'attempts': attempts,
      if (rejectedAtMs != null) 'rejected_at_ms': rejectedAtMs,
      if (rejection != null) 'rejection': rejection,
    });
  }

  QueuedOperationsCompanion copyWith({
    Value<int>? seq,
    Value<String>? operationKey,
    Value<String>? owner,
    Value<String>? kind,
    Value<String>? incidentId,
    Value<String?>? payload,
    Value<int>? createdAtMs,
    Value<int>? attempts,
    Value<int?>? rejectedAtMs,
    Value<String?>? rejection,
  }) {
    return QueuedOperationsCompanion(
      seq: seq ?? this.seq,
      operationKey: operationKey ?? this.operationKey,
      owner: owner ?? this.owner,
      kind: kind ?? this.kind,
      incidentId: incidentId ?? this.incidentId,
      payload: payload ?? this.payload,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      attempts: attempts ?? this.attempts,
      rejectedAtMs: rejectedAtMs ?? this.rejectedAtMs,
      rejection: rejection ?? this.rejection,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (operationKey.present) {
      map['operation_key'] = Variable<String>(operationKey.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (incidentId.present) {
      map['incident_id'] = Variable<String>(incidentId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (rejectedAtMs.present) {
      map['rejected_at_ms'] = Variable<int>(rejectedAtMs.value);
    }
    if (rejection.present) {
      map['rejection'] = Variable<String>(rejection.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueuedOperationsCompanion(')
          ..write('seq: $seq, ')
          ..write('operationKey: $operationKey, ')
          ..write('owner: $owner, ')
          ..write('kind: $kind, ')
          ..write('incidentId: $incidentId, ')
          ..write('payload: $payload, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('attempts: $attempts, ')
          ..write('rejectedAtMs: $rejectedAtMs, ')
          ..write('rejection: $rejection')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoredIncidentsTable storedIncidents = $StoredIncidentsTable(this);
  late final $SyncEntriesTable syncEntries = $SyncEntriesTable(this);
  late final $QueuedOperationsTable queuedOperations = $QueuedOperationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [storedIncidents, syncEntries, queuedOperations];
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
typedef $$QueuedOperationsTableCreateCompanionBuilder = QueuedOperationsCompanion Function({
  Value<int> seq,
  required String operationKey,
  required String owner,
  required String kind,
  required String incidentId,
  Value<String?> payload,
  required int createdAtMs,
  Value<int> attempts,
  Value<int?> rejectedAtMs,
  Value<String?> rejection,
});
typedef $$QueuedOperationsTableUpdateCompanionBuilder = QueuedOperationsCompanion Function({
  Value<int> seq,
  Value<String> operationKey,
  Value<String> owner,
  Value<String> kind,
  Value<String> incidentId,
  Value<String?> payload,
  Value<int> createdAtMs,
  Value<int> attempts,
  Value<int?> rejectedAtMs,
  Value<String?> rejection,
});

class $$QueuedOperationsTableFilterComposer extends Composer<_$AppDatabase, $QueuedOperationsTable> {
  $$QueuedOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operationKey =>
      $composableBuilder(column: $table.operationKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get incidentId =>
      $composableBuilder(column: $table.incidentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtMs =>
      $composableBuilder(column: $table.createdAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rejectedAtMs =>
      $composableBuilder(column: $table.rejectedAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rejection =>
      $composableBuilder(column: $table.rejection, builder: (column) => ColumnFilters(column));
}

class $$QueuedOperationsTableOrderingComposer extends Composer<_$AppDatabase, $QueuedOperationsTable> {
  $$QueuedOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operationKey =>
      $composableBuilder(column: $table.operationKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get incidentId =>
      $composableBuilder(column: $table.incidentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtMs =>
      $composableBuilder(column: $table.createdAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rejectedAtMs =>
      $composableBuilder(column: $table.rejectedAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rejection =>
      $composableBuilder(column: $table.rejection, builder: (column) => ColumnOrderings(column));
}

class $$QueuedOperationsTableAnnotationComposer extends Composer<_$AppDatabase, $QueuedOperationsTable> {
  $$QueuedOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get operationKey =>
      $composableBuilder(column: $table.operationKey, builder: (column) => column);

  GeneratedColumn<String> get owner => $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get incidentId => $composableBuilder(column: $table.incidentId, builder: (column) => column);

  GeneratedColumn<String> get payload => $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(column: $table.createdAtMs, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get rejectedAtMs => $composableBuilder(column: $table.rejectedAtMs, builder: (column) => column);

  GeneratedColumn<String> get rejection => $composableBuilder(column: $table.rejection, builder: (column) => column);
}

class $$QueuedOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QueuedOperationsTable,
          QueuedOperationRow,
          $$QueuedOperationsTableFilterComposer,
          $$QueuedOperationsTableOrderingComposer,
          $$QueuedOperationsTableAnnotationComposer,
          $$QueuedOperationsTableCreateCompanionBuilder,
          $$QueuedOperationsTableUpdateCompanionBuilder,
          (QueuedOperationRow, BaseReferences<_$AppDatabase, $QueuedOperationsTable, QueuedOperationRow>),
          QueuedOperationRow,
          PrefetchHooks Function()
        > {
  $$QueuedOperationsTableTableManager(_$AppDatabase db, $QueuedOperationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$QueuedOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$QueuedOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$QueuedOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> operationKey = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> incidentId = const Value.absent(),
                Value<String?> payload = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int?> rejectedAtMs = const Value.absent(),
                Value<String?> rejection = const Value.absent(),
              }) => QueuedOperationsCompanion(
                seq: seq,
                operationKey: operationKey,
                owner: owner,
                kind: kind,
                incidentId: incidentId,
                payload: payload,
                createdAtMs: createdAtMs,
                attempts: attempts,
                rejectedAtMs: rejectedAtMs,
                rejection: rejection,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String operationKey,
                required String owner,
                required String kind,
                required String incidentId,
                Value<String?> payload = const Value.absent(),
                required int createdAtMs,
                Value<int> attempts = const Value.absent(),
                Value<int?> rejectedAtMs = const Value.absent(),
                Value<String?> rejection = const Value.absent(),
              }) => QueuedOperationsCompanion.insert(
                seq: seq,
                operationKey: operationKey,
                owner: owner,
                kind: kind,
                incidentId: incidentId,
                payload: payload,
                createdAtMs: createdAtMs,
                attempts: attempts,
                rejectedAtMs: rejectedAtMs,
                rejection: rejection,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QueuedOperationsTable, QueuedOperationRow>(table),
                  BaseReferences<_$AppDatabase, $QueuedOperationsTable, QueuedOperationRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QueuedOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QueuedOperationsTable,
      QueuedOperationRow,
      $$QueuedOperationsTableFilterComposer,
      $$QueuedOperationsTableOrderingComposer,
      $$QueuedOperationsTableAnnotationComposer,
      $$QueuedOperationsTableCreateCompanionBuilder,
      $$QueuedOperationsTableUpdateCompanionBuilder,
      (QueuedOperationRow, BaseReferences<_$AppDatabase, $QueuedOperationsTable, QueuedOperationRow>),
      QueuedOperationRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoredIncidentsTableTableManager get storedIncidents =>
      $$StoredIncidentsTableTableManager(_db, _db.storedIncidents);
  $$SyncEntriesTableTableManager get syncEntries => $$SyncEntriesTableTableManager(_db, _db.syncEntries);
  $$QueuedOperationsTableTableManager get queuedOperations =>
      $$QueuedOperationsTableTableManager(_db, _db.queuedOperations);
}
