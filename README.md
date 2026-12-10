# Campus Lost & Found (`#200`) — Ujian Praktikum Pemrograman Mobile (Flutter)

Aplikasi Flutter untuk melaporkan dan melacak barang hilang atau ditemukan di lingkungan kampus (**Paket 3 Set B — NIM Genap `#200`**).

---

## Identitas Mahasiswa & Mata Kuliah

| Informasi | Detail |
|---|---|
| **Universitas** | Universitas Esa Unggul |
| **Mata Kuliah** | Pemrograman Mobile (Flutter) |
| **Dosen Pembimbing** | BAYU SULISTIYANTO IPUNG SUTEJO, S.Kom., M.Kom |
| **Nama Lengkap** | Muhammad Naufal Fadhilah |
| **NIM** | `20240801200` |
| **Kategori NIM** | NIM Genap (Digit terakhir `0`, format `#200`) |
| **Kelas** | Kelas Kedua (Set B) |
| **Paket Soal** | Paket 3 (Set B) — Barang Hilang & Ditemukan Kampus (*Campus Lost & Found*) |
| **Repositori GitHub** | [naufalfadilah50/ujian-praktikum-pemmob-k2-20240801200](https://github.com/naufalfadilah50/ujian-praktikum-pemmob-k2-20240801200) |

---

## Penerapan Ketentuan NIM Genap (Set B)

| Aspek Implementasi | Ketentuan NIM Genap | Implementasi di Aplikasi |
|---|---|---|
| **Identitas UI (AppBar)** | Judul AppBar berakhiran ` (#[3DigitNIM])` | `Campus Lost & Found (#200)` / `Barang Hilang & Ditemukan (#200)` |
| **Layout Tampilan Data** | Wajib `ListView` dengan `Card` ber-border | `ListView.builder` + `Card` dengan `RoundedRectangleBorder` & `BorderSide` ungu |
| **Pola Navigasi Utama** | Wajib `BottomNavigationBar` + Named Routes | `BottomNavigationBar` (3 tab) dipadukan dengan `Navigator.pushNamed` (`/`, `/main`, `/report`, `/detail`) |
| **Thematic Design** | Tema utama bernuansa Ungu (`Colors.deepPurple` / `Colors.purple`) + switch Light/Dark Mode di AppBar | `AppTheme.lightTheme` & `AppTheme.darkTheme` + tombol toggle Light/Dark Mode di AppBar |
| **Bahasa Default (i18n)** | Bahasa awal saat aplikasi dibuka: Bahasa Inggris (`en`) | Default `Locale('en')` menggunakan `app_en.arb` & `app_id.arb` (`flutter gen-l10n`) |
| **Data Uji Input (POST)** | Wajib mencantumkan NIM pada kolom deskripsi/catatan | Kolom `Description` (`body`) tervalidasi wajib memuat `20240801200` saat POST |

---

## 5 Halaman Inti & Dokumentasi Screenshot

### 1. Halaman Splash / Onboarding (`lib/pages/splash_page.dart`)
Menampilkan identitas mahasiswa (`Muhammad Naufal Fadhilah`, NIM `20240801200`, `Even NIM (#200)`, `Packet 3 (Set B)`) dan tombol masuk ke layanan Lost & Found dengan bahasa default Bahasa Inggris.

<img src="screenshots/01_splash.png" alt="Halaman Splash / Onboarding" width="480" />

---

### 2. Halaman Utama Daftar Barang (`lib/pages/lost_item_list_page.dart`)
Menampilkan daftar barang hilang/ditemukan menggunakan `ListView` ber-`Card` dengan border ungu, filter status (`All`, `Lost`, `Found`), tombol ubah status cepat (`Mark as Found` / `Mark as Lost`), tombol hapus (`DELETE`), *pull-to-refresh*, serta tombol `Report Item` — mendukung **Light Mode** dan **Dark Mode**.

| Light Mode (Bahasa Inggris) | Dark Mode |
|---|---|
| <img src="screenshots/02_home_light_en.png" alt="Halaman Utama Light Mode" width="420" /> | <img src="screenshots/03_home_dark.png" alt="Halaman Utama Dark Mode" width="420" /> |

---

### 3. Halaman Buat Laporan Barang + LBS (`lib/pages/report_item_page.dart`)
Form input Nama Barang (`itemName`), Deskripsi Ciri-Ciri (`description` yang menyertakan NIM `20240801200`), validasi input tidak boleh kosong, serta tombol ambil titik koordinat lokasi kejadian di kampus menggunakan package `geolocator` (dengan fallback koordinat kampus `-6.1754, 106.8272`).

<img src="screenshots/04_report_form_lbs.png" alt="Halaman Buat Laporan Barang + LBS" width="480" />

---

### 4. Halaman Detail Barang (`lib/pages/lost_item_detail_page.dart`)
Menampilkan detail ciri barang, ID laporan, status Hilang/Ditemukan, koordinat lokasi terakhir (`Latitude`, `Longitude`), tombol ubah status *Lost / Found*, serta tombol hapus laporan.

<img src="screenshots/05_item_detail.png" alt="Halaman Detail Barang" width="480" />

---

### 5. Halaman Rekapitulasi & Pengaturan (`lib/pages/summary_settings_page.dart`)
Menampilkan rekap jumlah barang Total, Hilang (`isFound == false`) vs Ditemukan (`isFound == true`), pengubah bahasa **English (EN) / Indonesia (ID)**, switch Light/Dark Mode, tombol sinkronisasi ulang dari REST API, dan profil mahasiswa.

| Bahasa Inggris (EN — Default) | Bahasa Indonesia (ID) |
|---|---|
| <img src="screenshots/06_summary_settings_en.png" alt="Rekapitulasi & Pengaturan EN" width="420" /> | <img src="screenshots/07_summary_settings_id.png" alt="Rekapitulasi & Pengaturan ID" width="420" /> |

---

## Integrasi REST API & Penyimpanan Lokal JSON

| Operasi | Endpoint / Mekanisme |
|---|---|
| **GET (5 laporan awal)** | `https://jsonplaceholder.typicode.com/comments?_limit=5` |
| **POST (laporkan barang)** | `https://jsonplaceholder.typicode.com/comments` |
| **DELETE (hapus laporan)** | `https://jsonplaceholder.typicode.com/comments/{id}` |
| **Local Storage JSON** | Tersimpan persisten pada file lokal `lost_items.json` menggunakan `path_provider` (dengan fallback memori saat dijalankan di Flutter Web). Saat aplikasi dibuka, data lokal dimuat terlebih dahulu; jika kosong, 5 data awal diambil melalui API GET lalu disimpan. |

---

## Hasil Pengujian (`flutter analyze` & `flutter test`)

Seluruh 3 kelompok pengujian wajib (**Unit Test Model `LostItem.fromJson`**, **Unit Test Filter Status Barang Lost vs Found**, dan **Widget Test Antarmuka AppBar `#200` + Interaksi Ubah Status Barang**) lolos 100%:

```text
Analyzing ujian-praktikum-pemmob-k2-20240801200...
No issues found!

00:00 +0: loading test/lost_item_unit_test.dart
00:00 +1: 1. Unit Test Model (LostItem.fromJson & toJson) converts /comments JSON (name & body) into LostItem with default properties
00:00 +2: 1. Unit Test Model (LostItem.fromJson & toJson) parses local JSON and serializes POST payload with NIM in description (body)
00:00 +3: 2. Unit Test Filter Status Barang (Lost vs Found) separates and counts Lost (isFound == false) vs Found (isFound == true) items
00:03 +4: 3. Widget Test Antarmuka (AppBar #200 & Interaksi Ubah Status Barang) Main page displays AppBar with (#200), ListView with Card, BottomNavigationBar, and toggles item status
00:05 +5: 3. Widget Test Antarmuka (AppBar #200 & Interaksi Ubah Status Barang) Splash screen shows NIM 20240801200 and navigates to Main screen
00:06 +6: 3. Widget Test Antarmuka (AppBar #200 & Interaksi Ubah Status Barang) Language switcher switches UI from English (default) to Indonesian
00:07 +6: All tests passed!
```

---

## Build & Rilis APK

File hasil build APK release tersedia di repositori pada:
- [`release/app-release.apk`](release/app-release.apk)

### Cara Menjalankan & Membangun Aplikasi
```bash
# 1. Unduh dependensi & generate lokalisasi (EN/ID)
flutter pub get
flutter gen-l10n

# 2. Jalankan pengujian unit & widget test
flutter test

# 3. Jalankan aplikasi
flutter run

# 4. Build APK release
flutter build apk --release
```
