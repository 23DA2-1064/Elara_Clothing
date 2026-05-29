import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsManager {
  static final _settingsController = StreamController<SettingsState>.broadcast();
  static Stream<SettingsState> get settingsStream => _settingsController.stream;

  static SettingsState _state = SettingsState(
    themeMode: ThemeMode.light,
    isBiometricsEnabled: false,
  );

  static SettingsState get currentState => _state;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    final themeString = prefs.getString('theme_mode') ?? 'light';
    final isBiometricsEnabled = prefs.getBool('biometrics_enabled') ?? false;

    _state = SettingsState(
      themeMode: themeString == 'dark' ? ThemeMode.dark : ThemeMode.light,
      isBiometricsEnabled: isBiometricsEnabled,
    );
    _settingsController.add(_state);
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    _state = _state.copyWith(themeMode: mode);
    _settingsController.add(_state);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', mode == ThemeMode.dark ? 'dark' : 'light');
  }

  static Future<void> setBiometricsEnabled(bool enabled) async {
    _state = _state.copyWith(isBiometricsEnabled: enabled);
    _settingsController.add(_state);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometrics_enabled', enabled);
  }

  static Future<void> resetToLightMode() async {
    _state = SettingsState(
      themeMode: ThemeMode.light,
      isBiometricsEnabled: false,
    );
    _settingsController.add(_state);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('theme_mode');
    await prefs.remove('biometrics_enabled');
  }
}

class SettingsState {
  final ThemeMode themeMode;
  final bool isBiometricsEnabled;

  SettingsState({
    required this.themeMode,
    this.isBiometricsEnabled = false,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? isBiometricsEnabled,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      isBiometricsEnabled: isBiometricsEnabled ?? this.isBiometricsEnabled,
    );
  }
}
