# PLAN — WattWise

Status file: **Bergerak**. Diperbarui tiap slice. Dokumen lain (`PRD.md`, `DESIGN.md`, `ARCHITECTURE.md`) stabil.
Dibuat: Kamis 10 Des 2026. UAS: **Senin 14 Des 2026**.
Versi Flutter dan Dart yang dikunci: **Flutter 3.50.2 (stable), Dart 3.14.2**

## 0. Sebelum S0

- [x] Flutter 3.50.2 terpasang dan `flutter doctor` bersih di PC utama.
- [ ] Semua anggota sudah clone repo dan `flutter run -d windows` jalan (dicek setelah S0).

## 1. Cara pakai

- Satu slice, satu sesi agen, satu commit.
- Status: **Belum** → **Sedang** → **Menunggu cek** → **Selesai**.
- Agen mengubah status sampai **Menunggu cek**. Kita yang menulis **Selesai** setelah cek manual.
- Agen mengisi **Catatan validasi** (bagian 5) di akhir tiap slice.

Prompt standar untuk agen (ganti nomor slice):

```
Baca AGENTS.md. Kerjakan slice S1 di PLAN.md. Baca bagian ARCHITECTURE.md dan PRD.md yang disebut slice itu.
Jangan mulai slice lain. Setelah selesai, isi catatan validasi, ubah status ke "Menunggu cek", lalu berhenti.
```

## 2. Urutan

Kerjakan berurutan dari S0 ke S7, tanpa target harian. UAS Senin 14 Des 2026.

Lima layar di Stitch (`DESIGN.md` bagian 10) dibuat paralel dengan S0 sampai S5 dan siap sebelum S6b.

Kalau waktu tidak cukup, bagian yang boleh dipotong, urut dari yang pertama: F6 Smart schedule, riwayat audit (Save audit), teks Indonesia versi sementara. **Waste Detector dan What-If Simulator tidak dipotong**, karena itu nilai jual di demo.

## 3. Daftar slice

| Slice | Isi | PIC | Status |
|---|---|---|---|
| S0 | Setup proyek | Nina | Selesai |
| S1 | Model, exception, l10n | Denis | Selesai |
| S2 | Hitung kWh dan biaya | Denis | Selesai |
| S3 | Database, repository, service dasar | Nina | Selesai |
| S4 | Waste Detector, audit, saran jadwal | Nadin | Selesai|
| S5 | What-If Simulator | Denis | Selesai|
| S6a | Fondasi UI: tema, state, kerangka, widget dasar | Febby | Selesai |
| S6b | Login & Register | Nina | Selesai |
| S6c | Manage Devices | Nina | Selesai |
| S6d | Audit Results | Nadin | Selesai |
| S6e | Dashboard | Nadin | Selesai |
| S6f | What-If Simulator (layar) | Denis | Selesai |
| S6g | Poles: gelap, Indonesia, lebar, skala teks | Febby | Selesai |
| S7 | Tes, rapikan, demo, laporan | Febby | Menunggu cek |

## 4. Detail slice

Setiap slice punya **Buat**, **Lolos jika** (otomatis), dan **Cek manual** (dilakukan kita). Semua slice juga harus lolos `flutter analyze`, `flutter test`, dan cek lapisan di `AGENTS.md`.

### S0. Setup proyek

- **Buat:** proyek Flutter di folder repo ini (`flutter create . --project-name wattwise --org com.wattwise --platforms=windows,android`; folder repo bernama `wattwiseapp`, nama package tetap `wattwise`), `pubspec.yaml` dengan package dari `ARCHITECTURE.md` bagian 6 (versi persis, tanpa `^`), folder sesuai bagian 2, `main.dart` yang menyalakan `sqflite_common_ffi` di desktop dan menampilkan jendela kosong. Repo git sudah ada (clone dari GitHub), jangan `git init`. Pastikan `.gitignore` standar Flutter ada dan `pubspec.lock` ikut di-commit. README dari GitHub dibiarkan, isinya dilengkapi di S7.
- **Lolos jika:** `flutter pub get`, `flutter analyze`, dan `flutter test` jalan tanpa error.
- **Cek manual:** `flutter run -d windows` membuka jendela di **semua laptop anggota**. `flutter --version` di semua laptop sama dengan versi di atas. Folder `web`, `ios`, `macos`, `linux` tidak ada.

### S1. Model, exception, l10n

- **Buat:** `core/defaults.dart`, `l10n/*`, `models/*`, `exceptions/*` (daftar file di `ARCHITECTURE.md` bagian 2). Teks untuk model dan error dulu, teks UI menyusul di S6.
- **Lolos jika:** `device_test`, `household_test`, `strings_test`.
- **Cek manual:** baca `device.dart`. Setter memvalidasi, `Refrigerator` tanpa batas jam, `recommendation(strings)` berbeda tiap jenis. `IndonesianStrings` boleh berisi teks sementara, tapi tiap method harus ada.

### S2. Hitung kWh dan biaya

- **Buat:** `cost_strategy`, `flat_rate_cost_strategy`, `block_rate_cost_strategy`, `electricity_calculator`, `sample_data`.
- **Lolos jika:** `electricity_calculator_test`: data contoh 312 kWh, sekitar Rp450.746, AC sekitar Rp312.055, progresif sekitar Rp491.198.
- **Cek manual:** angka di tes cocok dengan `PRD.md` bagian 7.6 dan 7.8.

### S3. Database, repository, service dasar

- **Buat:** `data/app_database.dart` (Singleton, `PRAGMA foreign_keys = ON`), semua `*_repository` (abstrak, SQLite, in-memory), `auth_service`, `password_hasher`, `sha256_password_hasher`, `device_service`, `settings_service`.
- **Lolos jika:** `sqlite_*_test`, `auth_service_test`, `device_service_test`, `settings_service_test`.
- **Cek manual:** tabel di `ARCHITECTURE.md` bagian 5 sama dengan yang dibuat kode. Kata sandi 7 karakter ditolak, 8 diterima. Data bertahan setelah tutup dan buka database.

### S4. Waste Detector, audit, saran jadwal

- **Buat:** `core/waste_rules.dart`, `waste_detector`, `audit_service`, `scheduler_service`, `schedule_suggestion`.
- **Lolos jika:** `waste_detector_test`, `audit_service_test`, `scheduler_service_test`.
- **Cek manual:** data contoh menghasilkan **hanya AC** boros (porsi 69%, 9 jam melewati batas 8). Kulkas 23% tidak boros. Saran jadwal hanya untuk AC dan mesin cuci.

### S5. What-If Simulator

- **Buat:** `scenario`, `what_if_result`, `what_if_simulator`.
- **Lolos jika:** `what_if_simulator_test`: skenario 1 sampai 3 di `PRD.md` 7.7 (hemat 48 kWh, 6 kWh, 2,4 kWh), data asli tidak berubah.
- **Cek manual:** skenario 1: sebelum 312,0 kWh, sesudah 264,0 kWh, hemat sekitar Rp69.346.

### S6a. Fondasi UI

- **Buat:** `app/app_container.dart`, `app/app_state.dart`, `ui/theme.dart` (light, dark, `WattColors`), `ui/app_shell.dart`, widget dasar (`app_card`, `primary_button`, `pill_tabs`, `section_header`, `empty_state`, `error_dialog`, `language_switcher`, `theme_toggle`), `main.dart` merakit semuanya.
- **Lolos jika:** `app_container_test`, `theme_contrast_test`.
- **Cek manual:** layar placeholder berganti bahasa dan mode terang/gelap. Warna cocok dengan `DESIGN.md` bagian 2.1.

### S6b. Login & Register

- **Buat:** `login_register_screen.dart`, `hero_image`, aset hero di `assets/images/` dan `CREDITS.md`. Teks layar di kedua `AppStrings` (`DESIGN.md` bagian 9).
- **Cek manual:** daftar Member, masuk, masuk Guest. Email ganda, sandi salah, sandi 7 karakter menampilkan dialog error di kedua bahasa. Hero hilang saat keyboard terbuka.

### S6c. Manage Devices

- **Buat:** `manage_devices_screen.dart`, `device_form_sheet`, `device_icon`, Load sample data.
- **Cek manual:** tambah, ubah, hapus. Watt negatif dan jam 25 ditolak dengan dialog. Load sample data memuat 5 perangkat dan meminta konfirmasi bila sudah ada data. Member: data masih ada setelah aplikasi ditutup dan dibuka lagi. Guest: data hilang.

### S6d. Audit Results

- **Buat:** `audit_results_screen.dart`, `share_bar`, `waste_badge`, kartu Smart schedule, tombol Save audit (hanya Member).
- **Cek manual:** dengan data contoh: 312,0 kWh, Rp450,746, 1 boros (AC), tips tampil, jadwal hanya AC dan mesin cuci. Guest tidak melihat Save audit. Menampilkan layar tidak menyimpan apa pun.

### S6e. Dashboard

- **Buat:** `dashboard_screen.dart`, `stat_tile`, kartu Cost settings, kartu Last saved audit, Sign out.
- **Cek manual:** ubah tarif mengubah semua angka. Ganti Cost method ke Progressive blocks mengubah biaya menjadi sekitar Rp491,198. Guest melihat konfirmasi saat Sign out. Tanpa perangkat tampil keadaan kosong.

### S6f. What-If Simulator (layar)

- **Buat:** `what_if_screen.dart`, `stepper_field`.
- **Cek manual:** AC dari 9 ke 7 jam: Before 312,0 kWh, After 264,0 kWh, hemat sekitar 48,0 kWh dan Rp69,346. Naikkan jam di atas nilai awal: banner berubah ke kalimat "more". Data perangkat di Manage Devices tidak berubah.

### S6g. Poles

- **Cek manual:** semua layar di mode gelap dan terang, English dan Indonesia. Lebar ≥ 720 memakai rail dan isi maksimal 720. Skala teks sistem 1,3 tanpa overflow. Kontras cocok dengan `DESIGN.md` 2.2. Semua kunci teks di `DESIGN.md` bagian 9 ada di kedua bahasa.

### S7. Tes, rapikan, demo, laporan

- **Lolos jika:** `flutter analyze` bersih, `flutter test` hijau semua, cek lapisan kosong.
- **Daftar kerja:**
  - README: cara install dan menjalankan.
  - `assets/images/CREDITS.md` lengkap.
  - Laporan: asumsi (tarif, ambang, batas jam, daya contoh, blok progresif, teks Indonesia) ditulis sebagai asumsi kelompok. Cek tarif resmi PLN sebelum angkanya masuk.
  - Laporan: peta konsep OOP dari `ARCHITECTURE.md` bagian 4. Catat bahwa hash kata sandi cukup untuk prototype.
  - PPT dan video demo.
  - Jalankan `flutter build windows` sekali, pastikan hasil build bisa dibuka.

Alur demo (urutan di video):
1. Daftar Member, masuk.
2. Manage Devices: Load sample data.
3. Dashboard: AC sebagai Top consumer, 312,0 kWh, Rp450,746.
4. Audit Results: AC boros, tips, jadwal. Tekan Save audit.
5. What-If: AC dari 9 ke 7 jam, tunjukkan hemat sekitar 48,0 kWh.
6. Dashboard: ganti Cost method ke Progressive blocks, angka berubah.
7. Ganti bahasa ke Indonesia, lalu mode gelap.
8. Keluar, masuk Guest, tunjukkan data tidak tersimpan.

## 5. Catatan validasi

Diisi agen di akhir tiap slice, diperiksa oleh kita.

| Tanggal | Slice | `flutter analyze` | `flutter test` | Cek lapisan | Catatan |
|---|---|---|---|---|---|
| 2026-12-11 | S0 | Lolos (No issues found) | Lolos (1/1 tes hijau) | Kosong (lolos) | Folder `lib/` sesuai ARCHITECTURE.md dibuat (dengan `.gitkeep`), `main.dart` menyalakan `sqflite_common_ffi` di desktop dan menampilkan jendela kosong, `.gitignore` standar sudah ada, `widget_test.dart` disesuaikan. Cek manual `flutter run -d windows` di semua laptop anggota belum dijalankan. |
| 2026-12-11 | S1 | Lolos (No issues found) | Lolos (20/20 tes hijau) | Kosong (lolos) | `core/defaults.dart`, `exceptions/*` (6 file), `l10n/*` (4 file, teks model/error/rekomendasi/jadwal + format & parse angka/tanggal), `models/*` (20 file), serta `device_test`, `household_test`, `strings_test`. Teks UI menyusul di S6. Cek manual baca `device.dart` menunggu pengguna. |
| 2026-12-11 | S2 | Lolos (No issues found) | Lolos (26/26 tes hijau) | Kosong (lolos) | `CostStrategy`, `FlatRateCostStrategy`, `BlockRateCostStrategy`, `ElectricityCalculator`, `SampleData`, konstanta data contoh di `defaults.dart`, dan `electricity_calculator_test` (312 kWh, flat ~Rp450.746, AC ~Rp312.055, progresif ~Rp491.198). Cek manual kecocokan angka dengan PRD 7.6 dan 7.8 menunggu pengguna. |
| 2026-12-11 | S3 | Lolos (No issues found) | Lolos (46/46 tes hijau) | Kosong (lolos) | `AppDatabase` Singleton (`PRAGMA foreign_keys = ON`, 4 tabel ARCHITECTURE.md bagian 5, pembungkus `sqflite`), 4 repository abstrak + 4 `InMemory*` + 4 `Sqlite*`, `PasswordHasher` + `Sha256PasswordHasher`, `AuthService`, `DeviceService`, `SettingsService`, serta 7 file tes (`sqlite_*_test`, `auth_service_test`, `device_service_test`, `settings_service_test`). Cek manual tabel, validasi sandi, dan persistensi menunggu pengguna. |
| 2026-12-11 | S4 | Lolos (No issues found) | Lolos (55/55 tes hijau) | Kosong (lolos) | `WasteRules`, `WasteDetector`, `AuditService` (`AuditRepository?` null untuk Guest), `ScheduleSuggestion`, `SchedulerService` (`Schedulable`), dan `waste_detector_test`, `audit_service_test`, `scheduler_service_test` (data contoh: hanya AC boros ~69%, 9 jam > 8; Kulkas ~23% aman; saran jadwal hanya AC & mesin cuci). Cek manual hasil contoh menunggu pengguna. |
| 2026-12-11 | S5 | Lolos (No issues found) | Lolos (59/59 tes hijau) | Kosong (lolos) | `Scenario`, `WhatIfResult`, `WhatIfSimulator` (`household.copy()`, tanpa repository, lempar `ArgumentError` saat `deviceId` tidak ada sesuai pertanyaan #3), dan `what_if_simulator_test` (skenario 1-3 PRD 7.7: hemat 48 kWh ~Rp69.346, 6 kWh ~Rp8.668, 2,4 kWh ~Rp3.467; data asli tidak berubah). Cek manual menunggu pengguna. |
| 2026-12-11 | S6a | Lolos (No issues found) | Lolos (63/63 tes hijau) | Kosong (lolos) | `AppContainer`, `AppState`, `ui/theme.dart` (light/dark + `WattColors`), `AppShell` (NavigationBar < 720 / NavigationRail >= 720), 8 widget dasar, teks dasar S6a di `l10n`, `main.dart` placeholder ganti bahasa/tema, `app_container_test`, `theme_contrast_test`, dan `widget_test`. Cek manual placeholder dan warna menunggu pengguna. |
| 2026-12-11 | S6b | Lolos (No issues found) | Lolos (67/67 tes hijau) | Kosong (lolos) | `LoginRegisterScreen`, `HeroImage` (`assets/images/hero_login.png`, `CREDITS.md`, `pubspec.yaml` +`assets/images/`), teks S6b EN/ID di `l10n`, `main.dart` arahkan ke `LoginRegisterScreen` saat belum masuk, serta `login_register_screen_test` & `widget_test`. Cek manual daftar, masuk, Guest, dialog error 2 bahasa, dan sembunyi hero saat keyboard terbuka menunggu pengguna. |
| 2026-12-11 | S6c | Lolos (No issues found) | Lolos (71/71 tes hijau) | Kosong (lolos) | `ManageDevicesScreen`, `DeviceFormSheet` (bottom sheet < 720, dialog >= 720, `parseNumber`, prefill tambah/ubah), `DeviceIcon`, method perangkat di `AppState`, teks S6c EN/ID di `l10n`, integrasi tab Devices di `main.dart`, dan `manage_devices_screen_test`. Cek manual CRUD, error dialog, Load sample data, dan persistensi Member vs Guest menunggu pengguna. |
| 2026-12-11 | S6d | Lolos (No issues found) | Lolos (73/73 tes hijau) | Kosong (lolos) | `AuditResultsScreen`, `ShareBar` (animasi 400ms & `Semantics` nama/persen/status boros), `WasteBadge` (ikon+teks), `scheduleSuggestions` di `AppState`, teks S6d EN/ID di `l10n`, integrasi tab Audit di `main.dart`, dan `audit_results_screen_test`. Cek manual data contoh, tips, jadwal, dan tombol Save audit Member vs Guest menunggu pengguna. |
| 2026-12-11 | S6e | Lolos (No issues found) | Lolos (77/77 tes hijau) | Kosong (lolos) | `DashboardScreen`, `StatTile`, teks S6e EN/ID di `l10n`, `isExpanded: true` pada `DropdownButtonFormField`, integrasi tab Dashboard di `main.dart`, dan `dashboard_screen_test`. Cek manual ubah tarif, ganti Cost method, konfirmasi Sign out Guest, dan empty state menunggu pengguna. |
| 2026-12-11 | S6f | Lolos (No issues found) | Lolos (80/80 tes hijau) | Kosong (lolos) | `WhatIfScreen`, `StepperField` (target 48x48, batas & langkah `whatIfHoursStep`/`whatIfDaysStep` dari `defaults.dart`), `simulate` di `AppState`, teks S6f EN/ID di `l10n`, integrasi tab What-If di `main.dart` (semua placeholder layar terhapus), dan `what_if_screen_test`. Cek manual AC 9->7 jam dan banner hemat/"more" menunggu pengguna. |
| 2026-12-11 | S6g | Lolos (No issues found) | Lolos (86/86 tes hijau) | Kosong (lolos) | Temuan & perbaikan: `Align(topCenter)` di `AppShell` memberi batas tinggi longgar sehingga `Stack` pada `ManageDevicesScreen` dan `AuditResultsScreen` ikut menciut saat daftar pendek dan tombol utama tidak menempel di bawah; diperbaiki memakai `SizedBox.expand` + `Stack(fit: StackFit.expand)` + `Positioned.fill(SingleChildScrollView)` dengan padding bawah `wattBottomButtonClearance` (`88`). Verifikasi: `layout_polish_test` (tombol menempel & tidak ter-scroll, breakpoint `390`/`720`/`1024`, nol overflow di 5 layar untuk EN/ID, terang/gelap, skala teks `1.3`, serta elipsis 1 baris nama panjang) dan uji kelengkapan 94 kunci `DESIGN 9` di `strings_test` serta `theme_contrast_test` lolos; tampilan visual manual di desktop menunggu pengguna. |
| 2026-12-11 | S7 | Lolos (No issues found) | Lolos (87/87 tes hijau) | Kosong (lolos) | Bagian otomatis S7 selesai: `README.md`, `assets/images/CREDITS.md`, `docs/laporan_draft.md`, dan `flutter build windows` menghasilkan `build\windows\x64\runner\Release\wattwise.exe`. Bagian manual tersisa: uji buka `.exe`, penyusunan PPT, dan perekaman video demo. |

## 6. Pertanyaan terbuka
Diisi agen saat dokumen tidak jelas atau saling bertentangan. Kita yang menjawab.

| 1 | S2 | BlockRateCostStrategy memakai satu batas blok (200 kWh, pengali 1,25) dari defaults.dart, bukan daftar blok seperti ARCHITECTURE bagian 3.5. Diterima? | Diterima. Cukup untuk demo, PRD 7.8 memang cuma punya satu batas. Ditulis di laporan. |

| 2 | S3 | Ada InMemoryUserRepository dan InMemoryAuditRepository di luar daftar ARCHITECTURE bagian 2. Dipertahankan? | Dipertahankan, hanya untuk unit test. Guest tetap tanpa AuditRepository (ARCHITECTURE 3.6). |

| # | Slice | Pertanyaan | Jawaban |
|---|---|---|---|
| 3 | S5 | Jika `Scenario.deviceId` tidak ditemukan di `Household` pada `WhatIfSimulator.simulate()`, perilaku apa yang diinginkan: (A) lempar `StateError`/`ArgumentError`, atau (B) kembalikan hasil tanpa selisih (`kwhAfter == kwhBefore`, `costAfter == costBefore`)? | |Opsi 1: lempar ArgumentError. Kasus ini bug pemrograman, bukan input pengguna, karena layar What-If memilih perangkat dari daftar yang ada. Tidak perlu ErrorCode baru. Tambah satu tes untuk kasus ini.

| 4 | S6a | GlobalMaterialLocalizations diambil dari material_ui karena versi flutter_localizations deprecated di Flutter 3.50.2. | Diterima. flutter_localizations tetap di pubspec. |

| 5 | S6c | Tombol ubah dan hapus di baris bawah kartu, bukan sebaris dengan kWh, supaya aman di lebar 390 dan skala teks 1,3. | Diterima. |
| 6 | S6f | Konstanta langkah stepper (`0,5` untuk jam/hari dan `1` untuk hari/bulan) belum ada di `lib/core/defaults.dart`. Apakah boleh menambah `whatIfHoursStep = 0.5` dan `whatIfDaysStep = 1` di `lib/core/defaults.dart` sesuai DESIGN 6.5? | | Boleh. Tambah whatIfHoursStep = 0.5 dan whatIfDaysStep = 1 di defaults.dart, sumber DESIGN.md 6.5. Batas min dan maks stepper memakai konstanta jam dan hari yang sudah ada di defaults.dart, jangan dibuat ulang.

### Temuan Code Review (`AGENTS.md` & `ARCHITECTURE.md`)

7. **Pelanggaran lapisan (`AGENTS.md` #2, `ARCHITECTURE.md` §1):**
   - `models`, `exceptions`, `services`, dan `l10n` **bersih** (tidak meng-import Flutter, `material_ui`, `cupertino_ui`, `sqflite`, atau `dart:io`).
   - Di lapisan UI, `lib/ui/screens/what_if_screen.dart` meng-import `../../core/defaults.dart`, `../../services/scenario.dart`, dan `../../services/what_if_result.dart`, sedangkan `lib/ui/screens/audit_results_screen.dart` meng-import `../../services/schedule_suggestion.dart` (DTO berada di `services/`, bukan `models/`). Apakah perlu dipindah/dibungkus lewat `AppState`, atau dibiarkan sesuai `ARCHITECTURE.md` bagian 2? Diterima. Bukan pelanggaran. Aturan lapisan melarang models/services/l10n bergantung pada Flutter, bukan sebaliknya. UI memang harus membaca batas dari defaults.dart.

8. **Angka dan logika di luar `core/defaults.dart` (`AGENTS.md` #4):**
   - Aturan bisnis inti (tarif, ambang boros, batas jam, blok progresif, panjang kata sandi) **sudah seluruhnya** di `core/defaults.dart`.
   - Di luar aturan bisnis inti, ada angka/perhitungan presentasi di UI:
     - `lib/ui/screens/what_if_screen.dart:33`: `_unchangedEpsilon = 0.0001`.
     - `lib/ui/widgets/share_bar.dart:27`: `(clamped * 100).round()`.
     - `lib/ui/screens/dashboard_screen.dart:71, 353` dan `lib/ui/screens/audit_results_screen.dart:275`: `decimals: 2` / `toStringAsFixed(2)` untuk tarif.
     - `lib/ui/screens/manage_devices_screen.dart:31`, `lib/ui/screens/what_if_screen.dart:91`, `lib/ui/widgets/device_form_sheet.dart:140`: logika format `value % 1 == 0 ? 0 : 1` berulang di 3 file UI.
   - Apakah angka/format presentasi ini boleh tetap di UI atau perlu dipindah ke `AppStrings` / `defaults.dart`? Diterima, kecuali helper desimal yang terduplikasi di 3 file: satukan di satu tempat. Angka presentasi (persen x100, 2 desimal tarif, epsilon) bukan aturan bisnis.

9. **Teks di luar `AppStrings` (`AGENTS.md` #5):**
   - `lib/models/guest.dart:7`: `String get displayName => 'Guest';` (literal `'Guest'` di model, meski `DashboardScreen` memakai `strings.guestName`).
   - `lib/ui/screens/dashboard_screen.dart:353`: akhiran `'/kWh'` digabung langsung ke string chip tarif (`'${strings.formatMoney(..., decimals: 2)}/kWh'`).
   - `lib/ui/widgets/share_bar.dart:69`: `'$pct%'` ditulis langsung di UI (sementara label `Semantics`-nya lewat `strings.sharePercent(pct)`).
   - `lib/ui/widgets/stepper_field.dart:66, 79`: `semanticLabel: '$label -'` dan `'$label +'` memakai literal `'-'` / `'+'` di widget.
   - `lib/services/what_if_simulator.dart:18`: `'Device not found in household'` pada `ArgumentError.value` (bug pemrograman internal sesuai #3).
   - Apakah 4 item di `Guest` dan UI (`Guest`, `'/kWh'`, `'$pct%'`, `'$label -'/'+'`) perlu dipindah ke `AppStrings` di S7? Perbaiki satu: sapaan Guest di Dashboard memakai AppStrings.guestName (kunci guestName ada di DESIGN bagian 9), bukan nama dari model. Sisanya diterima: '/kWh' dan '%' sama di dua bahasa, tanda - dan + tanpa kunci di DESIGN bagian 9, pesan ArgumentError tidak tampil ke pengguna.

10. **Warna, jarak, radius, dan ukuran di luar `ui/theme.dart` (`AGENTS.md` #6):**
    - Warna hampir bersih; satu pemakaian langsung adalah `Colors.transparent` di `lib/ui/widgets/pill_tabs.dart:60`.
    - Ukuran, durasi, dan jarak tertentu belum dipusatkan ke `ui/theme.dart`: `_snackDuration = Duration(seconds: 3)` di 4 layar (`audit_results_screen.dart:35`, `dashboard_screen.dart:40`, `manage_devices_screen.dart:28`, `what_if_screen.dart:32`), `HeroImage` (`_minScreenHeight = 640.0`, `_imageHeight = 200.0` di `hero_image.dart:6-7`), `maxWidth: 480` (`device_form_sheet.dart:46`), kotak logo `72x72` & ikon `40` (`login_register_screen.dart:149-150, 158`), kotak ikon `44x44` (`device_icon.dart:36-37`), `EdgeInsets.only(top: 2)` (`audit_results_screen.dart:348`), serta ukuran ikon/indikator (`48`, `32`, `24`, `20`, `16`, `strokeWidth: 2`, `NavigationRail` divider `width: 1, thickness: 1`). Apakah mau dirapikan ke `ui/theme.dart` di S7? Perbaiki satu: durasi snackbar yang terduplikasi di 4 layar dipindah ke satu konstanta di theme.dart. Sisanya diterima: ukuran ikon dan kotak adalah ukuran komponen dari DESIGN, bukan token tema.

11. **Lebih dari satu class/enum per file (`AGENTS.md` #7):**
    - `lib/models/waste_finding.dart`: berisi `enum WasteReason` dan `class WasteFinding` (sejalan dengan `ARCHITECTURE.md` §2 & §3.1).
    - `lib/ui/screens/login_register_screen.dart`: berisi `enum _AuthTab`, `LoginRegisterScreen`, dan `_LoginRegisterScreenState`.
    - `lib/ui/widgets/primary_button.dart`: berisi `enum _PrimaryButtonKind` dan `PrimaryButton`.
    - `lib/main.dart`, 5 screen, dan `lib/ui/widgets/device_form_sheet.dart`: masing-masing berisi pasangan `StatefulWidget` + `_...State` privat dalam satu file (pola standar Flutter agar `State` tetap privat).
    - Apakah enum privat (`_AuthTab`, `_PrimaryButtonKind`) dan `WasteReason` dibiarkan atau dipisah? Diterima. Enum privat dan pasangan StatefulWidget + State adalah pola standar Flutter dan harus satu file karena privat. WasteReason sesuai ARCHITECTURE 3.1.

12. **Service membuat repository sendiri (`AGENTS.md` #3):**
    - **Tidak ada pelanggaran.** Semua service menerima abstraksi repository melalui constructor dan hanya dirakit di `lib/app/app_container.dart`. Bersih, tidak ada tindakan.
