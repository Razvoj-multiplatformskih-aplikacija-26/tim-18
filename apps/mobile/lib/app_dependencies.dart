import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';

import 'data/demo_network.dart';

/// Everything the app needs from the outside: where data comes from, who is
/// signed in, and how ids and time are produced. Screens never see the
/// concrete repository.
class AppDependencies {
  AppDependencies({
    required this.repository,
    required this.user,
    this.onFailNextRequest,
    this.onEmptyNextRequest,
    this.onSignOut,
    IncidentId Function()? newId,
    this.now,
    this.locator = const NoMarshalLocator(),
    this.demoNetwork,
  }) : newId = newId ?? _timestampId;

  final IncidentRepository repository;
  final User user;
  final IncidentId Function() newId;

  /// The clock the BLoC stamps reports with. Null means the real clock.
  final DateTime Function()? now;

  /// Where the marshal stands (the location plugin, through its adapter).
  /// Without it the report form says location is not available.
  final MarshalLocator locator;

  /// The demo switch for "no network" (debug builds over the server only).
  final DemoNetwork? demoNetwork;

  /// Set only while a fake repository is plugged in; it drives the demo menu.
  final void Function()? onFailNextRequest;

  /// Same for the empty list screen.
  final void Function()? onEmptyNextRequest;

  /// Set when the app has a login (the real setup); the sign-out button uses it.
  final void Function()? onSignOut;

  /// The id of a new report is made on the phone, so a report made without a
  /// signal already has its final id; sent twice, it is still one report.
  /// The random part keeps two phones from ever making the same id.
  static IncidentId _timestampId() => IncidentId('i-${newOperationKey()}');
}
