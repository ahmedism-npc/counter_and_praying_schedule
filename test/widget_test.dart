import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:counter_project/main.dart';
import 'package:counter_project/screens/main_navigation_screen.dart';
import 'package:counter_project/features/splash/screens/splash_screen.dart';
import 'package:counter_project/features/counter/screens/counter_screen.dart';
import 'package:counter_project/features/calendar/screens/calendar_screen.dart';
import 'package:counter_project/features/compass/screens/qibla_screen.dart';
import 'package:counter_project/pages/doa_page.dart';

void main() {
  testWidgets('Verifikasi Splash Screen 3 Detik dan Transisi ke Navigasi Utama', (WidgetTester tester) async {
    // 1. Jalankan aplikasi dengan SplashScreen
    await tester.pumpWidget(const MyApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Jadwal Sholat & Tasbih'), findsOneWidget);

    // 2. Majukan waktu 3000ms untuk menyelesaikan timer splash loading
    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pumpAndSettle();

    // 3. Verifikasi transisi ke MainNavigationScreen
    expect(find.byType(MainNavigationScreen), findsOneWidget);

    // 4. Verifikasi 5 tab di BottomNavigationBar
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Tasbih'), findsOneWidget);
    expect(find.text('Kalender'), findsOneWidget);
    expect(find.text('Kiblat'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
  });

  testWidgets('Verifikasi Fitur Counter Tasbih (Increment, Decrement, Reset Langsung Tanpa Dialog)', (WidgetTester tester) async {
    // Buka langsung MainNavigationScreen
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pumpAndSettle();

    // Pindah ke Tab 2 (Tasbih)
    await tester.tap(find.text('Tasbih'));
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();

    // Pindah ke Tab 3 (Kalender)
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();

    expect(find.byType(CalendarScreen), findsOneWidget);
    expect(find.text('AHAD'), findsOneWidget);
    expect(find.text('JUMAT'), findsOneWidget);

    // Verifikasi bagian Agenda Pribadi & Kegiatan
    expect(find.text('Agenda Pribadi & Kegiatan'), findsOneWidget);
    expect(find.text('Import Google Cal'), findsOneWidget);
    expect(find.text('Tambah Agenda'), findsOneWidget);

    // Verifikasi keberadaan dummy agenda untuk akun demo
    expect(find.text('Kajian Bulanan ITBS: Fiqih Ibadah Praktis'), findsOneWidget);

    // Tap tombol Import Google Cal
    await tester.tap(find.text('Import Google Cal'));
    await tester.pumpAndSettle();

    // Pastikan muncul feedback SnackBar import
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('Verifikasi Tambah Agenda Pribadi Melalui Bottom Sheet', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pumpAndSettle();

    // Pindah ke Tab Kalender
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();

    // Tap tombol FAB Tambah Agenda
    await tester.tap(find.text('Tambah Agenda'));
    await tester.pumpAndSettle();

    // Verifikasi BottomSheet muncul
    expect(find.text('Tambah Agenda Pribadi'), findsOneWidget);
    expect(find.text('Simpan Agenda'), findsOneWidget);

    // Ketik judul agenda
    await tester.enterText(
      find.byType(TextField).first,
      'Rapat Divisi ITBS Sukses',
    );
    await tester.pumpAndSettle();

    // Tap tombol Simpan Agenda
    await tester.tap(find.text('Simpan Agenda'));
    await tester.pumpAndSettle();

    // Bottom sheet tertutup tanpa error
    expect(find.text('Tambah Agenda Pribadi'), findsNothing);

    // Agenda baru muncul di daftar kegiatan
    expect(find.text('Rapat Divisi ITBS Sukses'), findsOneWidget);
  });

  testWidgets('Verifikasi Tab Kompas Kiblat', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pumpAndSettle();

    // Pindah ke Tab 4 (Kiblat)
    await tester.tap(find.text('Kiblat'));
    await tester.pumpAndSettle();

    expect(find.byType(QiblaScreen), findsOneWidget);
    expect(find.text('Derajat Sudut Kiblat dari Utara'), findsOneWidget);
    expect(find.text('Arahkan Kiblat dengan Kamera'), findsOneWidget);
  });

  testWidgets('Verifikasi Tab Pengaturan & Status Login Google via Form Login', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialHome: MainNavigationScreen()));
    await tester.pumpAndSettle();

    // Pindah ke Tab 5 (Pengaturan)
    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akunmu'), findsOneWidget);
    expect(find.text('Tampilan'), findsOneWidget);
    expect(find.text('Bahasa'), findsOneWidget);
    expect(find.text('Efek Getar (Vibration)'), findsOneWidget);

    // Tap tombol Login untuk memunculkan Modal Bottom Sheet Form Login
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Pastikan form bottom sheet login muncul dengan input email & password
    expect(find.text('Form Login Akun'), findsOneWidget);
    expect(find.text('Alamat Email *'), findsOneWidget);
    expect(find.text('Kata Sandi (Password) *'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    // Uji coba tombol "Isi Otomatis" kredensial demo
    await tester.tap(find.text('Isi Otomatis'));
    await tester.pumpAndSettle();

    // Tap tombol Masuk
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Verifikasi profil pengguna sekarang terhubung dan menampilkan tombol Sinkronkan
    expect(find.text('Ahmad Fathoni (Demo Google User)'), findsOneWidget);
    expect(find.text('ahmad.fathoni@itbs.ac.id'), findsOneWidget);
    expect(find.text('Sinkronkan ke Google Calendar'), findsOneWidget);

    // Verifikasi fitur Logout
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    // Kembali ke status belum login
    expect(find.text('Masuk ke Akunmu'), findsOneWidget);
  });

  testWidgets('Verifikasi Pertemuan 8: Halaman ListView Dinamis Doa & Dzikir', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DoaPage()));
    await tester.pumpAndSettle();

    // 1. Verifikasi judul halaman dan data awal
    expect(find.textContaining('Kumpulan Doa & Dzikir'), findsOneWidget);
    expect(find.text('Doa Sebelum Tidur'), findsOneWidget);
    expect(find.text('Doa Sebelum Makan'), findsOneWidget);

    // 2. Uji filter pencarian
    await tester.enterText(find.byType(TextField), 'Makan');
    await tester.pumpAndSettle();
    expect(find.text('Doa Sebelum Makan'), findsOneWidget);
    expect(find.text('Doa Sesudah Makan'), findsOneWidget);
    expect(find.text('Doa Sebelum Tidur'), findsNothing);

    // 3. Uji Empty State saat pencarian tidak cocok
    await tester.enterText(find.byType(TextField), 'xyzTidakAda');
    await tester.pumpAndSettle();
    expect(find.text('Doa tidak ditemukan'), findsOneWidget);

    // Reset pencarian
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Doa Sebelum Tidur'), findsOneWidget);

    // 4. Uji toggle favorit
    final favButton = find.byIcon(Icons.favorite).first;
    await tester.tap(favButton);
    await tester.pumpAndSettle();

    // 5. Uji tambah doa via FloatingActionButton (FAB)
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('Doa Memohon Ilmu Berkah'), findsOneWidget);

    // 6. Uji hapus item doa
    final deleteButton = find.byIcon(Icons.delete_outline).first;
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
