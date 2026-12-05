import 'package:flutter/material.dart';
import 'package:googleapis/calendar/v3.dart' as cal;
import '../models/demo_account.dart';
import '../services/google_calendar_service.dart';
import '../../prayer_times/models/prayer_time.dart';

class AuthProvider extends ChangeNotifier {
  final GoogleCalendarService _calendarService = GoogleCalendarService();

  bool _isLoggedIn = false;
  bool _isLoading = false;
  bool _isSyncing = false;
  String _displayName = '';
  String _email = '';
  String? _photoUrl;
  String _lastSyncMessage = '';
  DemoAccount? _demoAccount;

  bool get isLoggedIn => _isLoggedIn;
  bool get isDemo => _demoAccount != null;
  String get calendarScope => !_isLoggedIn
      ? 'guest'
      : '${isDemo ? 'demo' : 'google'}_${email.toLowerCase()}';
  bool get isAdmin => _isLoggedIn && _demoAccount == DemoAccount.admin;
  String get roleLabel =>
      isAdmin ? DemoAccount.admin.roleLabel : DemoAccount.user.roleLabel;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  String get displayName => _displayName;
  String get email => _email;
  String? get photoUrl => _photoUrl;
  String get lastSyncMessage => _lastSyncMessage;

  Future<void> signInWithGoogle() async {
    if (_isLoading || _isLoggedIn) return;
    _isLoading = true;
    notifyListeners();

    try {
      final account = await _calendarService.signIn();
      if (account != null) {
        _isLoggedIn = true;
        _displayName = account.displayName ?? 'Pengguna Google';
        _email = account.email;
        _photoUrl = account.photoUrl;
        _lastSyncMessage = 'Login berhasil dengan ${account.email}';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool signInWithDemoAccount(String email, String password) {
    if (_isLoading || _isLoggedIn || password.trim() != DemoAccount.password) {
      return false;
    }
    final normalizedEmail = email.trim().toLowerCase();
    final account = DemoAccount.values
        .where((account) => account.email == normalizedEmail)
        .firstOrNull;
    if (account == null) return false;

    _demoAccount = account;
    _isLoggedIn = true;
    _displayName = account.displayName;
    _email = account.email;
    _lastSyncMessage = 'Masuk dengan akun demo ITBS';
    notifyListeners();
    return true;
  }

  Future<void> signOut() async {
    if (_isLoading || _isSyncing) return;
    _isLoading = true;
    final wasDemo = _demoAccount != null;
    _demoAccount = null;
    _isLoggedIn = false;
    _displayName = '';
    _email = '';
    _photoUrl = null;
    _lastSyncMessage = '';
    notifyListeners();
    if (!wasDemo) await _calendarService.signOut();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> syncToCalendar({
    required String cityName,
    required PrayerTime prayerTime,
    required DateTime date,
  }) async {
    if (!_isLoggedIn) {
      _lastSyncMessage = 'Silakan masuk ke akun Google Anda terlebih dahulu.';
      notifyListeners();
      return false;
    }

    if (isDemo) {
      _lastSyncMessage = 'Akun demo hanya memakai kalender lokal.';
      notifyListeners();
      return false;
    }
    if (_isSyncing || _isLoading) return false;
    _isSyncing = true;
    _lastSyncMessage = 'Sedang menyinkronkan jadwal...';
    notifyListeners();
    try {
      final success = await _calendarService.syncPrayerTimesToCalendar(
        cityName: cityName,
        prayerTime: prayerTime,
        date: date,
      );
      _lastSyncMessage = success
          ? 'Lima waktu sholat tersimpan di Google Calendar.'
          : 'Sinkronisasi belum selesai. Periksa Google Calendar.';
      return success;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<List<cal.Event>> fetchGoogleCalendarEvents({
    DateTime? timeMin,
    DateTime? timeMax,
  }) async {
    if (!isLoggedIn || isDemo) throw StateError('Akun Google belum terhubung.');
    return _calendarService.fetchCalendarEvents(
      timeMin: timeMin,
      timeMax: timeMax,
    );
  }
}
