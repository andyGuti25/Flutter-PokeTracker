import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cubit to manage the application's theme (light, dark, or system).
/// The state is represented as a ThemeMode.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system) {
    _loadTheme(); // Load saved theme from SharedPreferences when initialized
  }

  /// Load the saved theme from SharedPreferences
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString("theme") ?? "system";

    if (theme == "light") {
      emit(ThemeMode.light); // Apply light theme
    } else if (theme == "dark") {
      emit(ThemeMode.dark); // Apply dark theme
    } else {
      emit(ThemeMode.system); // Default to system theme
    }
  }

  /// Save the selected theme to SharedPreferences and update the state
  Future<void> setTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("theme", theme);

    if (theme == "light") {
      emit(ThemeMode.light);
    } else if (theme == "dark") {
      emit(ThemeMode.dark);
    } else {
      emit(ThemeMode.system);
    }
  }
}
