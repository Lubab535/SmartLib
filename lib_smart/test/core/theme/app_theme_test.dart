import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

void main() {
  test('light and dark themes share the custom Material 3 design system', () {
    final light = AppTheme.light;
    final dark = AppTheme.dark;

    expect(light.useMaterial3, isTrue);
    expect(dark.useMaterial3, isTrue);
    expect(light.textTheme.bodyMedium?.fontFamily, 'PlusJakartaSans');
    expect(dark.textTheme.bodyMedium?.fontFamily, 'PlusJakartaSans');
    expect(light.cardTheme.elevation, 0);
    expect(dark.cardTheme.elevation, 0);
    expect(light.colorScheme.surface, isNot(dark.colorScheme.surface));
  });
}
