import 'package:domain/domain.dart';

/// The port to the database on the device. Screens never read the server
/// directly: the server's answer is written here and the screens read from
/// here, through the streams.
///
/// The app supplies the implementation (SQLite through drift); the shared
/// packages only know this interface.
abstract interface class LocalIncidentStore {
  /// Tells the store whose data it holds. When the stored data belongs to
  /// somebody else, it is wiped first: one device never shows one user the
  /// data of another.
  Future<void> bindTo(UserId owner);

  /// The stored incidents, newest first. Emits the current list when listened
  /// to, and again after every change.
  Stream<List<Incident>> watchIncidents();

  /// When the server last answered a refresh; null if never. Emits the
  /// current value when listened to, and again after every change.
  Stream<DateTime?> watchLastRefresh();

  /// Replaces everything stored with what the server returned and remembers
  /// [refreshedAt], in one step (all or nothing).
  Future<void> replaceAll(List<Incident> incidents, {required DateTime refreshedAt});

  /// Stores one incident the server has just confirmed.
  Future<void> upsert(Incident incident);

  /// Removes one incident (a withdrawn report).
  Future<void> remove(IncidentId id);

  /// Removes everything that belongs to the signed-in user (sign-out).
  Future<void> clear();
}
