import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/dummy_doa.dart';

enum UserRole { user, admin }

class SettingsProvider extends ChangeNotifier {
  static const String _keyThemeMode = 'settings_theme_mode';
  static const String _keyVibration = 'settings_vibration';
  static const String _keyLanguage = 'settings_language';
  static const String _keyUserRole = 'settings_user_role';
  static const String _keyFavoriteDoaIds = 'settings_favorite_doa_ids';
  static const String _keyPrayerNotification = 'settings_prayer_notification';

  ThemeMode _themeMode = ThemeMode.system;
  bool _isVibrationEnabled = true;
  String _languageCode = 'id'; // 'id' or 'en'
  UserRole _userRole = UserRole.user;
  List<String> _favoriteDoaIds = [];
  bool _isPrayerNotificationEnabled = false;

  ThemeMode get themeMode => _themeMode;
  bool get isVibrationEnabled => _isVibrationEnabled;
  String get languageCode => _languageCode;
  Locale get currentLocale => Locale(_languageCode);
  UserRole get userRole => _userRole;
  bool get isAdmin => _userRole == UserRole.admin;
  List<String> get favoriteDoaIds => List.unmodifiable(_favoriteDoaIds);
  bool get isPrayerNotificationEnabled => _isPrayerNotificationEnabled;

  SettingsProvider() {
    _favoriteDoaIds = dummyDoa.where((d) => d.isFavorit).map((d) => d.id).toList();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt(_keyThemeMode);
      if (themeIndex != null && themeIndex >= 0 && themeIndex < ThemeMode.values.length) {
        _themeMode = ThemeMode.values[themeIndex];
      }

      final vib = prefs.getBool(_keyVibration);
      if (vib != null) {
        _isVibrationEnabled = vib;
      }

      final lang = prefs.getString(_keyLanguage);
      if (lang != null && (lang == 'id' || lang == 'en')) {
        _languageCode = lang;
      }

      final roleIndex = prefs.getInt(_keyUserRole);
      if (roleIndex != null && roleIndex >= 0 && roleIndex < UserRole.values.length) {
        _userRole = UserRole.values[roleIndex];
      }

      final favIds = prefs.getStringList(_keyFavoriteDoaIds);
      if (favIds != null) {
        _favoriteDoaIds = favIds;
      }

      final notifEnabled = prefs.getBool(_keyPrayerNotification);
      if (notifEnabled != null) {
        _isPrayerNotificationEnabled = notifEnabled;
      }

      notifyListeners();
    } catch (_) {
      // Fallback to defaults
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyThemeMode, mode.index);
    } catch (_) {}
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    _isVibrationEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyVibration, enabled);
    } catch (_) {}
  }

  Future<void> setLanguage(String code) async {
    if (code == 'id' || code == 'en') {
      _languageCode = code;
      notifyListeners();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keyLanguage, code);
      } catch (_) {}
    }
  }

  Future<void> setUserRole(UserRole role) async {
    _userRole = role;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyUserRole, role.index);
    } catch (_) {}
  }

  Future<void> toggleUserRole() async {
    await setUserRole(_userRole == UserRole.user ? UserRole.admin : UserRole.user);
  }

  bool isDoaFavorit(String id) => _favoriteDoaIds.contains(id);

  Future<void> toggleFavoriteDoa(String id) async {
    if (_favoriteDoaIds.contains(id)) {
      _favoriteDoaIds.remove(id);
    } else {
      _favoriteDoaIds.add(id);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyFavoriteDoaIds, _favoriteDoaIds);
    } catch (_) {}
  }

  Future<void> setPrayerNotificationEnabled(bool enabled) async {
    _isPrayerNotificationEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyPrayerNotification, enabled);
    } catch (_) {}
  }

  /// Trigger haptic feedback if enabled in settings
  void triggerHaptic() {
    if (_isVibrationEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void triggerSuccessHaptic() {
    if (_isVibrationEnabled) {
      HapticFeedback.mediumImpact();
    }
  }
}
