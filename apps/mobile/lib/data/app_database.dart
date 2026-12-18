import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// The incidents of the signed-in user, kept on the device. One row is one
/// incident: the columns the app asks by (id, time) and the whole incident as
/// the JSON the server sends (`IncidentDto`), so there is one translation
/// between the incident and its stored form, the one in the mapping package.
class StoredIncidents extends Table {
  TextColumn get id => text()();

  /// Milliseconds since epoch, to sort newest first.
  IntColumn get reportedAtMs => integer()();

  /// `IncidentDto` as JSON.
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Small facts about the stored data: whose it is and when the server last
/// answered a refresh.
class SyncEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The queue of operations made on this phone and not yet confirmed by the
/// server (KT3). It is not wiped at sign-out: an unsent report of a marshal
/// waits here for their next sign-in, and nobody else sees or sends it.
@DataClassName('QueuedOperationRow')
class QueuedOperations extends Table {
  /// The order the operations were made in; they are sent in this order.
  IntColumn get seq => integer().autoIncrement()();

  /// The Idempotency-Key, made when the operation entered the queue.
  TextColumn get operationKey => text().unique()();

  /// The user who made it (`UserId`).
  TextColumn get owner => text()();

  /// `report` or `withdraw` (`OperationKind`).
  TextColumn get kind => text()();
  TextColumn get incidentId => text()();

  /// For a report: the incident as `IncidentDto` JSON.
  TextColumn get payload => text().nullable()();

  /// When the user made it, milliseconds since epoch (device time).
  IntColumn get createdAtMs => integer()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Set when the server refused it: when, and the error as `ApiErrorDto` JSON.
  IntColumn get rejectedAtMs => integer().nullable()();
  TextColumn get rejection => text().nullable()();
}

@DriftDatabase(tables: [StoredIncidents, SyncEntries, QueuedOperations])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// 1: KT3 step 1 (incidents on the device). 2: the queue of operations.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(queuedOperations);
    },
  );
}
