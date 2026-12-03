# Target Tabungan (Flutter)

Aplikasi tugas mata kuliah **Pemrograman Mobile (SI23P0704)** — No. 15 (**I Kadek Anjuna Indra Praditya / 2401010022**).

## Fitur Utama
- **Halaman Daftar Target**: Menampilkan seluruh target tabungan menggunakan `ListView.builder`, lengkap dengan `LinearProgressIndicator`, persentase terkumpul, tanda **Tercapai**, dan pesan `"Belum ada data"` saat daftar kosong.
- **Halaman Form Target**: Tambah & Ubah target tabungan memakai `Form` dan `TextFormField` dengan `validator` (wajib isi & nominal angka > 0).
- **Halaman Detail Target**: Menampilkan progres tabungan, tombol **Tambah Setoran** langsung dari halaman detail (dengan input nominal & `showDatePicker`), daftar riwayat setoran (`ListView.builder`), ubah/hapus setoran, serta ubah/hapus target.
- **Konfirmasi Hapus**: Menampilkan `AlertDialog` konfirmasi sebelum target atau setoran dihapus.
- **Persistensi Lokal**: Disimpan dalam format JSON menggunakan `shared_preferences` melalui class model terpisah (`TargetTabungan` dan `Setoran` dengan `toJson()` dan `fromJson()`).

## Struktur Folder
- `lib/main.dart` — Entry point aplikasi
- `lib/models/setoran.dart` — Model `Setoran` (`toJson` / `fromJson`)
- `lib/models/target_tabungan.dart` — Model `TargetTabungan` (`toJson` / `fromJson`)
- `lib/services/storage_service.dart` — Persistensi JSON via `shared_preferences`
- `lib/utils/formatters.dart` — Pemformat Rupiah, tanggal, persentase, dan validator form
- `lib/widgets/target_progress_section.dart` — Widget `LinearProgressIndicator` & badge `Tercapai`
- `lib/widgets/dialog_konfirmasi_hapus.dart` — Dialog konfirmasi hapus
- `lib/screens/halaman_daftar_target.dart` — Halaman 1: Daftar Target
- `lib/screens/halaman_form_target.dart` — Halaman 2: Form Tambah/Ubah Target
- `lib/screens/halaman_detail_target.dart` — Halaman 3: Detail Target & Daftar Setoran
- `test/target_tabungan_test.dart` — Unit test & widget test alur lengkap

## Cara Menjalankan (Setelah Flutter SDK Terpasang)
Karena folder `android/` dibuat oleh tooling Flutter sesuai versi SDK Anda, jalankan perintah berikut di dalam folder `target_tabungan`:

```bash
flutter create . --platforms=android
flutter pub get
flutter analyze
flutter test
flutter run
```
