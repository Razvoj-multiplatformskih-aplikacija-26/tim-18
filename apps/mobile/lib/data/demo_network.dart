import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// A switch between the app and the network, for the demo on one computer.
///
/// On the iOS simulator the server is on `localhost`, so neither airplane
/// mode nor switching Wi-Fi off cuts the app from it, and stopping the server
/// cuts the backoffice too. For the conflict demo the phone must be offline
/// while the direction is online: with the switch on, every request of this
/// app fails exactly as without a network (no answer), and nothing else
/// changes. Only in debug builds (see the menu on the incident list); on a
/// real phone airplane mode does the same.
final class DemoNetwork extends http.BaseClient {
  DemoNetwork(this._inner);

  final http.Client _inner;

  /// True: the app has no connection.
  final cut = ValueNotifier<bool>(false);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (cut.value) return Future.error(http.ClientException('Nema mreže (demo prekid).', request.url));
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    cut.dispose();
  }
}
