import 'package:flutter/foundation.dart';

class ApiConfig {
  const ApiConfig._();

  static final String baseUrl = validateBaseUrl(
    const String.fromEnvironment(
      'API_BASE_URL',
    ),
    isRelease: kReleaseMode,
  );

  static String defaultBaseUrlFor({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    if (!isWeb && platform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    return 'http://127.0.0.1:8000/api';
  }

  @visibleForTesting
  static String validateBaseUrl(
    String value, {
    required bool isRelease,
  }) {
    final resolvedValue = value.trim().isEmpty
        ? defaultBaseUrlFor(isWeb: kIsWeb, platform: defaultTargetPlatform)
        : value;
    final uri = Uri.tryParse(resolvedValue);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        !{'http', 'https'}.contains(uri.scheme.toLowerCase())) {
      throw StateError('API_BASE_URL must be an absolute HTTP(S) URL.');
    }

    if (isRelease && uri.scheme.toLowerCase() != 'https') {
      throw StateError('Release builds require an HTTPS API_BASE_URL.');
    }

    return resolvedValue;
  }
}
