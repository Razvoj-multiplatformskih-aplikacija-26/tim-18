import 'package:flutter_web_plugins/flutter_web_plugins.dart';

import 'location_source.dart';

/// In the browser the plugin has no implementation.
final class UnsupportedLocationSourceWeb {
  static void registerWith(Registrar registrar) => UnsupportedLocationSource.registerWith();
}
