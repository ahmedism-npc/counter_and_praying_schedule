import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../features/calendar/providers/calendar_provider.dart';
import '../../features/prayer_times/models/prayer_time.dart';
import '../../features/prayer_times/providers/prayer_provider.dart';

class PrayerNotificationService {
  PrayerNotificationService._();

  static final PrayerNotificationService instance = PrayerNotificationService._();

  static const int _notificationId = 8801;
  static const String _channelId = 'prayer_status_bar_channel';
  static const String _channelName = 'Status Bar Waktu Sholat';
  static const String _channelDescription =
      'Menampilkan waktu sholat berikutnya dan agenda hari ini secara persisten';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  Timer? _periodicTimer;

  Future<void> initialize() async {
    if (_isInitialized) return;
    if (kIsWeb) {
      _isInitialized = true;
      return;
    }

    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _plugin.initialize(initSettings);

      const androidChannel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      );

      final androidImpl =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(androidChannel);
      _isInitialized = true;
    } catch (_) {
      // Safe fallback in test or unsupported host environments
    }
  }

  Future<bool> requestPermission() async {
    await initialize();
    if (kIsWeb) return true;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl =
            _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidImpl?.requestNotificationsPermission();
        return granted ?? true;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> startOngoingNotification({
    required PrayerProvider prayerProvider,
    required CalendarProvider calendarProvider,
  }) async {
    await initialize();
    await updateOngoingNotification(
      prayerProvider: prayerProvider,
      calendarProvider: calendarProvider,
    );

    _periodicTimer?.cancel();
    // Pembaruan berkala setiap 1 menit agar hemat baterai dan tidak dibunuh OS
    _periodicTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      updateOngoingNotification(
        prayerProvider: prayerProvider,
        calendarProvider: calendarProvider,
      );
    });
  }

  Future<void> updateOngoingNotification({
    required PrayerProvider prayerProvider,
    required CalendarProvider calendarProvider,
  }) async {
    if (kIsWeb) return;
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final cityName = prayerProvider.currentCity?.lokasi ?? 'KOTA JAKARTA';
      final summaryBody = _buildNextPrayerSummary(prayerProvider.prayerTime, cityName);
      final agendaText = _buildTodayAgendaText(calendarProvider);
      final bigText = '$summaryBody\n$agendaText';

      final androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
        playSound: false,
        enableVibration: false,
        showWhen: false,
        styleInformation: BigTextStyleInformation(
          bigText,
          contentTitle: 'Jadwal Sholat & Ibadah Terpadu',
          summaryText: cityName,
        ),
      );

      const darwinDetails = DarwinNotificationDetails(
        presentSound: false,
        presentBadge: false,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );

      await _plugin.show(
        _notificationId,
        'Jadwal Sholat & Ibadah Terpadu',
        summaryBody,
        details,
      );
    } catch (_) {
      // Safe no-op in widget test or headless environment
    }
  }

  Future<void> stopOngoingNotification() async {
    _periodicTimer?.cancel();
    _periodicTimer = null;
    if (kIsWeb) return;

    try {
      await _plugin.cancel(_notificationId);
    } catch (_) {}
  }

  String _buildNextPrayerSummary(PrayerTime? pt, String cityName) {
    if (pt == null) {
      return 'Memuat jadwal sholat • $cityName';
    }

    final now = DateTime.now();
    final prayers = [
      {'name': 'Subuh', 'time': pt.subuh},
      {'name': 'Zuhur', 'time': pt.dzuhur},
      {'name': 'Ashar', 'time': pt.ashar},
      {'name': 'Maghrib', 'time': pt.maghrib},
      {'name': 'Isya', 'time': pt.isya},
    ];

    Map<String, String>? nextPrayer;
    Duration? minDiff;

    for (final p in prayers) {
      final parts = p['time']!.split(':');
      if (parts.length < 2) continue;
      final hour = int.tryParse(parts[0]) ?? 0;
      final min = int.tryParse(parts[1]) ?? 0;

      var pDateTime = DateTime(now.year, now.month, now.day, hour, min);
      if (pDateTime.isBefore(now)) {
        pDateTime = pDateTime.add(const Duration(days: 1));
      }

      final diff = pDateTime.difference(now);
      if (minDiff == null || diff < minDiff) {
        minDiff = diff;
        nextPrayer = p;
      }
    }

    if (nextPrayer == null || minDiff == null) {
      return 'Jadwal Sholat Hari Ini • $cityName';
    }

    final hours = minDiff.inHours.toString().padLeft(2, '0');
    final minutes = (minDiff.inMinutes % 60).toString().padLeft(2, '0');
    return '${nextPrayer['name']} ${nextPrayer['time']} WIB (-$hours:$minutes) • $cityName';
  }

  String _buildTodayAgendaText(CalendarProvider calendarProvider) {
    final todayAgendas = calendarProvider.getAgendasForDate(DateTime.now());
    if (todayAgendas.isEmpty) {
      return '📅 Tidak ada agenda khusus hari ini';
    }
    final formatted = todayAgendas
        .map((a) => '${a.title} (${a.startTime})')
        .join(', ');
    return '📅 Agenda Hari Ini: $formatted';
  }
}
