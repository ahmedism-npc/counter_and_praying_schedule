# 🕌 Jadwal Sholat, Tasbih Digital & Ibadah Terpadu

> **Aplikasi Mobile Flutter** — Tugas Studi Kasus Pemrograman Mobile ITBS.  
> Aplikasi komprehensif pendukung ibadah muslim modern yang menggabungkan **Jadwal Sholat Harian Akurat (GPS/Manual)**, **Counter Tasbih Digital**, **Kalender Hijriah & Masehi**, **Manajemen Agenda Pribadi & Integrasi Google Calendar**, **Kompas Arah Kiblat Interaktif**, serta **Preferensi Pengguna (Tema Mode Gelap/Terang, Multi-Bahasa, dan Haptic Vibration)**.

---

## 📱 Tangkapan Layar Aplikasi (Screenshots)

| 💫 Animated Splash Screen | 🕌 Dashboard Jadwal Shalat | ⚙️ Pengaturan & Akun Login |
| :---: | :---: | :---: |
| <img src="assets/screenshots/splash_screen.png" width="240" alt="Animated Splash Screen" /> | <img src="assets/screenshots/dashboard_jadwal.png" width="240" alt="Dashboard Jadwal Sholat" /> | <img src="assets/screenshots/login_pengaturan.png" width="240" alt="Pengaturan dan Akun Login" /> |
| *Loading screen beranimasi (3 detik) dengan logo resmi dan progress sinkronisasi kalender & kiblat.* | *Beranda utama dengan hitung mundur shalat real-time, status lokasi GPS, dan kartu 8 waktu sholat.* | *Profil akun login Google (demo ITBS), tombol sinkronisasi kalender, serta preferensi tema & getar.* |

---

## 🚀 Fitur-Fitur Utama Aplikasi

### 1. 💫 Animated Splash & Loading Screen (3 Detik)
- **Branding Islami**: Menampilkan logo kubah masjid resmi beranimasi (*scale & fade*) dengan perpaduan gradasi warna *Royal Emerald* dan aksen emas.
- **Loading Inisialisasi**: Berfungsi sebagai layar pembuka interaktif yang memuat preferensi pengguna (*theme mode*, bahasa, getar) sekaligus menyinkronkan data falakiyah sebelum masuk ke layar utama.

### 2. 🕌 Tab 1: Dashboard Jadwal Shalat (Beranda Utama)
- **Hero Card Countdown**: Gradasi hijau zamrud mewah yang menampilkan nama lokasi aktif (misal: *Kota Jakarta*), waktu sholat berikutnya (*Subuh 04:10 WIB*), serta waktu hitung mundur (*countdown*) *real-time*.
- **Pembaruan Lokasi**: Tombol cepat *Update GPS* dan opsi pencarian kota/kabupaten di seluruh Indonesia.
- **Navigasi Tanggal Masehi & Hijriah**: Dilengkapi penanggalan harian lengkap (misal: *28 Oktober 2026 / 17 Jumada Al-Awwal 1448 H*).
- **8 Waktu Shalat Komprehensif**: Menampilkan Imsak, Subuh, Terbit, Dhuha, Zuhur, Ashar, Maghrib, dan Isya' dengan kartu sorotan aktif (*active prayer highlight*) dan tombol audio adzan/pengingat.
- **Akurasi Falakiyah**: Terhubung langsung dengan perhitungan resmi Kemenag RI / Lembaga Falakiyah NU.

### 3. 📿 Tab 2: Tasbih Digital
- **Antarmuka Elegan & Bersih**: Desain lingkaran dzikir dengan palet warna bernuansa tenang untuk kekhusyukan berdzikir.
- **Kontrol Cepat & Responsif**: Tombol Tambah (+1), Kurang (-1), dan **Reset Instan** tanpa popup konfirmasi yang mengganggu, memungkinkan pengguna mereset hitungan dzikir ke `0` dengan satu sentuhan.
- **Haptic Vibration Feedback**: Efek getar halus di setiap penekanan tombol untuk memberikan sensasi fisik tasbih nyata.

### 4. 📅 Tab 3: Kalender Hijriah & Manajemen Agenda Kegiatan
- **Kalender Ganda (Masehi & Hijriah)**: Grid kalender rapi yang menampilkan angka tanggal Masehi dan angka Arab Hijriah secara simultan.
- **Indikator Hari Ibadah**: Penanda khusus hari Jumat dan Ahad, serta notifikasi puasa sunnah (Senin & Kamis, Ayyamul Bidh) dan hari-hari besar Islam.
- **Tambah Agenda Pribadi**: Pengguna dapat menambahkan jadwal kegiatan atau ibadah pribadi lengkap dengan judul, tanggal, rentang waktu (mulai & selesai), kategori, serta catatan lokasi via *bottom sheet*.
- **Integrasi & Impor Google Calendar**: Tombol *Import Google Cal* untuk menyinkronkan agenda kegiatan dari akun Google secara langsung, lengkap dengan contoh agenda dummy untuk demonstrasi.

### 5. 🧭 Tab 4: Kompas Kiblat (Qibla Compass)
- **Kalkulasi Sudut Presisi**: Perhitungan matematis *Great-Circle Bearing* dari koordinat GPS perangkat langsung menuju Ka'bah di Makkah Al-Mukarramah.
- **Piringan Berputar Responsif**: Animasi rotasi halus yang membaca sensor magnetometer secara langsung.
- **Jarum Emas Ka'bah**: Jarum penunjuk kiblat dengan rincian derajat sudut dari arah Utara kompas.
- **Optimasi Sensor Cerdas**: Sensor kompas otomatis dijeda (*paused*) saat tab tidak aktif guna menghemat daya baterai dan penggunaan resource perangkat.

### 6. Tab Profil
- Form login menyediakan akun demo User (`mahasiswa@itbs.ac.id`) dan Admin (`ahmad.fathoni@itbs.ac.id`), keduanya dengan kata sandi demo `123456`. Admin dapat menambah, mengedit, dan menghapus doa.
- Agenda disimpan di perangkat sesuai akun aktif. Agenda versi lama tetap tersimpan secara terpisah karena tidak memiliki informasi pemilik. Untuk memuat kembali agenda Google, gunakan **Kalender → Import Google Cal** saat keluar dari akun demo, lalu masuk dengan akun Google yang memiliki agenda tersebut.
- Akun demo memakai contoh agenda lokal. Akun Google yang terhubung dapat mengimpor agenda dan mengekspor jadwal sholat.
- **Kustomisasi Preferensi Pengguna**:
  - **Tampilan**: Pilihan *Mode Gelap (Dark Mode)*, *Mode Terang (Light Mode)*, atau *Ikuti Sistem*.
  - **Bahasa**: Mendukung *Bahasa Indonesia (ID)* dan *English (EN)*.
  - **Efek Getar (Vibration)**: Sakelar aktif/nonaktif getaran haptic.
- **Pengaturan Waktu Shalat & Falakiyah**: Pilihan metode hisab Umm Al-Qura / Lembaga Falakiyah NU.

---

## Pertemuan 8 — Halaman ListView Dinamis

- Fitur dinamis: pencarian real-time (case-insensitive), filter chip (`Semua`, `Favorit Saya`, `Harian`, `Ibadah`, `Dzikir`), manajemen 2 role (`User` & `Admin`), tambah/edit data doa (khusus `Admin`), hapus item berdasarkan ID dengan konfirmasi `SnackBar`, toggle status favorit (persisten via `shared_preferences`), serta notifikasi status bar waktu sholat & agenda hari ini.
- Arsitektur modular memisahkan Model (`lib/models/doa.dart`), Data Dummy (`lib/data/dummy_doa.dart`), dan Halaman Dinamis (`lib/pages/doa_page.dart`).
- Mengatasi 4 jebakan tata letak scroll Flutter:
  1. **Solusi Jebakan #1**: Membungkus `ListView.builder` dalam `Expanded` di dalam `Column`.
  2. **Solusi Jebakan #2**: Mengatur `mainAxisSize: MainAxisSize.min` pada `Row` trailing `ListTile`.
  3. **Solusi Jebakan #3**: Memberikan `ValueKey(item.id)` dan menghapus item berdasarkan ID unik (`removeWhere`), bukan indeks terfilter.
  4. **Solusi Jebakan #4**: Menjadikan `ListView.builder` komponen gulir utama tanpa `SingleChildScrollView` luar.

![ListView Dinamis](screenshots/list.png)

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
│       └── login_pengaturan.png              # Tampilan Pengaturan & Akun Login
├── screenshots/
│   └── list.png                              # Tangkapan layar ListView Dinamis Pertemuan 8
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
│   │   ├── auth/                             # Login Google & Sinkronisasi
│   │   │   ├── providers/auth_provider.dart
│   │   │   └── services/google_calendar_service.dart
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
│   │   ├── settings/                         # Preferensi Pengguna & Tema
│   │   │   ├── providers/settings_provider.dart
│   │   │   └── screens/settings_screen.dart
│   │   └── splash/                           # Animated Splash & Loading Screen
│   │       └── screens/splash_screen.dart
│   ├── screens/
│   │   └── main_navigation_screen.dart       # Shell Navigasi Bawah 5 Tab
│   └── main.dart                             # MultiProvider & Entrypoint
├── test/
│   ├── widget_test.dart                      # Automated UI & flow tests
│   └── agenda_logic_verification.dart        # Unit test verifikasi logika agenda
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
* [`shared_preferences`](https://pub.dev/packages/shared_preferences): Penyimpanan persisten lokal (agenda, preferensi tema, bahasa, getar).

---

## 🧪 Menjalankan Pengujian Otomatis

Untuk menjalankan seluruh rangkaian pengujian widget dan logika:
```bash
flutter test
```

Rangkaian pengujian mencakup:
1. Verifikasi Animated Splash Screen 3 detik dan transisi otomatis ke halaman utama.
2. Verifikasi Counter Tasbih (tambah, kurang, dan reset langsung tanpa konfirmasi popup).
3. Verifikasi Kalender (tampilan Masehi & Hijriah, dummy agenda, impor Google Calendar, serta dialog tambah agenda).
4. Verifikasi Kompas Kiblat.
5. Verifikasi Pengaturan, Tema, dan Status Login Akun.

---

## 💻 Cara Menjalankan Aplikasi

1. Masuk ke direktori aplikasi:
   ```bash
   cd counter_project
   ```
2. Pasang dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan aplikasi di perangkat Android atau emulator:
   ```bash
   flutter run
   ```
