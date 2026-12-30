import 'package:flutter_mydompet/core/constants/app_colors.dart';
import 'package:flutter_mydompet/core/theme/app_theme.dart';
import 'package:flutter_mydompet/core/theme/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('bawaan terang, pilihan gelap tersimpan', () async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController.load();
    expect(AppColors.current, AppPalette.light);
    expect(AppTheme.current.scaffoldBackgroundColor, AppPalette.light.background);

    await ThemeController.setDark(true);
    expect(AppTheme.current.scaffoldBackgroundColor, AppPalette.dark.background);

    await ThemeController.load();
    expect(ThemeController.isDark.value, isTrue);
    await ThemeController.setDark(false);
  });
}
