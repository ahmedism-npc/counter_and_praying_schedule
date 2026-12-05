import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/calendar_agenda.dart';

class CalendarProvider extends ChangeNotifier {
  final AuthProvider _auth;
  late String _scope;
  late Future<void> _ready;
  int _generation = 0;
  bool _importing = false;
  String get _storageKey => 'calendar_v2_$_scope';

  List<CalendarAgenda> _agendas = [];
  bool _isLoading = false;
  String _statusMessage = '';

  List<CalendarAgenda> get agendas => List.unmodifiable(_agendas);
  bool get isLoading => _isLoading;
  String get statusMessage => _statusMessage;

  CalendarProvider(this._auth) {
    _scope = _auth.calendarScope;
    _ready = _loadAgendas(_generation);
    _auth.addListener(_onAccountChanged);
  }

  void _onAccountChanged() {
    if (_scope == _auth.calendarScope) return;
    _generation++;
    _scope = _auth.calendarScope;
    _agendas = [];
    _statusMessage = '';
    _importing = false;
    _ready = _loadAgendas(_generation);
  }

  @override
  void dispose() {
    _generation++;
    _auth.removeListener(_onAccountChanged);
    super.dispose();
  }

  /// Get agendas for a specific date (matching year, month, and day)
  List<CalendarAgenda> getAgendasForDate(DateTime date) {
    return _agendas.where((agenda) {
      return agenda.date.year == date.year &&
          agenda.date.month == date.month &&
          agenda.date.day == date.day;
    }).toList();
  }

  /// Checks if any agenda exists on a specific date
  bool hasAgendaOnDate(DateTime date) {
    return _agendas.any((agenda) =>
        agenda.date.year == date.year &&
        agenda.date.month == date.month &&
        agenda.date.day == date.day);
  }

  Future<void> _loadAgendas(int generation) async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (generation != _generation) return;
      // Legacy entries have no owner. Leave that store intact and unassigned.
      final data = prefs.getString(_storageKey);
      if (data != null) {
        _agendas = (json.decode(data) as List)
            .map(
                (item) => CalendarAgenda.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (_scope == 'guest' || _auth.isDemo) {
        _agendas = _generateInitialDummyAgendas();
      }
    } catch (_) {
      _statusMessage = 'Agenda lokal tidak dapat dibaca.';
    } finally {
      if (generation == _generation) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _saveToStorage() async {
    final key = _storageKey;
    final encoded = json.encode(_agendas.map((a) => a.toJson()).toList());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, encoded);
  }

  /// Add new personal agenda
  Future<void> addAgenda(CalendarAgenda agenda) async {
    final generation = _generation;
    await _ready;
    if (generation != _generation) return;
    _agendas.add(agenda);
    _agendas.sort((a, b) => a.startTime.compareTo(b.startTime));
    notifyListeners();
    await _saveToStorage();
  }

  /// Delete personal agenda by ID
  Future<void> deleteAgenda(String id) async {
    final generation = _generation;
    await _ready;
    if (generation != _generation) return;
    _agendas.removeWhere((a) => a.id == id);
    notifyListeners();
    await _saveToStorage();
  }

  /// Toggle completion state of an agenda item
  Future<void> toggleAgendaCompleted(String id) async {
    final generation = _generation;
    await _ready;
    if (generation != _generation) return;
    final index = _agendas.indexWhere((a) => a.id == id);
    if (index != -1) {
      final item = _agendas[index];
      _agendas[index] = item.copyWith(isCompleted: !item.isCompleted);
      notifyListeners();
      await _saveToStorage();
    }
  }

  /// Import agendas from Google Calendar
  Future<int> importFromGoogleCalendar() async {
    final generation = _generation;
    await _ready;
    if (generation != _generation || _importing) return 0;
    if (!_auth.isLoggedIn) {
      _statusMessage = 'Impor dibatalkan. Akun Google belum terhubung.';
      return 0;
    }
    _importing = true;
    _isLoading = true;
    notifyListeners();
    int importedCount = 0;
    try {
      if (!_auth.isDemo) {
        final googleEvents = await _auth.fetchGoogleCalendarEvents();
        if (generation != _generation) return 0;
        for (final evt in googleEvents) {
          final startDateTime = evt.start?.dateTime?.toLocal() ?? evt.start?.date;
          if (evt.id == null || startDateTime == null) continue;
          final summary = evt.summary ?? 'Agenda Google Calendar';
          final endDateTime = evt.end?.dateTime?.toLocal();

          final startTime =
              '${startDateTime.hour.toString().padLeft(2, '0')}:${startDateTime.minute.toString().padLeft(2, '0')}';
          final endTime = endDateTime != null
              ? '${endDateTime.hour.toString().padLeft(2, '0')}:${endDateTime.minute.toString().padLeft(2, '0')}'
              : null;

          final agenda = CalendarAgenda(
            id: 'gcal_${evt.id}',
            title: summary,
            date: DateTime(
                startDateTime.year, startDateTime.month, startDateTime.day),
            startTime: startTime,
            endTime: endTime,
            notes: evt.description ?? 'Disinkronkan dari Google Calendar',
            category: 'Google Calendar',
            isFromGoogle: true,
          );

          // Avoid duplicating identical ID
          if (!_agendas.any((a) => a.id == agenda.id)) {
            _agendas.add(agenda);
            importedCount++;
          }
        }
      } else {
        // 3. Fallback: Seed demo Google Calendar agendas for the demo account
        final now = DateTime.now();
        final dummyGoogleEvents = [
          CalendarAgenda(
            id: 'gcal_dummy_1_${now.millisecondsSinceEpoch}',
            title: 'Google Meet: Kuliah Umum ITBS',
            date: DateTime(now.year, now.month, now.day),
            startTime: '10:00',
            endTime: '11:30',
            notes:
                'Link Google Meet: meet.google.com/itbs-kuliah-umum (Akun: ahmad.fathoni@itbs.ac.id)',
            category: 'Google Calendar',
            isFromGoogle: true,
          ),
          CalendarAgenda(
            id: 'gcal_dummy_2_${now.millisecondsSinceEpoch}',
            title: 'Sinkronisasi Evaluasi Proyek Akhir',
            date: DateTime(now.year, now.month, now.day)
                .add(const Duration(days: 1)),
            startTime: '14:00',
            endTime: '15:30',
            notes: 'Jadwal Google Classroom & Kalender Akademik ITBS',
            category: 'Google Calendar',
            isFromGoogle: true,
          ),
          CalendarAgenda(
            id: 'gcal_dummy_3_${now.millisecondsSinceEpoch}',
            title: 'Seminar Riset Kecerdasan Buatan & Mobile',
            date: DateTime(now.year, now.month, now.day)
                .add(const Duration(days: 3)),
            startTime: '08:30',
            endTime: '10:00',
            notes: 'Undangan Calendar: Dr. Ir. Fathoni (Google Calendar)',
            category: 'Google Calendar',
            isFromGoogle: true,
          ),
        ];

        for (final item in dummyGoogleEvents) {
          if (!_agendas.any((a) =>
              a.title == item.title &&
              a.date.year == item.date.year &&
              a.date.month == item.date.month &&
              a.date.day == item.date.day)) {
            _agendas.add(item);
            importedCount++;
          }
        }
      }

      _agendas.sort((a, b) => a.startTime.compareTo(b.startTime));
      await _saveToStorage();
      if (generation != _generation) return 0;
      _statusMessage = _auth.isDemo
          ? '$importedCount agenda contoh ditambahkan ke kalender demo.'
          : '$importedCount agenda baru diimpor dari Google Calendar.';
      return importedCount;
    } catch (_) {
      if (generation == _generation) {
        _statusMessage = 'Impor gagal. Periksa koneksi dan akses kalender.';
      }
      return 0;
    } finally {
      if (generation == _generation) {
        _importing = false;
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Generates initial dummy agenda items for dummy account
  List<CalendarAgenda> _generateInitialDummyAgendas() {
    final now = DateTime.now();

    return [
      CalendarAgenda(
        id: 'dummy_1',
        title: 'Kajian Bulanan ITBS: Fiqih Ibadah Praktis',
        date: DateTime(now.year, now.month, now.day),
        startTime: '09:00',
        endTime: '11:00',
        notes:
            'Aula Utama ITBS bersama Ustadz Dr. H. Abdurrahman (Akun: ahmad.fathoni@itbs.ac.id)',
        category: 'Kajian',
      ),
      CalendarAgenda(
        id: 'dummy_2',
        title: 'Tadarus & Setoran Hafalan Al-Qur\'an',
        date: DateTime(now.year, now.month, now.day),
        startTime: '16:00',
        endTime: '17:15',
        notes: 'Musholla Baitul Ilmi ITBS lantai 2',
        category: 'Ibadah',
      ),
      CalendarAgenda(
        id: 'dummy_3',
        title: 'Puasa Sunnah Ayyamul Bidh',
        date:
            DateTime(now.year, now.month, now.day).add(const Duration(days: 1)),
        startTime: '04:00',
        endTime: '04:30',
        notes:
            'Sahur bersama dan berniat puasa sunnah pertengahan bulan hijriah',
        category: 'Ibadah',
      ),
      CalendarAgenda(
        id: 'dummy_4',
        title: 'Rapat Panitia Peringatan Maulid Nabi',
        date:
            DateTime(now.year, now.month, now.day).add(const Duration(days: 1)),
        startTime: '13:30',
        endTime: '15:00',
        notes: 'Ruang Sidang Lt. 2 - Pembahasan rundown acara dan konsumsi',
        category: 'Pribadi',
      ),
      CalendarAgenda(
        id: 'dummy_5',
        title: 'Persiapan Sholat Jumat & Infaq Berkah ITBS',
        date:
            DateTime(now.year, now.month, now.day).add(const Duration(days: 2)),
        startTime: '11:30',
        endTime: '12:45',
        notes:
            'Masjid Agung ITBS - Datang lebih awal untuk mendengarkan khutbah',
        category: 'Ibadah',
      ),
      CalendarAgenda(
        id: 'dummy_6',
        title: 'Bimbingan Studi Kasus Mobile Computing',
        date:
            DateTime(now.year, now.month, now.day).add(const Duration(days: 3)),
        startTime: '10:00',
        endTime: '11:45',
        notes: 'Lab Komputer ITBS bersama Dosen Pembimbing',
        category: 'Akademik',
      ),
    ];
  }
}
