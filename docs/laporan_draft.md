# Draf Laporan Proyek WattWise

WattWise adalah prototype aplikasi desktop/mobile **Audit Energi Listrik Rumah Tangga berbasis aturan** (*rule-based*, bukan AI/machine learning) yang dibangun dengan Dart 3.14.2 dan Flutter 3.50.2 untuk mata kuliah Pemrograman Berorientasi Objek (PBO).

---

## 1. Asumsi Kelompok

Seluruh nilai ambang, tarif awal, daya contoh, batas input, dan konstanta simulasi disimpan terpusat di [`lib/core/defaults.dart`](../lib/core/defaults.dart) agar tidak tersebar di dalam logika maupun UI (sesuai aturan `PRD.md` bagian 7).

### 1.1 Tarif, Metode Hitung, dan Blok Progresif
- **Tarif dasar awal** (`defaultTariffPerKwh`): **Rp1.444,70 per kWh** (`1444.70`).
- **Metode hitung awal**: **Flat rate** (`FlatRateCostStrategy`), menghitung `kWh * tarif`.
- **Metode alternatif (Blok Progresif)** (`BlockRateCostStrategy`):
  - Batas blok pertama (`progressiveBlockLimitKwh`): **200,0 kWh** dengan pengali **1,0 × tarif**.
  - Kelebihan konsumsi di atas 200 kWh dikalikan pengali **1,25 × tarif** (`progressiveOverLimitMultiplier = 1.25`).
  - Nilai blok progresif ini adalah **asumsi demo kelompok** untuk membuktikan pola *Strategy* dapat diganti saat aplikasi berjalan, **bukan struktur tarif resmi PLN**.

### 1.2 Ambang Deteksi Boros (`WasteRules` & B4)
Perangkat ditandai boros apabila **minimal salah satu** dari dua kondisi berikut terpenuhi:
1. **Aturan porsi konsumsi**: porsi konsumsi perangkat terhadap total kWh rumah `>= 30%` (`wasteShareThreshold = 0.30`), dan aturan ini hanya aktif jika jumlah perangkat minimal **3 buah** (`minDevicesForShareRule = 3`).
2. **Aturan jam pemakaian**: rata-rata jam pakai per hari melebihi (`>`) batas jenisnya (lihat tabel di bawah).

### 1.3 Daya Contoh, Batas Jam per Jenis, dan Batas Input
| Jenis Perangkat | Class Model | Daya Contoh (`defaults.dart`) | Batas Jam/Hari (`defaults.dart`) | Dapat Dijadwalkan (`Schedulable`) |
|---|---|---|---|---|
| Air Conditioner / AC | `AC` | `800 W` (`defaultAcWatt`) | `8,0 jam` (`maxAcHoursPerDay`) | Ya |
| Refrigerator / Kulkas | `Refrigerator` | `100 W` (`defaultRefrigeratorWatt`) | Tidak dipakai (`null`, normal 24 jam) | Tidak |
| Washing Machine / Mesin Cuci | `WashingMachine` | `400 W` (`defaultWashingMachineWatt`) | `2,0 jam` (`maxWashingMachineHoursPerDay`) | Ya |
| Fan / Kipas Angin | `Fan` | `50 W` (`defaultFanWatt`) | `12,0 jam` (`maxFanHoursPerDay`) | Tidak |
| Lamp / Lampu | `Lamp` | `10 W` (`defaultLampWatt`) | `12,0 jam` (`maxLampHoursPerDay`) | Tidak |
| Other / Lainnya | `OtherDevice` | Kosong (diisi pengguna) | `12,0 jam` (`maxOtherHoursPerDay`) | Tidak |

Konstanta umum lainnya di [`lib/core/defaults.dart`](../lib/core/defaults.dart):
- Konversi daya ke kWh (`wattsPerKilowatt`): `1000.0`.
- Batas jam per hari: `0.0` (`minHoursPerDay`) sampai `24.0` (`maxHoursPerDay`), dengan langkah simulasi What-If `0.5` (`whatIfHoursStep`).
- Batas hari per bulan: `0` (`minDaysPerMonth`) sampai `31` (`maxDaysPerMonth`), dengan langkah simulasi What-If `1` (`whatIfDaysStep`).
- Panjang minimal kata sandi saat registrasi (`minPasswordLength`): `8` karakter.

### 1.4 Data Contoh Demo dan Pengujian (`SampleData`)
Pada fitur *Load sample data* (`lib/services/sample_data.dart`) dengan tarif awal Rp1.444,70/kWh:
- **AC**: `800 W`, `9 jam/hari`, `30 hari/bulan` -> **216,0 kWh** (~69,2% porsi; boros karena `>= 30%` dan `9 > 8` jam).
- **Kulkas**: `100 W`, `24 jam/hari`, `30 hari/bulan` -> **72,0 kWh** (~23,1% porsi; tidak boros).
- **Mesin Cuci**: `400 W`, `1 jam/hari`, `12 hari/bulan` -> **4,8 kWh** (~1,5% porsi).
- **Kipas Angin**: `50 W`, `8 jam/hari`, `30 hari/bulan` -> **12,0 kWh** (~3,8% porsi).
- **Lampu**: `40 W`, `6 jam/hari`, `30 hari/bulan` -> **7,2 kWh** (~2,3% porsi).
- **Total**: **312,0 kWh/bulan** (~Rp450.746 dengan metode Flat, atau ~Rp491.198 dengan Blok Progresif).

### 1.5 Teks Bahasa Indonesia dan Saran Jadwal
Seluruh terjemahan bahasa Indonesia (judul layar, label perangkat, pesan error, rekomendasi penghematan per jenis, dan teks saran jadwal untuk `AC` dan `WashingMachine` tanpa klaim angka penghematan) diimplementasikan sebagai asumsi kelompok pada [`IndonesianStrings`](../lib/l10n/indonesian_strings.dart).

---

## 2. Sumber Tarif Listrik

- **Tarif dasar acuan**: **Rp1.444,70 per kWh** untuk pelanggan rumah tangga nonsubsidi golongan **R-1/TR daya 1.300 VA dan 2.200 VA**.
- **Periode berlaku**: **Triwulan IV 2026 (Oktober sampai Desember 2026)**, ditetapkan oleh **Kementerian Energi dan Sumber Daya Mineral (ESDM)**, dan **tidak berubah pada Desember 2026**.
- **Batasan komponen biaya**: Nilai biaya yang dihitung di WattWise hanya menghitung komponen energi (`kWh × tarif` atau blok progresif) dan **belum termasuk pajak penerangan jalan (PPJ), biaya administrasi, maupun biaya beban**.
- **Status Blok Progresif**: Strategi `BlockRateCostStrategy` (200 kWh × tarif, selebihnya × 1,25 × tarif) adalah **asumsi kelompok untuk demo**, bukan aturan tarif rumah tangga PLN (tarif resmi golongan R-1/TR PLN bersifat flat per kWh).

---

## 3. Peta Konsep OOP (`ARCHITECTURE.md` Bagian 4)

| Konsep OOP | Penerapan di Kode (Class & Lokasi File) |
|---|---|
| **Class, Object, Constructor** | Seluruh class domain pada `lib/models/`: [`Device`](../lib/models/device.dart), [`Household`](../lib/models/household.dart), [`EnergyUsage`](../lib/models/energy_usage.dart), [`WasteFinding`](../lib/models/waste_finding.dart), [`AuditReport`](../lib/models/audit_report.dart), [`AuditSnapshot`](../lib/models/audit_snapshot.dart), [`StoredCredentials`](../lib/models/stored_credentials.dart). |
| **Encapsulation** | Field privat (`_name`, `_watt`, `_hoursPerDay`, `_daysPerMonth`) pada [`Device`](../lib/models/device.dart) dengan getter/setter bervalidasi (melempar `InvalidDataError`). Karena privasi `_` di Dart bersifat *per file*, class `Device` dipisah sendiri di `device.dart` sehingga subclass memakai getter publik. |
| **Inheritance** | Hierarki pengguna: [`User`](../lib/models/user.dart) → [`Guest`](../lib/models/guest.dart), [`Member`](../lib/models/member.dart). Hierarki perangkat: [`Device`](../lib/models/device.dart) → [`AC`](../lib/models/ac.dart), [`Refrigerator`](../lib/models/refrigerator.dart), [`WashingMachine`](../lib/models/washing_machine.dart), [`Fan`](../lib/models/fan.dart), [`Lamp`](../lib/models/lamp.dart), [`OtherDevice`](../lib/models/other_device.dart). Hierarki exception: [`AppException`](../lib/exceptions/app_exception.dart) → [`InvalidDataError`](../lib/exceptions/invalid_data_error.dart), [`EmailAlreadyRegisteredError`](../lib/exceptions/email_already_registered_error.dart), [`LoginFailedError`](../lib/exceptions/login_failed_error.dart), [`DatabaseError`](../lib/exceptions/database_error.dart). |
| **Abstract Class** | [`Device`](../lib/models/device.dart), [`User`](../lib/models/user.dart), [`AppException`](../lib/exceptions/app_exception.dart), [`CostStrategy`](../lib/services/cost_strategy.dart), [`AppStrings`](../lib/l10n/app_strings.dart), dan seluruh kontrak repository abstrak: [`DeviceRepository`](../lib/repositories/device_repository.dart), [`UserRepository`](../lib/repositories/user_repository.dart), [`AuditRepository`](../lib/repositories/audit_repository.dart), [`SettingsRepository`](../lib/repositories/settings_repository.dart). |
| **Interface** | [`Calculable`](../lib/models/calculable.dart) (`monthlyKwh()`, diimplementasi oleh `Device`); [`Schedulable`](../lib/models/schedulable.dart) (`suggestedTimeSlot(AppStrings)`, diimplementasi oleh `AC` dan `WashingMachine`, dipakai langsung oleh [`SchedulerService`](../lib/services/scheduler_service.dart)); [`PasswordHasher`](../lib/services/password_hasher.dart) (diimplementasi oleh [`Sha256PasswordHasher`](../lib/services/sha256_password_hasher.dart)). |
| **Polymorphism** | `recommendation(AppStrings)` mengembalikan saran berbeda per subclass `Device` dalam dua bahasa; [`CostStrategy`](../lib/services/cost_strategy.dart) diganti saat runtime antara `FlatRateCostStrategy` dan `BlockRateCostStrategy`; implementasi repository bertukar antara `Sqlite*Repository` (Member) dan `InMemory*Repository` (Guest); [`AppStrings`](../lib/l10n/app_strings.dart) bertukar antara [`EnglishStrings`](../lib/l10n/english_strings.dart) dan [`IndonesianStrings`](../lib/l10n/indonesian_strings.dart). |
| **Strategy Pattern** | [`CostStrategy`](../lib/services/cost_strategy.dart) beserta [`FlatRateCostStrategy`](../lib/services/flat_rate_cost_strategy.dart) dan [`BlockRateCostStrategy`](../lib/services/block_rate_cost_strategy.dart), diinjeksikan ke [`ElectricityCalculator`](../lib/services/electricity_calculator.dart) dan dapat diganti melalui dropdown **Cost method** di [`DashboardScreen`](../lib/ui/screens/dashboard_screen.dart). |
| **Singleton Pattern** | [`AppDatabase`](../lib/data/app_database.dart) memakai `factory AppDatabase() => _instance;` untuk menjaga satu koneksi database SQLite dan menyalakan `PRAGMA foreign_keys = ON`. |
| **Factory Pattern** | `Device.create(...)` pada [`Device`](../lib/models/device.dart) untuk memetakan `DeviceType` ke subclass konkret, serta `AppStrings.of(AppLanguage)` pada [`AppStrings`](../lib/l10n/app_strings.dart). |
| **Dependency Inversion** | Service ([`AuthService`](../lib/services/auth_service.dart), [`DeviceService`](../lib/services/device_service.dart), [`AuditService`](../lib/services/audit_service.dart), [`SettingsService`](../lib/services/settings_service.dart)) hanya bergantung pada repository/interface abstrak lewat constructor; seluruh objek konkret dirakit di composition root [`AppContainer`](../lib/app/app_container.dart). [`WhatIfSimulator`](../lib/services/what_if_simulator.dart) tidak menerima repository sama sekali agar mustahil memodifikasi database (aturan B6). |
| **Exception Handling** | Exception di `lib/exceptions/` hanya membawa `ErrorCode` ([`error_code.dart`](../lib/exceptions/error_code.dart)) tanpa kalimat hardcode; layer UI menangkap `AppException` dan menerjemahkan pesannya lewat `strings.errorMessage(e.code)`. |
| **Collection** | `List<Device>` di `Household`, `Map<DeviceType, double?>` di `WasteRules`, dan `Set<WasteReason>` di `WasteFinding`. |
| **Pengujian** | Suite unit test dan widget test di folder `test/` (`models/`, `services/`, `repositories/`, `app/`, `l10n/`, `ui/`), serta verifikasi lapisan murni Dart. |

---

## 4. Catatan Keamanan Kata Sandi

Implementasi [`Sha256PasswordHasher`](../lib/services/sha256_password_hasher.dart) menghasilkan salt acak 16 byte per akun dan melakukan hash SHA-256 (`$salt:$password`) sebelum disimpan oleh `SqliteUserRepository`, sehingga kata sandi tidak pernah disimpan sebagai teks asli (memenuhi aturan B7).

Pendekatan SHA-256 + salt ini **cukup untuk keperluan prototype demo PBO**, tetapi **tidak memadai untuk sistem produksi** karena SHA-256 dirancang cepat sehingga rentan serangan *brute-force*. Pada aplikasi produksi sungguhan, kata sandi sebaiknya di-hash menggunakan algoritma KDF yang lambat dan tahan GPU seperti **bcrypt** atau **Argon2**.

---

## 5. Daftar Keputusan (`PLAN.md` Bagian Pertanyaan Terbuka)

1. **Strategi blok progresif (`#1`, S2)**: `BlockRateCostStrategy` memakai satu batas blok (`200 kWh`, pengali `1,25`) dari `defaults.dart` alih-alih daftar banyak blok; diterima dan dicatat di laporan karena sesuai `PRD.md` 7.8.
2. **Repository in-memory tambahan (`#2`, S3)**: `InMemoryUserRepository` dan `InMemoryAuditRepository` dipertahankan khusus untuk unit test; Guest tetap tidak memakai `AuditRepository` (`null` di `AppContainer.forUser`).
3. **Device ID tidak ditemukan pada What-If (`#3`, S5)**: `WhatIfSimulator.simulate()` melempar `ArgumentError` karena kondisi tersebut merupakan bug pemrograman internal, bukan input pengguna, dan dilengkapi unit test khusus.
4. **Impor lokalisasi Material (`#4`, S6a)**: `GlobalMaterialLocalizations` diambil melalui `package:material_ui` sesuai perilaku Flutter `3.50.2`, dengan `flutter_localizations` tetap terdaftar di `pubspec.yaml`.
5. **Tata letak tombol aksi kartu perangkat (`#5`, S6c)**: Tombol edit dan delete diletakkan di baris bawah kartu `ManageDevicesScreen`, bukan sebaris dengan kWh, agar aman pada lebar `390` dan skala teks `1,3`.
6. **Konstanta langkah stepper What-If (`#6`, S6f)**: Menambahkan `whatIfHoursStep = 0.5` dan `whatIfDaysStep = 1` di `lib/core/defaults.dart` mengacu `DESIGN.md` 6.5, sementara batas min/maks memakai konstanta yang sudah ada.
7. **Impor DTO `services` dan `defaults.dart` di UI (`#7`, S7)**: Diterima dan bukan pelanggaran; aturan lapisan melarang `models`/`services`/`l10n` bergantung ke Flutter, sedangkan layar UI memang membaca konstanta batas dari `defaults.dart` dan DTO (`Scenario`, `WhatIfResult`, `ScheduleSuggestion`) dari `services/`.
8. **Angka presentasi dan helper desimal (`#8`, S7)**: Konstanta tampilan seperti persentase `× 100`, 2 desimal tarif, dan epsilon diterima di UI karena bukan aturan bisnis; duplikasi helper desimal di 3 file UI disatukan ke `AppStrings` (`formatMeasure` dan `formatInputNumber`).
9. **Teks tampilan dan sapaan Guest (`#9`, S7)**: Sapaan Guest di `DashboardScreen` dipastikan memakai `AppStrings.guestName` (bukan literal dari model); akhiran `/kWh`, `%`, `-`/`+`, dan pesan bug `ArgumentError` diterima apa adanya.
10. **Token tema dan durasi snackbar (`#10`, S7)**: Durasi snackbar (`wattSnackDuration`) yang sebelumnya terduplikasi di 4 layar dipusatkan ke `lib/ui/theme.dart`; ukuran ikon dan komponen spesifik dari `DESIGN.md` tetap di widget masing-masing.
11. **Enum privat dan pasangan `StatefulWidget` (`#11`, S7)**: Enum privat (`_AuthTab`, `_PrimaryButtonKind`), pasangan `StatefulWidget` + `_State`, dan `enum WasteReason` di `waste_finding.dart` diterima (standar Dart/Flutter dan sesuai `ARCHITECTURE.md` 3.1).
12. **Injeksi repository pada service (`#12`, S7)**: Bersih; seluruh service bergantung hanya pada repository abstrak yang dirakit di `AppContainer`.
