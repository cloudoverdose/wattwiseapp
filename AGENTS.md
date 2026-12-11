# AGENTS — WattWise

Aplikasi Flutter (Dart) untuk audit listrik rumah tangga. Tugas UAS PBO, hasil akhir prototype untuk demo. Dua bahasa (English default, Indonesia), mode terang dan gelap.

## Baca dulu, urut

1. `PLAN.md`: slice yang berstatus **Sedang**. Hanya itu yang dikerjakan.
2. `ARCHITECTURE.md`: class, lapisan, struktur folder, tabel SQLite.
3. `PRD.md`: aturan bisnis, angka, teks error, nilai awal.
4. `DESIGN.md`: hanya untuk slice UI (S6).

## Aturan

1. Kerjakan satu slice. Jangan mulai slice berikutnya.
2. Folder `lib/models`, `lib/exceptions`, `lib/services`, `lib/l10n` **dilarang** meng-import `package:flutter`, `sqflite`, atau `dart:io`.
3. Service hanya bergantung pada kelas abstrak repository, dirakit di `AppContainer`. Tidak ada `Sqlite...Repository()` di dalam service.
4. Tidak ada rumus atau angka (tarif, ambang boros, batas jam, blok progresif, panjang kata sandi) di UI atau di dalam logika. Semua angka ada di `core/defaults.dart`.
5. Semua teks yang tampil lewat `AppStrings`, ditulis di English dan Indonesia sekaligus.
6. Warna, jarak, radius, dan font hanya di `ui/theme.dart`. Layar memakai `Theme.of(context)`.
7. Satu class per file. Alasannya: `_` di Dart privat per file.
8. Tidak menambah package di luar daftar `ARCHITECTURE.md` bagian 6. Versi ditulis persis, tanpa `^`.
9. `PRD.md`, `DESIGN.md`, `ARCHITECTURE.md` tidak diubah. Kalau ada konflik atau bagian yang tidak jelas, berhenti dan tulis di `PLAN.md` bagian **Pertanyaan terbuka**.
10. Jangan mengarang angka atau teks. Kalau tidak ada di dokumen, tanya.
11. Tes desimal pakai `closeTo`. Rupiah pakai toleransi 1.
12. Gambar hanya lewat `Image.asset` dari `assets/images/`, dicatat di `assets/images/CREDITS.md`. Tidak ada teks di atas gambar.
13. Jangan menyalin HTML atau CSS dari Stitch. Stitch hanya referensi visual.

## Perintah

```
flutter pub get
flutter analyze
flutter test
flutter run -d windows
```

Cek lapisan, hasilnya harus kosong:

```
# macOS atau Linux
grep -rE "package:flutter|sqflite|dart:io" lib/models lib/exceptions lib/services lib/l10n

# Windows PowerShell
Get-ChildItem lib/models,lib/exceptions,lib/services,lib/l10n -Recurse -Filter *.dart | Select-String -Pattern "package:flutter|sqflite|dart:io"
```

## Cara kerja per slice

1. Baca slice di `PLAN.md`, ubah statusnya ke **Sedang**.
2. Tulis tes bersama kodenya.
3. Jalankan `flutter analyze`, `flutter test`, dan cek lapisan.
4. Isi **Catatan validasi** di `PLAN.md`: hasil tiap perintah dan apa yang belum jalan.
5. Ubah status ke **Menunggu cek**. Agen tidak pernah menulis **Selesai**. Hanya pengguna yang menulisnya setelah cek manual.
6. Commit satu per slice, contoh `S1: models, exceptions, l10n`.
7. Berhenti dan tunggu.

## Gaya kode

- Dart null safety. Nama class, method, dan variabel dalam bahasa Inggris. Nama file `snake_case`.
- `final` sebagai default. Tanpa `print` yang tertinggal.
- Komentar singkat, hanya untuk alasan yang tidak jelas dari kode.
- Exception membawa `ErrorCode`, bukan kalimat.
