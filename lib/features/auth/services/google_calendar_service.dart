import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as cal;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import '../../prayer_times/models/prayer_time.dart';

class GoogleCalendarService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      cal.CalendarApi.calendarEventsScope,
    ],
  );

  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;

  Future<GoogleSignInAccount?> signIn() async {
    try {
      return await _googleSignIn.signIn();
    } catch (e) {
      // Return null on cancellation or configuration missing
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  /// Fetches events from primary Google Calendar
  Future<List<cal.Event>> fetchCalendarEvents({
    DateTime? timeMin,
    DateTime? timeMax,
  }) async {
    final client = await _googleSignIn.authenticatedClient();
    if (client == null) throw StateError('Akun Google belum terhubung.');
    try {
      final api = cal.CalendarApi(client);
      final start =
          (timeMin ?? DateTime.now().subtract(const Duration(days: 30)))
              .toUtc();
      final end =
          (timeMax ?? DateTime.now().add(const Duration(days: 60))).toUtc();
      final events = <cal.Event>[];
      String? page;
      do {
        final result = await api.events.list('primary',
            timeMin: start,
            timeMax: end,
            pageToken: page,
            singleEvents: true,
            orderBy: 'startTime');
        events.addAll(result.items ?? []);
        page = result.nextPageToken;
      } while (page != null);
      return events;
    } finally {
      client.close();
    }
  }

  /// Syncs prayer times for today into Google Calendar
  Future<bool> syncPrayerTimesToCalendar({
    required String cityName,
    required PrayerTime prayerTime,
    required DateTime date,
  }) async {
    try {
      final authClient = await _googleSignIn.authenticatedClient();
      if (authClient == null) {
        return false;
      }

      final calendarApi = cal.CalendarApi(authClient);

      // Create events for the 5 main prayers
      final prayers = [
        {'name': 'Subuh', 'time': prayerTime.subuh},
        {'name': 'Dzuhur', 'time': prayerTime.dzuhur},
        {'name': 'Ashar', 'time': prayerTime.ashar},
        {'name': 'Maghrib', 'time': prayerTime.maghrib},
        {'name': 'Isya', 'time': prayerTime.isya},
      ];

      try {
        for (final prayer in prayers) {
          final startDateTime = prayerTime.utcTime(prayer['time']!);
          final endDateTime = startDateTime.add(const Duration(minutes: 30));

          final event = cal.Event(
            id: utf8
                .encode(
                    'itbs/${date.year}/${date.month}/${date.day}/$cityName/${prayer['name']}')
                .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
                .join(),
            summary: '🕌 Sholat ${prayer['name']} - $cityName',
            description:
                'Waktu Sholat ${prayer['name']} di $cityName (${prayerTime.tanggal}). Disinkronkan otomatis dari aplikasi Jadwal Sholat & Tasbih.',
            start: cal.EventDateTime(
              dateTime: startDateTime.toUtc(),
              timeZone: 'UTC',
            ),
            end: cal.EventDateTime(
              dateTime: endDateTime.toUtc(),
              timeZone: 'UTC',
            ),
            reminders: cal.EventReminders(
              useDefault: false,
              overrides: [
                cal.EventReminder(method: 'popup', minutes: 10),
              ],
            ),
          );

          try {
            await calendarApi.events.insert(event, 'primary');
          } on cal.DetailedApiRequestError catch (error) {
            if (error.status != 409) rethrow;
          }
        }

        return true;
      } finally {
        authClient.close();
      }
    } catch (e) {
      return false;
    }
  }
}
