// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Barang Hilang & Ditemukan';

  @override
  String get reportItem => 'Laporkan Barang';

  @override
  String get delete => 'Hapus';

  @override
  String get itemName => 'Nama Barang';

  @override
  String get description => 'Deskripsi';

  @override
  String get itemStatus => 'Status Barang';

  @override
  String get lost => 'Hilang';

  @override
  String get found => 'Ditemukan';

  @override
  String get location => 'Lokasi';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get enterItemName => 'Masukkan nama barang';

  @override
  String get enterDescription =>
      'Masukkan ciri-ciri barang & cantumkan NIM 20240801200';

  @override
  String get itemNameRequired => 'Nama barang tidak boleh kosong';

  @override
  String get descriptionRequired => 'Deskripsi tidak boleh kosong';

  @override
  String get nimRequiredInDescription =>
      'Deskripsi wajib mencantumkan NIM 20240801200';

  @override
  String get splashSubtitle =>
      'Layanan Pelaporan dan Pelacakan Barang Hilang & Ditemukan Kampus';

  @override
  String get enterSystem => 'Masuk ke Layanan Lost & Found';

  @override
  String get studentIdentity => 'Identitas Mahasiswa';

  @override
  String get studentNameLabel => 'Nama';

  @override
  String get nimLabel => 'NIM';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get evenNim => 'NIM Genap (#200)';

  @override
  String get packetLabel => 'Paket Soal';

  @override
  String get packetValue => 'Paket 3 (Set B)';

  @override
  String get navItems => 'Daftar Barang';

  @override
  String get navReport => 'Lapor';

  @override
  String get navSummary => 'Rekap & Pengaturan';

  @override
  String get getIncidentLocation => 'Ambil Titik Lokasi (GPS)';

  @override
  String get fetchingLocation => 'Mengambil titik koordinat GPS...';

  @override
  String get locationCaptured => 'Koordinat lokasi berhasil diambil';

  @override
  String get locationFallback => 'Menggunakan koordinat fallback kampus';

  @override
  String get submitReport => 'Kirim Laporan';

  @override
  String get reportAddedSuccess => 'Laporan berhasil dikirim & disimpan';

  @override
  String get reportDeletedSuccess => 'Laporan berhasil dihapus';

  @override
  String get statusUpdatedSuccess => 'Status barang diperbarui';

  @override
  String get dataSyncedSuccess =>
      'Data awal berhasil disinkronkan dari REST API';

  @override
  String get itemDetailTitle => 'Detail Barang';

  @override
  String get markAsFound => 'Tandai Ditemukan';

  @override
  String get markAsLost => 'Tandai Hilang';

  @override
  String get summaryTitle => 'Rekapitulasi & Pengaturan';

  @override
  String get totalReports => 'Total Laporan';

  @override
  String get language => 'Bahasa';

  @override
  String get english => 'Inggris (EN)';

  @override
  String get indonesian => 'Indonesia (ID)';

  @override
  String get lightMode => 'Mode Terang';

  @override
  String get studentProfile => 'Profil Mahasiswa';

  @override
  String get noItemsYet => 'Belum ada laporan barang hilang atau ditemukan.';

  @override
  String get syncFromApi => 'Reset & Sinkronisasi API';

  @override
  String get confirmDeleteTitle => 'Hapus Laporan?';

  @override
  String get confirmDeleteMessage =>
      'Apakah Anda yakin ingin menghapus laporan barang ini?';

  @override
  String get cancel => 'Batal';

  @override
  String get coordinatesLabel => 'Koordinat Lokasi Terakhir';

  @override
  String get latitude => 'Lintang (Lat)';

  @override
  String get longitude => 'Bujur (Lng)';

  @override
  String get reportId => 'ID Laporan';

  @override
  String get apiError =>
      'Terjadi kendala jaringan, perubahan disimpan secara lokal';

  @override
  String get filterAll => 'Semua';
}
