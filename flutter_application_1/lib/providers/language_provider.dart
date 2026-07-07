import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  String _language = 'Indonesia';

  String get language => _language;

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString('language') ?? 'Indonesia';
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    notifyListeners();
  }

  // Basic dictionary for major UI elements
  final Map<String, String> _enDict = {
    // Bottom Nav
    'Beranda': 'Home',
    'Cari': 'Search',
    'Favorit': 'Favorites',
    'Resep Saya': 'My Recipes',
    'Profil': 'Profile',
    // Profil Screen
    'Pengaturan': 'Settings',
    'AKUN': 'ACCOUNT',
    'Pengaturan Profil': 'Profile Settings',
    'Edit Profil': 'Edit Profile',
    'Ubah Password': 'Change Password',
    'PREFERENSI': 'PREFERENCES',
    'Bahasa': 'Language',
    'Tema': 'Theme',
    'RESEP': 'RECIPES',
    'Favorite Saya': 'My Favorites',
    // Theme options
    'Terang': 'Light',
    'Gelap': 'Dark',
    'Mengikuti Sistem': 'System Default',
    // Beranda
    'Kategori': 'Categories',
    'Resep Populer': 'Popular Recipes',
    'Resep Terbaru': 'Latest Recipes',
    'Lihat semua': 'See all',
  };

  // Helper method to translate strings
  String translate(String text) {
    if (_language == 'English') {
      return _enDict[text] ?? text;
    }
    return text; // Default is Indonesia
  }
}
