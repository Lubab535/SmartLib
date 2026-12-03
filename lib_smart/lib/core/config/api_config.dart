import 'package:flutter/foundation.dart';

class ApiConfig {
  const ApiConfig._();

  static final String baseUrl = validateBaseUrl(
    const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000/api',
    ),
    isRelease: kReleaseMode,
  );

  @visibleForTesting
  static String validateBaseUrl(
    String value, {
    required bool isRelease,
  }) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        !{'http', 'https'}.contains(uri.scheme.toLowerCase())) {
      throw StateError('API_BASE_URL must be an absolute HTTP(S) URL.');
    }

    if (isRelease && uri.scheme.toLowerCase() != 'https') {
      throw StateError('Release builds require an HTTPS API_BASE_URL.');
    }

    return value;
  }
}
