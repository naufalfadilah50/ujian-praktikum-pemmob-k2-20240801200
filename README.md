# Campus Lost & Found (`#200`) — Ujian Praktikum Pemrograman Mobile (Flutter)

## Identitas Mahasiswa
- **Nama Lengkap**: Muhammad Naufal Fadhilah
- **NIM**: `20240801200`
- **Kategori NIM**: NIM Genap (Digit terakhir `0`, format `#200`)
- **Kelas**: Kelas Kedua (Set B)
- **Paket Soal**: Paket 3 (Set B) — Barang Hilang & Ditemukan Kampus (*Campus Lost & Found*)
- **Nama Repositori GitHub**: `ujian-praktikum-pemmob-k2-20240801200`

---

## Penerapan Ketentuan NIM Genap (Set B)
| Aspek Implementasi | Ketentuan NIM Genap | Implementasi di Aplikasi |
|---|---|---|
| Identitas UI (AppBar) | Judul AppBar berakhiran ` (#[3DigitNIM])` | `Campus Lost & Found (#200)` / `Barang Hilang & Ditemukan (#200)` |
| Layout Tampilan Data | Wajib `ListView` dengan `Card` ber-border | `ListView.builder` + `Card` dengan `RoundedRectangleBorder` & `BorderSide` ungu |
| Pola Navigasi Utama | Wajib `BottomNavigationBar` + Named Routes | `BottomNavigationBar` (3 tab) dipadukan dengan `Navigator.pushNamed` (`/`, `/main`, `/report`, `/detail`) |
| Thematic Design | Tema utama bernuansa Ungu (`Colors.deepPurple` / `Colors.purple`) + switch Light/Dark Mode di AppBar | `AppTheme.lightTheme` & `AppTheme.darkTheme` + tombol toggle Light/Dark Mode di AppBar |
| Bahasa Default (i18n) | Bahasa awal saat aplikasi dibuka: Bahasa Inggris (`en`) | Default `Locale('en')` menggunakan `app_en.arb` & `app_id.arb` (`flutter gen-l10n`) |
| Data Uji Input (POST) | Wajib mencantumkan NIM pada kolom deskripsi/catatan | Kolom `Description` (`body`) tervalidasi wajib memuat `20240801200` saat POST |

---

## 5 Halaman Inti Aplikasi
1. **Splash / Onboarding (`lib/pages/splash_page.dart`)**: Menampilkan identitas mahasiswa (`Muhammad Naufal Fadhilah`, NIM `20240801200`, Paket 3 Set B) dan tombol masuk ke layanan Lost & Found.
2. **Halaman Utama Daftar Barang (`lib/pages/lost_item_list_page.dart`)**: Menampilkan daftar barang hilang/ditemukan dengan `ListView` ber-`Card` dengan border, filter status (`All`, `Lost`, `Found`), tombol ubah status cepat (`Mark as Found` / `Mark as Lost`), tombol hapus (`DELETE`), *pull-to-refresh*, serta tombol `Report Item`.
3. **Halaman Buat Laporan Barang (`lib/pages/report_item_page.dart`)**: Form input Nama Barang (`itemName`), Deskripsi Ciri-Ciri (`description` yang menyertakan NIM `20240801200`), validasi input tidak boleh kosong, serta tombol ambil titik koordinat lokasi kejadian di kampus (LBS `geolocator` dengan fallback `-6.1754, 106.8272`).
4. **Halaman Detail Barang (`lib/pages/lost_item_detail_page.dart`)**: Menampilkan detail ciri barang, status Hilang/Ditemukan, koordinat lokasi terakhir (`latitude`, `longitude`), tombol ubah status *Lost / Found*, dan tombol hapus.
5. **Halaman Rekapitulasi & Pengaturan (`lib/pages/summary_settings_page.dart`)**: Menampilkan rekap jumlah barang Total, Hilang (`isFound == false`) vs Ditemukan (`isFound == true`), pengubah bahasa `EN` / `ID`, switch Light/Dark Mode, tombol sinkronisasi ulang dari REST API, dan profil mahasiswa.

---

## Integrasi REST API & Penyimpanan Lokal JSON
- **GET (5 laporan awal)**: `https://jsonplaceholder.typicode.com/comments?_limit=5`
- **POST (laporkan barang)**: `https://jsonplaceholder.typicode.com/comments`
- **DELETE (hapus laporan berdasarkan ID)**: `https://jsonplaceholder.typicode.com/comments/{id}`
- **Local Storage JSON**: Tersimpan persisten pada file lokal `lost_items.json` menggunakan `path_provider`. Saat aplikasi dibuka, data lokal dimuat terlebih dahulu; jika masih kosong, aplikasi mengambil 5 data awal dari API GET lalu menyimpannya ke `lost_items.json`.

---

## Dokumentasi Screenshot Aplikasi

### 1. Halaman Splash / Onboarding (Default English)
![Halaman Splash](screenshots/01_splash.png)

### 2. Halaman Utama Daftar Barang — Light Mode (Bahasa Inggris)
![Halaman Utama Light Mode](screenshots/02_home_light_en.png)

### 3. Halaman Utama Daftar Barang — Dark Mode
![Halaman Utama Dark Mode](screenshots/03_home_dark.png)

### 4. Halaman Buat Laporan Barang + Koordinat LBS & NIM di Deskripsi
![Halaman Form Laporan](screenshots/04_report_form_lbs.png)

### 5. Halaman Detail Barang, Koordinat Lokasi & Ubah Status
![Halaman Detail Barang](screenshots/05_item_detail.png)

### 6. Halaman Rekapitulasi & Pengaturan — Bahasa Inggris (EN)
![Halaman Rekapitulasi EN](screenshots/06_summary_settings_en.png)

### 7. Halaman Rekapitulasi & Pengaturan — Bahasa Indonesia (ID)
![Halaman Rekapitulasi ID](screenshots/07_summary_settings_id.png)

---

## Hasil Pengujian (`flutter analyze` & `flutter test`)

### Screenshot Output Terminal `flutter test`
![Output Terminal Flutter Test](screenshots/08_flutter_test.png)

### Log Output Terminal
```text
Analyzing ujian-praktikum-pemmob-k2-20240801200...
No issues found! (ran in 9.5s)

00:00 +0: loading test/lost_item_unit_test.dart
00:00 +1: 1. Unit Test Model (LostItem.fromJson & toJson) converts /comments JSON (name & body) into LostItem with default properties
00:00 +2: 1. Unit Test Model (LostItem.fromJson & toJson) parses local JSON and serializes POST payload with NIM in description (body)
00:00 +3: 2. Unit Test Filter Status Barang (Lost vs Found) separates and counts Lost (isFound == false) vs Found (isFound == true) items
00:03 +4: 3. Widget Test Antarmuka (AppBar #200 & Interaksi Ubah Status Barang) Main page displays AppBar with (#200), ListView with Card, BottomNavigationBar, and toggles item status
00:04 +5: 3. Widget Test Antarmuka (AppBar #200 & Interaksi Ubah Status Barang) Splash screen shows NIM 20240801200 and navigates to Main screen
00:05 +6: 3. Widget Test Antarmuka (AppBar #200 & Interaksi Ubah Status Barang) Language switcher switches UI from English (default) to Indonesian
00:05 +6: All tests passed!
```

---

## Build & Rilis APK
File hasil build release tersedia pada:
- `release/app-release.apk`

Perintah build:
```bash
flutter build apk --release
```
