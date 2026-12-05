import 'package:shared_preferences/shared_preferences.dart';

import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

/// Local preference persistence: appearance, theme, current user.
///
/// Written through [SharedPreferences] so both settings survive restarts
/// (PRD §6) and are applied on the first frame after load.
class PreferencesStore {
  PreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kTheme = '@enznrinn_theme';
  static const _kAppearance = '@enznrinn_appearance';
  static const _kUser = '@enznrinn_user';
  static const _kBlur = '@enznrinn_blur';

  AppThemeMode readTheme() {
    final raw = _prefs.getString(_kTheme);
    for (final mode in AppThemeMode.values) {
      if (mode.name == raw) return mode;
    }
    return AppThemeMode.light;
  }

  Future<void> writeTheme(AppThemeMode mode) => _prefs.setString(_kTheme, mode.name);

  AppAppearance readAppearance() {
    final raw = _prefs.getString(_kAppearance);
    for (final a in AppAppearance.values) {
      if (a.name == raw) return a;
    }
    return AppAppearance.modernIOS;
  }

  Future<void> writeAppearance(AppAppearance appearance) =>
      _prefs.setString(_kAppearance, appearance.name);

  String readUserName() => _prefs.getString(_kUser) ?? 'Noval';

  Future<void> writeUserName(String name) => _prefs.setString(_kUser, name);

  bool readBlurEnabled() => _prefs.getBool(_kBlur) ?? true;

  Future<void> writeBlurEnabled(bool enabled) => _prefs.setBool(_kBlur, enabled);
}
