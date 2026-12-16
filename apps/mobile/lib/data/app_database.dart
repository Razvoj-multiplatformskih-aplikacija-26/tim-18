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

@DriftDatabase(tables: [StoredIncidents, SyncEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
