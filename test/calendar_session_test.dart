import 'package:counter_project/features/auth/models/demo_account.dart';
import 'package:counter_project/features/auth/providers/auth_provider.dart';
import 'package:counter_project/features/calendar/models/calendar_agenda.dart';
import 'package:counter_project/features/calendar/providers/calendar_provider.dart';
import 'package:counter_project/features/prayer_times/models/prayer_time.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'agenda is visible only to its account and stays deleted after switching accounts',
      () async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthProvider();
    final calendar = CalendarProvider(auth);
    addTearDown(() {
      calendar.dispose();
      auth.dispose();
    });
    const account = DemoAccount.user;
    auth.signInWithDemoAccount(account.email, DemoAccount.password);
    final agenda = CalendarAgenda(
        id: 'private',
        title: 'Agenda pribadi',
        date: DateTime(2026, 12, 5),
        startTime: '09:00');
    await calendar.addAgenda(agenda);
    await auth.signOut();
    expect(calendar.agendas.where((a) => a.id == agenda.id), isEmpty);
    auth.signInWithDemoAccount(DemoAccount.admin.email, DemoAccount.password);
    await calendar.importFromGoogleCalendar();
    expect(calendar.agendas.where((a) => a.id == agenda.id), isEmpty);
    await auth.signOut();
    auth.signInWithDemoAccount(account.email, DemoAccount.password);
    await Future<void>.delayed(Duration.zero);
    expect(calendar.agendas.where((a) => a.id == agenda.id), hasLength(1));
    for (final item in calendar.agendas) {
      await calendar.deleteAgenda(item.id);
    }
    await auth.signOut();
    auth.signInWithDemoAccount(account.email, DemoAccount.password);
    await Future<void>.delayed(Duration.zero);
    expect(calendar.agendas, isEmpty);
  });

  test('Denpasar prayer and export use the local date and WITA', () {
    final times = PrayerTime.fromJson({
      'tanggal': '05/12/2026',
      'date': '2026-12-05',
      'imsak': '04:18',
      'subuh': '04:28',
      'terbit': '05:48',
      'dhuha': '06:17',
      'dzuhur': '12:13',
      'ashar': '15:38',
      'maghrib': '18:31',
      'isya': '19:47',
    }, 'BALI');
    expect(times.zoneLabel, 'WITA');
    expect(times.utcTime(times.subuh), DateTime.utc(2026, 12, 4, 20, 28));
    expect(times.nextPrayer(DateTime.utc(2026, 12, 4, 20, 25))?.remaining,
        const Duration(minutes: 3));
    expect(times.nextPrayer(DateTime.utc(2026, 12, 5, 21)), isNull);
  });
}
