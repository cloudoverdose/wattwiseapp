# WattWise

WattWise adalah aplikasi desktop/mobile **Audit Energi Listrik Rumah Tangga berbasis aturan** yang dibangun dengan Dart dan Flutter sebagai prototype demo tugas UAS Pemrograman Berorientasi Objek (PBO). Aplikasi membantu pengguna melihat perkiraan konsumsi (kWh) dan biaya bulanan per perangkat, mendeteksi perangkat yang terindikasi boros, menampilkan rekomendasi serta saran jadwal penghematan, dan mencoba simulasi *What-If* tanpa mengubah data asli.

Fitur utama:
- **Masuk sebagai Member atau Guest**: Member menyimpan data ke SQLite lokal; Guest berjalan di memori sesi aplikasi saja.
- **Manajemen Perangkat**: tambah, ubah, hapus perangkat, serta muat 5 data contoh (*Load sample data*).
- **Dashboard & Metode Hitung**: ringkasan kWh dan biaya bulan ini, ubah tarif per kWh, pilih strategi biaya (*Flat rate* atau *Progressive blocks*), serta riwayat audit tersimpan terakhir (khusus Member).
- **Hasil Audit**: rincian konsumsi per perangkat, penanda perangkat boros, rekomendasi sesuai jenis perangkat, saran jadwal untuk `AC` dan `Washing Machine`, serta tombol *Save audit* (khusus Member).
- **Simulasi What-If**: ubah jam pakai/hari dan hari pakai/bulan secara interaktif untuk melihat potensi penghematan tanpa menyentuh database.
- **Dua Bahasa & Dua Tema**: English (default) dan Bahasa Indonesia, serta mode terang dan gelap mengikuti sistem atau tombol pengubah tema.

## Prasyarat

- **Flutter**: `3.50.2` (stable)
- **Dart**: `3.14.2`
- **Visual Studio** (Windows) dengan workload **Desktop development with C++** (untuk kompilasi aplikasi Windows desktop dan `sqflite_common_ffi`)

## Instalasi dan Menjalankan di Windows

1. Pastikan berada di folder root repositori (`wattwiseapp`).
2. Unduh dependensi proyek:

```powershell
flutter pub get
```

3. Jalankan aplikasi di Windows desktop:

```powershell
flutter run -d windows
```

4. (Opsional) Bangun berkas rilis Windows:

```powershell
flutter build windows
```

## Menjalankan Pengujian dan Cek Kualitas Kode

Analisis statis:

```powershell
flutter analyze
```

Seluruh unit test dan widget test:

```powershell
flutter test
```

Cek pemisahan lapisan (PowerShell — hasilnya harus kosong):

```powershell
Get-ChildItem lib/models,lib/exceptions,lib/services,lib/l10n -Recurse -Filter *.dart | Select-String -Pattern "package:flutter|package:material_ui|package:cupertino_ui|sqflite|dart:io"
```

## Cara Daftar Member dan Masuk Guest

### Daftar dan Masuk sebagai Member
1. Pada layar **Login & Register**, pilih tab **Register** (atau **Daftar**).
2. Isi **Name**, **Email**, dan **Password** (minimal 8 karakter).
3. Tekan **Create account** (**Buat akun**). Akun akan tersimpan di database SQLite lokal (`wattwise.db` di folder dukungan aplikasi) dan langsung masuk ke Dashboard.
4. Untuk kunjungan berikutnya, gunakan tab **Sign in** (**Masuk**) dengan email dan kata sandi yang sudah terdaftar. Data perangkat, pengaturan tarif per akun, dan ringkasan audit yang disimpan lewat **Save audit** tetap ada setelah aplikasi ditutup.

### Masuk sebagai Guest
1. Pada layar **Login & Register**, tekan tombol **Continue as guest** (**Lanjut sebagai Guest**).
2. Semua fitur perhitungan, deteksi boros, dan simulasi *What-If* tetap berjalan penuh menggunakan data di memori.
3. Data Guest tidak ditulis ke SQLite dan tombol **Save audit** tidak ditampilkan. Saat keluar (**Sign out**), aplikasi menampilkan konfirmasi karena seluruh data sesi Guest akan hilang.
