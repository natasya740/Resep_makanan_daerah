import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  String _themeString = 'Terang';

  ThemeMode get themeMode => _themeMode;
  String get themeString => _themeString;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _themeString = prefs.getString('theme') ?? 'Terang';
    _updateThemeMode();
    notifyListeners();
  }

  Future<void> setTheme(String theme) async {
    _themeString = theme;
    _updateThemeMode();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
    notifyListeners();
  }
  
  void _updateThemeMode() {
    if (_themeString == 'Gelap') {
      _themeMode = ThemeMode.dark;
    } else if (_themeString == 'Mengikuti Sistem') {
      _themeMode = ThemeMode.system;
    } else {
      _themeMode = ThemeMode.light;
    }
  }
}
