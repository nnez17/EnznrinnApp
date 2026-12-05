import 'package:shared_preferences/shared_preferences.dart';

import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

/// Local preference persistence: appearance, theme, current user.
///
/// Written through [SharedPreferences] so both settings survive restarts
/// (PRD §6) and are applied on the first frame after load. [PreferencesStore.memory]
/// backs the same API with a map, which is what widget previews and tests use:
/// they must render without a platform channel.
class PreferencesStore {
  PreferencesStore(SharedPreferences prefs) : _prefs = prefs;

  PreferencesStore.memory() : _prefs = null;

  final SharedPreferences? _prefs;
  final Map<String, Object> _memory = {};

  static const _kTheme = '@enznrinn_theme';
  static const _kAppearance = '@enznrinn_appearance';
  static const _kUser = '@enznrinn_user';
  static const _kBlur = '@enznrinn_blur';

  String? _readString(String key) => _prefs?.getString(key) ?? _memory[key] as String?;

  bool? _readBool(String key) => _prefs?.getBool(key) ?? _memory[key] as bool?;

  Future<void> _write(String key, Object value) async {
    _memory[key] = value;
    switch (value) {
      case final String s:
        await _prefs?.setString(key, s);
      case final bool b:
        await _prefs?.setBool(key, b);
    }
  }

  AppThemeMode readTheme() {
    final raw = _readString(_kTheme);
    for (final mode in AppThemeMode.values) {
      if (mode.name == raw) return mode;
    }
    return AppThemeMode.light;
  }

  Future<void> writeTheme(AppThemeMode mode) => _write(_kTheme, mode.name);

  AppAppearance readAppearance() {
    final raw = _readString(_kAppearance);
    for (final a in AppAppearance.values) {
      if (a.name == raw) return a;
    }
    return AppAppearance.modernIOS;
  }

  Future<void> writeAppearance(AppAppearance appearance) =>
      _write(_kAppearance, appearance.name);

  String readUserName() => _readString(_kUser) ?? 'Noval';

  Future<void> writeUserName(String name) => _write(_kUser, name);

  bool readBlurEnabled() => _readBool(_kBlur) ?? true;

  Future<void> writeBlurEnabled(bool enabled) => _write(_kBlur, enabled);
}
