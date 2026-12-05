import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:counter_project/main.dart';
import 'package:counter_project/features/auth/providers/auth_provider.dart';
import 'package:counter_project/features/settings/providers/settings_provider.dart';
import 'package:counter_project/screens/main_navigation_screen.dart';
import 'package:counter_project/features/splash/screens/splash_screen.dart';
import 'package:counter_project/features/counter/screens/counter_screen.dart';
import 'package:counter_project/features/calendar/screens/calendar_screen.dart';
import 'package:counter_project/features/compass/screens/qibla_screen.dart';
import 'package:counter_project/pages/doa_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/google_sign_in'),
      (MethodCall methodCall) async => null,
    );
  });

  testWidgets('Verifikasi Splash Screen 3 Detik dan Transisi ke Navigasi Utama', (WidgetTester tester) async {
    // 1. Jalankan aplikasi dengan SplashScreen
    await tester.pumpWidget(const MyApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Jadwal Sholat & Tasbih'), findsOneWidget);

    // 2. Majukan waktu 3000ms untuk menyelesaikan timer splash loading
    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump(const Duration(milliseconds: 500));

    // 3. Verifikasi transisi ke MainNavigationScreen
    expect(find.byType(MainNavigationScreen), findsOneWidget);

    // 4. Verifikasi 5 tab di BottomNavigationBar dan kartu Kumpulan Doa & Dzikir
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Tasbih'), findsOneWidget);
    expect(find.text('Kalender'), findsOneWidget);
    expect(find.text('Kiblat'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Kumpulan Doa & Dzikir'), findsOneWidget);
  });

  testWidgets('Verifikasi Fitur Counter Tasbih (Increment, Decrement, Reset Langsung Tanpa Dialog)', (WidgetTester tester) async {
    // Buka langsung MainNavigationScreen
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    // Pindah ke Tab 2 (Tasbih)
    await tester.tap(find.text('Tasbih'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(CounterScreen), findsOneWidget);
    expect(find.text('Hitungan Tasbih / Dzikir'), findsOneWidget);

    // Hitungan awal adalah 0
    expect(find.text('0'), findsWidgets);

    // Tap tombol tambah (+1) dua kali
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    expect(find.text('2'), findsWidgets);

    // Tap tombol kurang (-1)
    await tester.tap(find.byIcon(Icons.remove).first);
    await tester.pump();
    expect(find.text('1'), findsWidgets);

    // Tap tombol reset langsung: harus langsung kembali ke 0 tanpa dialog konfirmasi
    await tester.tap(find.byIcon(Icons.refresh).first);
    await tester.pump();

    // Pastikan tidak ada dialog konfirmasi yang muncul
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Reset Hitungan?'), findsNothing);

    // Nilai counter langsung tereset menjadi 0
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('Verifikasi Tab Kalender (Masehi & Hijriah, Dummy Agenda, Import Google Cal)', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    // Pindah ke Tab 3 (Kalender)
    await tester.tap(find.text('Kalender'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(CalendarScreen), findsOneWidget);
    expect(find.text('AHAD'), findsOneWidget);
    expect(find.text('JUMAT'), findsOneWidget);

    // Verifikasi bagian Agenda Pribadi & Kegiatan
    expect(find.text('Agenda Pribadi & Kegiatan'), findsOneWidget);
    expect(find.text('Import Google Cal'), findsOneWidget);
    expect(find.text('Tambah Agenda'), findsOneWidget);

    // Verifikasi keberadaan dummy agenda untuk akun demo (scroll ke bawah jika perlu)
    await tester.ensureVisible(find.text('Kajian Bulanan ITBS: Fiqih Ibadah Praktis'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Kajian Bulanan ITBS: Fiqih Ibadah Praktis'), findsOneWidget);

    // Tap tombol Import Google Cal (pastikan terlihat di layar)
    await tester.ensureVisible(find.text('Import Google Cal'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Import Google Cal'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Pastikan muncul feedback SnackBar import
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('Verifikasi Tambah Agenda Pribadi Melalui Bottom Sheet', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    // Pindah ke Tab Kalender
    await tester.tap(find.text('Kalender'));
    await tester.pump(const Duration(milliseconds: 500));

    // Tap tombol FAB Tambah Agenda
    await tester.tap(find.text('Tambah Agenda'));
    await tester.pump(const Duration(milliseconds: 500));

    // Verifikasi BottomSheet muncul
    expect(find.text('Tambah Agenda Pribadi'), findsOneWidget);
    expect(find.text('Simpan Agenda'), findsOneWidget);

    // Ketik judul agenda
    await tester.enterText(
      find.widgetWithText(TextField, 'Judul Agenda / Kegiatan *'),
      'Rapat Divisi ITBS Sukses',
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Tap tombol Simpan Agenda (pastikan terlihat di layar)
    await tester.ensureVisible(find.text('Simpan Agenda'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Simpan Agenda'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    // Bottom sheet tertutup tanpa error
    expect(find.text('Tambah Agenda Pribadi'), findsNothing);

    // Agenda baru muncul di daftar kegiatan
    expect(find.text('Rapat Divisi ITBS Sukses'), findsOneWidget);
  });

  testWidgets('Verifikasi Tab Kompas Kiblat', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    // Pindah ke Tab 4 (Kiblat)
    await tester.tap(find.text('Kiblat'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(QiblaScreen), findsOneWidget);
    expect(find.text('Derajat Sudut Kiblat dari Utara'), findsOneWidget);
    expect(find.text('Arahkan Kiblat dengan Kamera'), findsOneWidget);
  });

  testWidgets('Verifikasi login demo User dan Admin melalui Profil', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    // Pindah ke Tab 5 (Profil)
    await tester.tap(find.text('Profil'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Masuk ke Akunmu'), findsOneWidget);
    expect(find.text('Tampilan'), findsOneWidget);
    expect(find.text('Bahasa'), findsOneWidget);
    expect(find.text('Efek Getar (Vibration)'), findsOneWidget);
    expect(find.text('Mode Pengguna: User / Admin'), findsNothing);

    // Tap tombol Login untuk memunculkan Modal Bottom Sheet Form Login
    await tester.tap(find.text('Login'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Pastikan form bottom sheet login muncul dengan input email & password
    expect(find.text('Form Login Akun'), findsOneWidget);
    expect(find.text('Alamat Email *'), findsOneWidget);
    expect(find.text('Kata Sandi (Password) *'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    final userAutofill = find.widgetWithText(ListTile, 'User');
    final adminAutofill = find.widgetWithText(ListTile, 'Admin');
    expect(userAutofill, findsOneWidget);
    expect(adminAutofill, findsOneWidget);

    final userFillButton = find.descendant(of: userAutofill, matching: find.text('Isi Otomatis'));
    await tester.ensureVisible(userFillButton);
    await tester.tap(userFillButton);
    await tester.pump();
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Mahasiswa ITBS'), findsOneWidget);
    expect(find.text('Sinkronkan ke Google Calendar'), findsNothing);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pump();
    expect(find.text('Masuk ke Akunmu'), findsOneWidget);
    await tester.tap(find.text('Login'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final adminFillButton = find.descendant(of: adminAutofill, matching: find.text('Isi Otomatis'));
    await tester.ensureVisible(adminFillButton);
    await tester.tap(adminFillButton);
    await tester.pump();
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Ahmad Fathoni'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pump();
    expect(find.text('Masuk ke Akunmu'), findsOneWidget);
    // Scroll ke bawah untuk memverifikasi toggle Notifikasi Status Bar Waktu Sholat
    await tester.scrollUntilVisible(
      find.text('Notifikasi Status Bar Waktu Sholat'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Notifikasi Status Bar Waktu Sholat'), findsOneWidget);
  });

  testWidgets('Verifikasi Pertemuan 8: Halaman ListView Dinamis Doa & Dzikir (Role User & Admin)', (WidgetTester tester) async {
    final auth = AuthProvider();
    addTearDown(auth.dispose);
    SharedPreferences.setMockInitialValues({'settings_user_role': 1});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
          ChangeNotifierProvider.value(value: auth),
        ],
        child: const MaterialApp(home: DoaPage()),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Verifikasi judul halaman, data awal, dan hak akses default Role User
    expect(find.textContaining('Kumpulan Doa & Dzikir'), findsOneWidget);
    expect(find.text('Doa Sebelum Tidur'), findsOneWidget);
    expect(find.text('Doa Sebelum Makan'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);

    // 2. Uji filter pencarian
    await tester.enterText(find.byType(TextField).first, 'Makan');
    await tester.pumpAndSettle();
    expect(find.text('Doa Sebelum Makan'), findsOneWidget);
    expect(find.text('Doa Sesudah Makan'), findsOneWidget);
    expect(find.text('Doa Sebelum Tidur'), findsNothing);

    // 3. Uji Empty State saat pencarian tidak cocok
    await tester.enterText(find.byType(TextField).first, 'xyzTidakAda');
    await tester.pumpAndSettle();
    expect(find.text('Doa tidak ditemukan'), findsOneWidget);

    // Reset pencarian
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    expect(find.text('Doa Sebelum Tidur'), findsOneWidget);

    // 4. Uji Filter Chip Kategori 'Ibadah'
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ibadah'));
    await tester.pumpAndSettle();
    expect(find.text('Doa Masuk Masjid'), findsOneWidget);
    expect(find.text('Doa Sebelum Tidur'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
    await tester.pumpAndSettle();

    // 5. Uji toggle favorit di Role User
    final favButton = find.byIcon(Icons.favorite).first;
    await tester.tap(favButton);
    await tester.pumpAndSettle();

    expect(find.text('Tamu'), findsOneWidget);
    expect(auth.signInWithDemoAccount('mahasiswa@itbs.ac.id', '123456'), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('User'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    await auth.signOut();
    expect(auth.signInWithDemoAccount('ahmad.fathoni@itbs.ac.id', 'wrong'), isFalse);
    expect(auth.signInWithDemoAccount('ahmad.fathoni@itbs.ac.id', '123456'), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Mode Admin Aktif — Kelola Master Doa'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsWidgets);
    expect(find.byIcon(Icons.delete_outline), findsWidgets);

    // 7. Uji tambah doa baru lewat Dialog Form Admin
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Doa Baru'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Nama Doa *'), 'Doa Belajar');
    await tester.enterText(find.widgetWithText(TextFormField, 'Teks Arab *'), 'رَبِّ زِدْنِي عِلْمًا');
    await tester.enterText(find.widgetWithText(TextFormField, 'Arti / Terjemahan *'), 'Ya Tuhanku tambahkanlah ilmu kepadaku.');
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Doa Belajar'), findsOneWidget);

    // 8. Uji hapus item doa oleh Admin + SnackBar
    final deleteButton = find.byIcon(Icons.delete_outline).first;
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsWidgets);
    expect(find.text('Doa Belajar'), findsNothing);

    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text('Tamu'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });
}
