import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString("theme") ?? "system";
    if (theme == "light") {
      emit(ThemeMode.light);
    } else if (theme == "dark") {
      emit(ThemeMode.dark);
    } else {
      emit(ThemeMode.system);
    }
  }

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
