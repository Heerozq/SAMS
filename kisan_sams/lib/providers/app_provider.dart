import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppProvider extends ChangeNotifier {
  final Box _settingsBox = Hive.box('settings');
  
  Locale _locale = const Locale('en');
  int _selectedNavIndex = 0;
  
  AppProvider() {
    _loadSettings();
  }
  
  Locale get locale => _locale;
  int get selectedNavIndex => _selectedNavIndex;
  
  void _loadSettings() {
    final savedLocale = _settingsBox.get('locale', defaultValue: 'en');
    _locale = Locale(savedLocale);
    notifyListeners();
  }
  
  void setLocale(Locale locale) {
    _locale = locale;
    _settingsBox.put('locale', locale.languageCode);
    notifyListeners();
  }
  
  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }
}
