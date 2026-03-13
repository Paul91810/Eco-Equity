import 'package:flutter_test/flutter_test.dart';

import 'package:eco_equity/core/theme/app_theme.dart';

void main() {
  test('light theme uses material 3', () {
    expect(AppTheme.lightTheme.useMaterial3, isTrue);
  });
}
