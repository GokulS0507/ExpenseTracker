import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';

class SettingsProvider with ChangeNotifier {
  String _currencySymbol = '₹';
  String _currencyCode = 'INR';
  String _currentThemeName = AppTheme.classicLight;

  String get currencySymbol => _currencySymbol;
  String get currencyCode => _currencyCode;
  String get currentThemeName => _currentThemeName;
  
  ThemeData get currentTheme => (AppTheme.themes[_currentThemeName] ?? AppTheme.themes[AppTheme.classicLight]!).light;
  ThemeData get currentDarkTheme => (AppTheme.themes[_currentThemeName] ?? AppTheme.themes[AppTheme.classicLight]!).dark;

  bool _isDailyReminderEnabled = false;
  TimeOfDay _dailyReminderTime = const TimeOfDay(hour: 20, minute: 0);
  double _expenseLimit = 0.0;

  bool get isDailyReminderEnabled => _isDailyReminderEnabled;
  TimeOfDay get dailyReminderTime => _dailyReminderTime;
  double get expenseLimit => _expenseLimit;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _currencySymbol = prefs.getString('currencySymbol') ?? '₹';
    _currencyCode = prefs.getString('currencyCode') ?? 'INR';
    _currentThemeName = prefs.getString('themeName') ?? AppTheme.classicLight;
    
    _isDailyReminderEnabled = prefs.getBool('isDailyReminderEnabled') ?? false;
    final hour = prefs.getInt('reminderHour') ?? 20;
    final minute = prefs.getInt('reminderMinute') ?? 0;
    _dailyReminderTime = TimeOfDay(hour: hour, minute: minute);
    
    _expenseLimit = prefs.getDouble('expenseLimit') ?? 0.0;
    
    if (_isDailyReminderEnabled) {
        NotificationService().scheduleDailyNotification(_dailyReminderTime);
    }
    
    notifyListeners();
  }

  Future<void> setCurrency(String symbol, String code) async {
    _currencySymbol = symbol;
    _currencyCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currencySymbol', symbol);
    await prefs.setString('currencyCode', code);
    notifyListeners();
  }

  Future<void> setTheme(String themeName) async {
    if (AppTheme.themes.containsKey(themeName)) {
      _currentThemeName = themeName;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeName', themeName);
      notifyListeners();
    }
  }

  Future<void> setDailyReminder(bool enabled, {TimeOfDay? time}) async {
    final prefs = await SharedPreferences.getInstance();
    _isDailyReminderEnabled = enabled;
    await prefs.setBool('isDailyReminderEnabled', enabled);
    
    if (time != null) {
      _dailyReminderTime = time;
      await prefs.setInt('reminderHour', time.hour);
      await prefs.setInt('reminderMinute', time.minute);
    }

    if (enabled) {
      await NotificationService().scheduleDailyNotification(_dailyReminderTime);
    } else {
      await NotificationService().cancelDailyNotification();
    }
    notifyListeners();
  }

  Future<void> setExpenseLimit(double limit) async {
    final prefs = await SharedPreferences.getInstance();
    _expenseLimit = limit;
    await prefs.setDouble('expenseLimit', limit);
    notifyListeners();
  }
}
