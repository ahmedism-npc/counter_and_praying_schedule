# 🕌 Jadwal Sholat, Tasbih Digital & Ibadah Terpadu

> Aplikasi Flutter untuk UAS Mobile Programming ITBS. Aplikasi ini menampilkan jadwal sholat, tasbih digital, kalender Masehi dan Hijriah, agenda pribadi, kompas kiblat, serta kumpulan doa dan dzikir.

---

## 📱 Tangkapan Layar Aplikasi (Screenshots)

| Splash Screen | Jadwal Shalat | Form Login Demo | Profil Admin |
| :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/splash_screen.png" width="180" alt="Layar pembuka aplikasi" /> | <img src="assets/screenshots/dashboard_jadwal.png" width="180" alt="Jadwal sholat Kota Jakarta dan hitung mundur Maghrib" /> | <img src="assets/screenshots/form_login_demo.png" width="180" alt="Form login dengan pilihan akun demo User dan Admin" /> | <img src="assets/screenshots/profil_admin.png" width="180" alt="Tab Profil dengan akun demo Admin yang sudah masuk" /> |

---

## 🚀 Fitur-Fitur Utama Aplikasi

### 1. Layar pembuka

Logo beranimasi selama sekitar tiga detik sebelum aplikasi membuka tab Jadwal. Permintaan jadwal awal berjalan di latar belakang.

### 2. Tab Jadwal

- Pilih kota atau kabupaten melalui nama lokasi di bagian atas. Di Android, **Update GPS** meminta izin lokasi dan mencocokkan koordinat perangkat dengan wilayah jadwal. Jika hasilnya ambigu atau tidak ditemukan, aplikasi mempertahankan lokasi sebelumnya dan menawarkan pilihan manual.
- Jadwal harian dari MyQuran menampilkan Imsak, Subuh, Terbit, Dhuha, Zuhur, Ashar, Maghrib, dan Isya. Tanggal tampil dalam kalender Masehi dan Hijriah. Untuk jadwal hari ini, hitung mundur menuju waktu sholat berikutnya mengikuti zona waktu kota terpilih (WIB, WITA, atau WIT).
- Jika API gagal, aplikasi menampilkan pesan **Jadwal belum tersedia**. Gunakan tombol **Perbarui Jadwal** untuk mencoba lagi.
- **Kumpulan Doa & Dzikir** dapat dibuka dari tab ini.

### 3. Tab Tasbih

Tambah atau kurangi hitungan dzikir, atau reset langsung ke nol. Getaran mengikuti preferensi di tab Profil.

### 4. Tab Kalender

- Kalender menampilkan tanggal Masehi dan Hijriah serta keterangan hari ibadah pada tanggal yang dipilih.
- Buat agenda dengan judul, tanggal, waktu mulai, dan waktu selesai opsional. Agenda dapat ditandai selesai atau dihapus.
- Agenda disimpan di perangkat secara terpisah untuk tamu dan setiap akun. Data agenda versi lama tetap tersimpan terpisah dan tidak otomatis ditampilkan karena kepemilikannya belum tercatat.
- Saat masuk dengan akun demo, **Import Google Cal** menambahkan contoh agenda lokal. Untuk mengimpor agenda Google, keluar dari akun demo, buka **Kalender → Import Google Cal**, lalu masuk dengan akun Google yang memiliki agenda tersebut.

### 5. Tab Kiblat

Sudut kiblat dihitung dari koordinat perangkat atau koordinat kota pilihan jika tersedia. Piringan kompas mengikuti arah perangkat yang memiliki sensor kompas. Pembacaan sensor berhenti saat tab tidak aktif.

### 6. Tab Profil

Tab Profil memakai ikon orang. Di **Profil → Login**, pilih **Isi Otomatis** pada akun demo yang ingin digunakan, lalu tekan **Masuk**. Akun aktif menentukan hak akses. Untuk berganti role, keluar lalu masuk dengan akun demo lain.

| Akun demo | Email | Kata sandi | Akses Doa & Dzikir |
| --- | --- | --- | --- |
| User | `mahasiswa@itbs.ac.id` | `123456` | Lihat, cari, filter, dan tandai favorit |
| Admin | `ahmad.fathoni@itbs.ac.id` | `123456` | Akses User serta tambah, edit, dan hapus doa |

- Pengguna dapat memilih tema terang, gelap, atau sistem serta mengatur getaran. Pilihan Indonesia dan Inggris berlaku pada bagian antarmuka yang sudah diterjemahkan.
- Notifikasi status bar merangkum waktu sholat berikutnya jika tersedia. Untuk agenda, notifikasi hanya menampilkan jumlah agenda hari ini.
- Jika akun Google sudah terhubung melalui tab Kalender dan jadwal sudah dimuat, gunakan **Sinkronkan ke Google Calendar** di Profil untuk mengekspor lima waktu sholat pada tanggal pilihan. Aplikasi melaporkan kegagalan sinkronisasi. Mengulang ekspor memakai ID acara yang sama untuk menghindari duplikasi.

Google Calendar memerlukan konfigurasi OAuth yang sesuai dengan build. Login demo dapat digunakan tanpa OAuth. Pilihan metode kalender Hijriah, audio adzan dari daftar jadwal, dan mode kamera kiblat masih dalam pengembangan.

---

## Pertemuan 8 — Halaman ListView Dinamis

- Daftar mendukung pencarian tanpa membedakan huruf besar dan kecil, serta filter `Semua`, `Favorit Saya`, `Harian`, `Ibadah`, dan `Dzikir`. Favorit tersimpan di perangkat. Penambahan, pengeditan, dan penghapusan doa oleh Admin berlangsung di memori aplikasi. `SnackBar` menampilkan hasil aksi.
- Arsitektur modular memisahkan Model (`lib/models/doa.dart`), Data Dummy (`lib/data/dummy_doa.dart`), dan Halaman Dinamis (`lib/pages/doa_page.dart`).
- Mengatasi 4 jebakan tata letak scroll Flutter:
  1. **Solusi Jebakan #1**: Membungkus `ListView.builder` dalam `Expanded` di dalam `Column`.
  2. **Solusi Jebakan #2**: Mengatur `mainAxisSize: MainAxisSize.min` pada `Row` trailing `ListTile`.
  3. **Solusi Jebakan #3**: Memberikan `ValueKey(item.id)` dan menghapus item berdasarkan ID unik (`removeWhere`), bukan indeks terfilter.
  4. **Solusi Jebakan #4**: Menjadikan `ListView.builder` komponen gulir utama tanpa `SingleChildScrollView` luar.

---

## 📂 Struktur Direktori Proyek

```text
counter_project/
├── assets/
│   ├── images/
│   │   └── app_logo.png                      # Logo aplikasi resmi
│   └── screenshots/                          # Tangkapan layar untuk dokumentasi
│       ├── splash_screen.png                 # Tampilan Splash Screen
│       ├── dashboard_jadwal.png              # Tampilan Dashboard Jadwal Shalat
│       ├── form_login_demo.png                # Pilihan akun demo User dan Admin
│       └── profil_admin.png                   # Profil setelah login sebagai Admin
├── lib/
│   ├── models/
│   │   └── doa.dart                          # Model data Doa & Dzikir (Pertemuan 8)
│   ├── data/
│   │   └── dummy_doa.dart                    # 12+ data dummy doa harian (Pertemuan 8)
│   ├── pages/
│   │   └── doa_page.dart                     # Halaman ListView Dinamis (Pertemuan 8)
│   ├── core/
│   │   ├── constants/
│   │   │   ├── api_constants.dart            # Endpoint API jadwal shalat
│   │   │   └── city_data.dart                # Database kota & koordinat GPS
│   │   ├── theme/
│   │   │   └── app_theme.dart                # Palet warna Royal Emerald & Gold
│   │   └── utils/
│   │       └── date_formatter.dart           # Pemformat tanggal ID/EN
│   ├── features/
│   │   ├── auth/                             # Login demo dan Google Calendar
│   │   │   ├── models/demo_account.dart
│   │   │   ├── providers/auth_provider.dart
│   │   │   ├── services/google_calendar_service.dart
│   │   │   └── widgets/login_form_bottom_sheet.dart
│   │   ├── calendar/                         # Kalender & Manajemen Agenda
│   │   │   ├── models/calendar_agenda.dart
│   │   │   ├── providers/calendar_provider.dart
│   │   │   ├── screens/calendar_screen.dart
│   │   │   └── widgets/add_agenda_bottom_sheet.dart # Form tambah agenda
│   │   ├── compass/                          # Kompas Arah Kiblat
│   │   │   └── screens/qibla_screen.dart
│   │   ├── counter/                          # Tasbih Digital (Reset Langsung)
│   │   │   ├── providers/counter_provider.dart
│   │   │   └── screens/counter_screen.dart
│   │   ├── prayer_times/                     # Jadwal Shalat & Countdown
│   │   │   ├── models/ (city.dart, prayer_time.dart)
│   │   │   ├── providers/prayer_provider.dart
│   │   │   ├── services/ (location_service.dart, prayer_service.dart)
│   │   │   └── screens/prayer_screen.dart
│   │   ├── settings/                         # Tab Profil dan preferensi pengguna
│   │   │   ├── providers/settings_provider.dart
│   │   │   └── screens/settings_screen.dart
│   │   └── splash/                           # Animated Splash & Loading Screen
│   │       └── screens/splash_screen.dart
│   ├── screens/
│   │   └── main_navigation_screen.dart       # Shell Navigasi Bawah 5 Tab
│   └── main.dart                             # MultiProvider & Entrypoint
├── test/
│   ├── agenda_logic_verification.dart        # Skrip verifikasi logika agenda
│   ├── agenda_unit_test.dart                  # Pengujian model agenda
│   ├── calendar_session_test.dart             # Pemisahan agenda dan zona waktu jadwal
│   ├── location_test.dart                     # Simulasi GPS dan pencocokan wilayah
│   └── widget_test.dart                       # Pengujian antarmuka dan alur penggunaan
└── pubspec.yaml
```

---

## 🛠️ Dependensi & Teknologi

* [`flutter`](https://flutter.dev): Kerangka kerja pengembangan antarmuka multiplatform.
* [`provider`](https://pub.dev/packages/provider): Manajemen state reaktif terpusat.
* [`geolocator`](https://pub.dev/packages/geolocator): Deteksi koordinat GPS lokasi perangkat.
* [`flutter_compass`](https://pub.dev/packages/flutter_compass): Akses sensor kompas magnetometer.
* [`hijri`](https://pub.dev/packages/hijri): Kalkulasi konversi kalender Hijriah otomatis.
* [`google_sign_in`](https://pub.dev/packages/google_sign_in): Autentikasi akun Google.
* [`googleapis`](https://pub.dev/packages/googleapis): Integrasi Google Calendar API v3.
* [`shared_preferences`](https://pub.dev/packages/shared_preferences): Penyimpanan lokal untuk agenda, favorit, dan preferensi perangkat.
* [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications): Notifikasi status bar.

---

## 🧪 Menjalankan Pengujian Otomatis

Jalankan dari direktori yang berisi `pubspec.yaml`.

```bash
flutter analyze
flutter test
```

Pengujian mencakup layar pembuka, navigasi, tasbih, tampilan kiblat, agenda, login demo, dan hak akses Doa & Dzikir. Test regresi juga memeriksa pemisahan agenda antar akun, zona waktu jadwal, respons API yang gagal, serta pencocokan wilayah dan penolakan izin GPS dengan data simulasi. Pengujian Google Sign-In menggunakan respons tiruan. Gunakan perangkat Android untuk memeriksa GPS fisik dan build dengan konfigurasi OAuth untuk memeriksa koneksi Google langsung.

Skrip verifikasi agenda tambahan dapat dijalankan terpisah.

```bash
dart --enable-asserts test/agenda_logic_verification.dart
```

---

## 💻 Cara Menjalankan Aplikasi

Siapkan Flutter SDK dan Android SDK, lalu hubungkan ponsel Android atau jalankan emulator. Jalankan perintah berikut dari direktori yang berisi `pubspec.yaml`.

```bash
flutter doctor
flutter pub get
flutter devices
flutter run
```

Untuk mencoba lokasi perangkat, aktifkan lokasi dan pilih **Jadwal → Update GPS**, lalu beri izin lokasi saat diminta. Jadwal dari MyQuran memerlukan koneksi internet.

Untuk membuat APK debug, jalankan `flutter build apk --debug`. Hasilnya tersimpan di `build/app/outputs/flutter-apk/app-debug.apk`.
