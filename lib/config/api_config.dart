import 'package:flutter/foundation.dart';

class ApiConfig {
  static const int port = 3000;

  static const Duration timeout = Duration(seconds: 10);

  /// Override with `--dart-define=API_BASE_URL=http://<host>:3000` when the
  /// API is not running on the same machine (for example, a physical phone).
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    if(kIsWeb) return 'http://localhost:$port';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$port';
    }
    return 'http://localhost:$port';
  }
}
