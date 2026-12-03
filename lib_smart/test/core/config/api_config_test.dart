import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/core/config/api_config.dart';

void main() {
  group('ApiConfig.validateBaseUrl', () {
    test('allows the emulator HTTP endpoint for debug builds', () {
      expect(
        ApiConfig.validateBaseUrl(
          'http://10.0.2.2:8000/api',
          isRelease: false,
        ),
        'http://10.0.2.2:8000/api',
      );
    });

    test('requires HTTPS for release builds', () {
      expect(
        () => ApiConfig.validateBaseUrl(
          'http://api.example.test',
          isRelease: true,
        ),
        throwsStateError,
      );
    });

    test('rejects invalid API URLs', () {
      expect(
        () => ApiConfig.validateBaseUrl('not-a-url', isRelease: false),
        throwsStateError,
      );
    });
  });
}
