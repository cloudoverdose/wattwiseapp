# ARCHITECTURE — WattWise

Status: **Stabil** setelah dicek kelompok. Ubah hanya dengan izin kelompok.
Acuan: `PRD.md` (aturan B1-B9, fitur F1-F6, nilai awal bagian 7).
Bahasa: **Dart**. Framework: **Flutter**. Target: **Windows desktop atau Android** (bukan web).
Nama class, method, dan variabel memakai bahasa Inggris. Aplikasi **dua bahasa** (English default, Indonesia) lewat folder `l10n` (bagian 3.8).
Revisi 9 Des 2026: disinkronkan dengan `PRD.md` terbaru (F6 Scheduler, dropdown Cost method di Dashboard, tarif tersimpan, riwayat audit). Revisi 9 Des 2026 (2): tambah dua bahasa. Teks tidak lagi ada di models dan exceptions, diganti kode dan `AppStrings`. Revisi 9 Des 2026 (3): mode terang/gelap, Save audit, widget bersama (lihat `DESIGN.md`). Revisi 9 Des 2026 (6): folder `assets/images`, widget `hero_image`, token gradasi dan bayangan di `WattColors`. Revisi 9 Des 2026 (5): `ErrorCode.invalidPassword` (B9) dan toleransi Rp1 di tes What-If. Revisi 9 Des 2026 (4): `DESIGN.md` selesai. Tambah `signOut`, `formatDateTime`, tiga widget (`stepper_field`, `section_header`, `device_form_sheet`), `WattColors`, dan `theme_contrast_test`.

## 1. Gambaran

Empat lapisan. Panah hanya boleh mengarah ke bawah, tidak boleh naik.

```
ui  ->  services  ->  models + exceptions
          |
          v
     repositories (abstract)   <-  diimplementasi oleh  ->  data (SQLite) / in-memory
```

| Lapisan | Tugas | Tidak boleh |
|---|---|---|
| `ui` | Tampilkan layar, terima aksi pengguna, tangkap `AppException` lalu tampilkan pesannya lewat `AppStrings` | Menghitung kWh/biaya, menyentuh SQLite |
| `services` | Semua logika: hitung, deteksi boros, simulasi, login | `import` Flutter, `import` sqflite |
| `models` + `exceptions` | Data dan perilaku domain (Device, User, Household) | Tahu soal database atau UI |
| `repositories` | Kontrak akses data (abstrak) + implementasinya | Berisi aturan bisnis |
| `l10n` | Teks dua bahasa (English, Indonesia) dan format angka | `import` Flutter, berisi aturan bisnis |

Aturan emas: folder `models`, `exceptions`, `services`, `l10n` **tidak boleh** meng-import `package:flutter` atau `package:sqflite`. Dengan begitu semuanya bisa diuji dengan `dart test` tanpa membuka tampilan.

## 2. Struktur folder

```
wattwise/
  pubspec.yaml                      // daftarkan assets/images/ di bagian flutter > assets
  assets/
    images/                        // login_hero.* dan gambar lain, plus CREDITS.md (sumber tiap gambar)
  lib/
    main.dart                      // titik masuk, inisialisasi sqflite FFI di desktop
    app/
      app_container.dart           // composition root: merakit service + repository, reconfigure(tarif, metode)
      app_state.dart               // ChangeNotifier: user aktif, tarif, metode, bahasa, ThemeMode, hasil terakhir, signOut()
    core/
      defaults.dart                // semua nilai awal bagian 7 PRD (konstanta)
      waste_rules.dart             // WasteRules: ambang porsi + batas jam per jenis
    l10n/                          // Dart murni, tanpa Flutter
      app_language.dart            // enum AppLanguage (en, id)
      app_strings.dart             // ABSTRAK: semua teks, label enum, pesan error, format angka
      english_strings.dart
      indonesian_strings.dart
    models/
      device_type.dart             // enum DeviceType + defaultWatt (tanpa label)
      cost_method.dart             // enum CostMethod (flat, progressive), tanpa label
      calculable.dart              // interface Calculable
      schedulable.dart             // interface Schedulable
      device.dart                  // abstract Device + factory Device.create
      ac.dart  refrigerator.dart  washing_machine.dart  fan.dart  lamp.dart  other_device.dart
      user.dart                    // abstract User
      guest.dart  member.dart
      household.dart               // kumpulan Device + perilaku
      energy_usage.dart            // hasil per perangkat (kWh, biaya, porsi)
      waste_finding.dart           // perangkat boros + alasan, enum WasteReason
      audit_report.dart            // hasil audit satu rumah
      audit_snapshot.dart          // ringkasan audit yang disimpan (Member)
      stored_credentials.dart      // id, name, email, hash, salt dari database
    exceptions/
      app_exception.dart           // abstract AppException (membawa ErrorCode, bukan teks)
      error_code.dart              // enum ErrorCode
      invalid_data_error.dart
      email_already_registered_error.dart
      login_failed_error.dart
      database_error.dart
    repositories/
      device_repository.dart       // ABSTRAK
      user_repository.dart         // ABSTRAK
      audit_repository.dart        // ABSTRAK
      settings_repository.dart     // ABSTRAK (tarif)
      in_memory_device_repository.dart   // untuk Guest dan unit test
      in_memory_settings_repository.dart // untuk Guest dan unit test
      sqlite_device_repository.dart
      sqlite_user_repository.dart
      sqlite_audit_repository.dart
      sqlite_settings_repository.dart
    data/
      app_database.dart            // Singleton koneksi SQLite + pembuatan tabel
    services/
      cost_strategy.dart           // abstract CostStrategy
      flat_rate_cost_strategy.dart
      block_rate_cost_strategy.dart
      electricity_calculator.dart
      waste_detector.dart
      what_if_simulator.dart
      scenario.dart  what_if_result.dart
      device_service.dart          // CRUD perangkat + validasi, lewat DeviceRepository
      audit_service.dart           // gabung calculator + detector + rekomendasi
      auth_service.dart            // daftar, masuk, Guest
      password_hasher.dart         // abstract PasswordHasher
      sha256_password_hasher.dart  // implementasi SHA-256 + salt
      settings_service.dart        // baca/ubah tarif (validasi > 0)
      scheduler_service.dart       // saran jam pakai untuk perangkat Schedulable
      schedule_suggestion.dart
      sample_data.dart             // data contoh 7.6 PRD
    ui/
      screens/
        login_register_screen.dart
        dashboard_screen.dart
        manage_devices_screen.dart
        audit_results_screen.dart
        what_if_screen.dart
      app_shell.dart               // kerangka navigasi responsif (bottom nav di HP, rail di desktop)
      widgets/                     // app_card, pill_tabs, primary_button, device_icon, share_bar, stat_tile,
                                   // waste_badge, empty_state, error_dialog, language_switcher, theme_toggle,
                                   // stepper_field, section_header, device_form_sheet, hero_image
      theme.dart                   // SATU-SATUNYA tempat warna, jarak, radius, font (light + dark). ThemeData light/dark + ThemeExtension WattColors (termasuk heroGradientEnd dan bayangan kartu), lihat DESIGN.md bagian 2
  test/
    models/        device_test.dart  household_test.dart
    services/      electricity_calculator_test.dart  waste_detector_test.dart
                   what_if_simulator_test.dart  auth_service_test.dart  audit_service_test.dart
                   scheduler_service_test.dart  settings_service_test.dart  device_service_test.dart
    repositories/  sqlite_device_repository_test.dart  sqlite_user_repository_test.dart
                   sqlite_settings_repository_test.dart  sqlite_audit_repository_test.dart
    app/           app_container_test.dart
    l10n/          strings_test.dart
    ui/            theme_contrast_test.dart
```

## 3. Daftar class

### 3.1 Models

**`enum DeviceType`**: `ac, refrigerator, washingMachine, fan, lamp, other`. Punya `defaultWatt` (800, 100, 400, 50, 10, kosong), nilainya dari `defaults.dart`. **Tidak punya label teks**: label tampilan diambil lewat `AppStrings.deviceTypeLabel(type)` supaya model tidak terikat satu bahasa.

**`enum CostMethod`**: `flat`, `progressive`. Label tampilan lewat `AppStrings.costMethodLabel(method)` (Flat rate / Tarif flat, Progressive blocks / Blok progresif). Dipilih pengguna lewat dropdown di Dashboard, nilai awal `flat`.

**`abstract class Calculable`** (interface)
- `double monthlyKwh()`

**`abstract class Schedulable`** (interface)
- `String suggestedTimeSlot(AppStrings s)` → saran jam pakai dalam bahasa yang aktif, teksnya diambil dari `s` (PRD 7.9).
- Hanya diimplementasi perangkat yang pemakaiannya memang bisa digeser: `AC` dan `WashingMachine`. Kulkas, lampu, dan kipas tidak.
- Dipakai oleh `SchedulerService` (bagian 3.5), jadi bukan interface yang menganggur.

**`abstract class Device implements Calculable`**
- Field privat (`_name`, `_watt`, `_hoursPerDay`, `_daysPerMonth`) dengan getter dan setter. Setter memvalidasi dan melempar `InvalidDataError` (aturan di PRD bagian 5).
- `final int? id`
- `DeviceType get type` (abstrak)
- `String recommendation(AppStrings s)` (abstrak, B5). Teks diambil dari `s`, jadi satu objek bisa menghasilkan teks di bahasa mana pun.
- `double monthlyKwh()` → `watt * hoursPerDay * daysPerMonth / 1000` (B1, satu implementasi di sini)
- `Device copy()` → salinan dalam, dipakai What-If (B6)
- `factory Device.create({id, type, name, watt, hoursPerDay, daysPerMonth})` → **Factory**: `switch` pada `DeviceType`, mengembalikan subclass yang sesuai. Satu-satunya tempat yang tahu daftar subclass.

Catatan Dart: `_` itu privat **per file**, bukan per class. Karena itu `Device` ditaruh sendirian di `device.dart`, dan subclass mengakses data lewat getter publik, bukan field privat. Ini yang membuat enkapsulasinya benar-benar terbukti. `device.dart` meng-import subclass (untuk factory) dan subclass meng-import `device.dart` (untuk `extends`). Dart mengizinkan import melingkar seperti ini, jadi tidak masalah.

**Subclass `Device`**: `AC`, `Refrigerator`, `WashingMachine`, `Fan`, `Lamp`, `OtherDevice`. Masing-masing meng-override `type` dan `recommendation(AppStrings s)`, mengembalikan teks bagian 7.4 PRD lewat `s` (misal `AC` → `s.adviceAc`). Teksnya ada di `EnglishStrings` dan `IndonesianStrings`, bukan ditulis di tiap class. Polymorphism tetap terlihat: tiap subclass memilih teksnya sendiri. `AC` dan `WashingMachine` ditulis `extends Device implements Schedulable`.

**`abstract class User`**
- `String get displayName`
- `bool get persistsData` (abstrak)
- Subclass: `Guest` (`persistsData = false`) dan `Member` (`id`, `name`, `email`, `persistsData = true`).

**`Household`** (bukan class anemik, punya perilaku)
- Menyimpan `List<Device>`.
- `add`, `remove`, `findById`.
- `double totalKwh()`
- `double shareOf(Device d)` → porsi 0..1 terhadap total (0 jika total 0).
- `Household copy()` → salinan dalam semua perangkat.

**`EnergyUsage`**: `device`, `kwh`, `cost`, `share`. Dibuat oleh `ElectricityCalculator`.

**`WasteFinding`**: `device`, `Set<WasteReason> reasons` (`WasteReason.highShare`, `WasteReason.overHours`). Enum `WasteReason` ditaruh di file yang sama.

**`AuditReport`**: `usages`, `findings`, `totalKwh`, `totalCost`, `tariffPerKwh` (tarif dasar), `costMethod` (enum `CostMethod`, bukan teks), plus `mostWasteful` (perangkat dengan porsi terbesar di antara yang boros) untuk Dashboard.

**`AuditSnapshot`**: `createdAt`, `totalKwh`, `totalCost`, `tariffPerKwh`, `costMethod`, `List<String> wastefulDevices`. Versi ringkas `AuditReport` yang disimpan untuk Member.

**`StoredCredentials`**: `userId`, `name`, `email`, `passwordHash`, `salt`. Dikembalikan `UserRepository.findByEmail`, dipakai `AuthService` untuk memverifikasi login.

### 3.2 Exceptions

```
enum ErrorCode { invalidPower, invalidHours, invalidDays, invalidTariff, invalidPassword,
                 emailAlreadyRegistered, loginFailed, databaseFailed }

abstract class AppException implements Exception { final ErrorCode code; }
  InvalidDataError              // invalidPower / invalidHours / invalidDays / invalidTariff / invalidPassword
  EmailAlreadyRegisteredError   // emailAlreadyRegistered
  LoginFailedError              // loginFailed
  DatabaseError                 // databaseFailed
```

Exception **tidak membawa teks**, hanya `ErrorCode`, jadi tetap netral bahasa. Teks dialog (PRD bagian 5, English dan Indonesia) diambil UI lewat `strings.errorMessage(e.code)`. Tes memeriksa `code`, bukan kalimat.

### 3.3 Repositories (kontrak abstrak)

```
abstract class DeviceRepository {
  Future<List<Device>> getAll();
  Future<Device> add(Device d);        // mengembalikan Device dengan id
  Future<void> update(Device d);
  Future<void> delete(int id);
  Future<void> clear();
}
abstract class UserRepository {
  Future<Member> create({name, email, passwordHash, salt});
  Future<StoredCredentials?> findByEmail(String email);
}
abstract class AuditRepository {
  Future<void> save(AuditReport r);
  Future<List<AuditSnapshot>> history();
}
abstract class SettingsRepository {
  Future<double?> getTariff();         // null = belum pernah diubah, pakai nilai awal
  Future<void> setTariff(double value);
}
```

Implementasi: `SqliteDeviceRepository`, `SqliteUserRepository`, `SqliteAuditRepository`, `SqliteSettingsRepository`, serta `InMemoryDeviceRepository` dan `InMemorySettingsRepository` (dipakai Guest dan unit test). Semua `DatabaseException` dari sqflite dibungkus jadi `DatabaseError`.

### 3.4 Data

**`AppDatabase` (Singleton)**: `factory AppDatabase() => _instance;` satu koneksi, `Future<Database> get database`, membuat tabel saat pertama kali (bagian 5), mengaktifkan `PRAGMA foreign_keys = ON`. Menyediakan cara membuka database in-memory untuk tes.

Di Dart tidak ada masalah lintas-thread seperti di Python, karena semua kode UI jalan di satu isolate. Singleton aman.

### 3.5 Services

| Class | Dependensi (di-inject lewat constructor) | Tugas |
|---|---|---|
| `CostStrategy` (abstrak) | — | `double cost(double kwh)`, `CostMethod get method`, `double get tariff` (tarif dasar) |
| `FlatRateCostStrategy` | tarif | `kwh * tarif` (B2) |
| `BlockRateCostStrategy` | tarif, daftar blok | Strategi progresif (lihat bawah), supaya "bisa diganti" terbukti |
| `ElectricityCalculator` | `CostStrategy` | `usagesOf(Household)`, `totalCost(Household)`, `method` dan `tariff` (diteruskan dari strategi, dipakai `AuditReport`). Strategi dipakai pada **total kWh rumah**; biaya per perangkat = total biaya × porsinya (untuk tarif flat hasilnya sama persis dengan kWh × tarif) |
| `WasteDetector` | `WasteRules` | `detect(Household) → List<WasteFinding>` (B4) |
| `WhatIfSimulator` | `ElectricityCalculator` | `simulate(Household, Scenario) → WhatIfResult` (B6) |
| `DeviceService` | `DeviceRepository` | Tambah/ubah/hapus, muat data, `loadSample(AppStrings)` (menghapus perangkat lama lewat `clear()`, lalu mengisi 5 contoh; nama perangkat contoh dari `deviceTypeLabel`) |
| `AuditService` | `ElectricityCalculator`, `WasteDetector`, `DeviceRepository`, `AuditRepository?` | `buildReport()` membangun `AuditReport` dan tidak menulis apa pun. `saveReport(report)` menyimpan snapshot untuk Member, hanya dipanggil tombol Save audit. `lastSnapshot()` untuk Dashboard (null untuk Guest) |
| `AuthService` | `UserRepository`, `PasswordHasher` | `register` (memeriksa panjang kata sandi minimal `minPasswordLength` = 8 dari `defaults.dart`, melempar `InvalidDataError(invalidPassword)`), `login` (tanpa pemeriksaan panjang), `continueAsGuest` |
| `PasswordHasher` (abstrak) | — | `hash(password, salt)`, `generateSalt()` |
| `SettingsService` | `SettingsRepository` | `getTariff()` (pakai nilai awal jika belum pernah diubah), `setTariff(v)` → `InvalidDataError` jika v ≤ 0 |
| `SchedulerService` | — | `suggest(Household, AppStrings) → List<ScheduleSuggestion>`: ambil perangkat yang `is Schedulable`, panggil `suggestedTimeSlot(strings)` |

**`BlockRateCostStrategy`** (progresif): kWh sampai **200** dihitung 1,0 × tarif, kWh di atas 200 dihitung **1,25 × tarif**. Angka ini **asumsi untuk demo**, bukan struktur resmi PLN (tarif rumah tangga PLN sebenarnya flat). Di laporan tulis jujur sebagai strategi alternatif contoh. Angkanya di `defaults.dart`. Contoh data 312 kWh pada tarif Rp1.444,70: 200 × 1.444,70 + 112 × 1.444,70 × 1,25 = sekitar **Rp491.198**. Strategi default aplikasi tetap `FlatRateCostStrategy`, sehingga semua angka PRD bagian 7 tidak berubah.

**`WasteRules`**: `shareThreshold` (0,30), `minDevicesForShareRule` (3), `Map<DeviceType, double?> maxHoursByType` (kulkas `null`). Nilainya dari `defaults.dart`. Detektor **tidak** punya angka di dalam kodenya.

**`Scenario`**: `deviceId`, `newHoursPerDay?`, `newDaysPerMonth?`.
**`WhatIfResult`**: `kwhBefore`, `kwhAfter`, `costBefore`, `costAfter`, getter `kwhSaved` dan `costSaved`.

Alur What-If: `household.copy()` → ubah salinannya → hitung dua kali → kembalikan selisih. Simulator **tidak menerima repository sama sekali**, jadi mustahil mengubah database (B6 terbukti oleh desain, bukan cuma oleh tes).

### 3.6 Alur Guest vs Member (composition root)

`AppContainer.forUser(User user)` merakit semuanya:

- `Guest` → `InMemoryDeviceRepository`, `InMemorySettingsRepository`, tanpa `AuditRepository`.
- `Member` → `SqliteDeviceRepository(userId)`, `SqliteSettingsRepository(userId)`, `SqliteAuditRepository(userId)`.

Service-nya sama persis untuk keduanya. Hanya repository yang beda. Inilah pembuktian Dependency Inversion yang paling mudah ditunjukkan ke dosen.

**Tarif dan metode hitung berubah saat app jalan.** Kedua strategi menerima tarif lewat constructor, jadi nilai baru harus dirakit ulang. Alurnya:

1. UI memanggil `AppState.setTariff(v)` atau `AppState.setCostMethod(m)`.
2. `setTariff` lewat `SettingsService` dulu (validasi > 0, simpan untuk Member). Kalau melempar `InvalidDataError`, state lama tidak berubah.
3. `AppState` memanggil `AppContainer.reconfigure(tariff, method)`. Container memilih strategi lewat `switch` pada `CostMethod`, lalu merakit ulang `ElectricityCalculator`, `AuditService`, dan `WhatIfSimulator`. Repository tidak dibuat ulang.
4. `AppState` memanggil `notifyListeners()`, layar dibangun ulang dengan angka baru.

Pilihan metode tidak disimpan (balik ke Flat saat app dibuka lagi). Hanya tarif yang disimpan untuk Member.

### 3.7 UI

Lima layar sesuai PRD bagian 8. Aturannya:
- Layar hanya memanggil method di `AppState` dan service. Tidak ada rumus di layar.
- `AppState extends ChangeNotifier` (bawaan Flutter, tanpa package tambahan). Layar memakai `ListenableBuilder`.
- Tarif aktif dipegang `AppState`, dibaca dan disimpan lewat `SettingsService`. Member: tersimpan di database dan tetap ada setelah app dibuka ulang. Guest: hanya di memori, balik ke nilai awal.
- Saran jadwal (`SchedulerService`) tampil sebagai bagian di layar Audit Results, bukan layar baru. Layar tetap 5.
- Dashboard punya dua kontrol: kolom ubah tarif dan dropdown **Cost method** (Flat rate / Progressive blocks). Keduanya lewat `AppState`, layar tidak membuat strategi sendiri.
- Semua teks lewat `AppStrings` dari `AppState.strings`. Dilarang menulis string tampilan langsung di layar atau widget.
- Pemilih bahasa (`language_switcher`) ada di Login & Register dan Dashboard, memanggil `AppState.setLanguage`.
- `AppState.themeMode` (`ThemeMode`, nilai awal `system`) dan `toggleTheme()`. Tombol `theme_toggle` ada di Login dan Dashboard. Tidak disimpan.
- Layar memakai `Theme.of(context)`, tidak menulis warna sendiri. Tombol **Save audit** (hanya Member) memanggil `AuditService.saveReport`.
- `AppState.signOut()` kembali ke Login dan membuang `AppContainer` milik user. Guest melihat dialog konfirmasi dulu. Bahasa dan mode tema tidak ikut direset.
- `toggleTheme()` mengatur mode eksplisit yang berlawanan dengan tampilan saat ini (`Theme.of(context).brightness`), bukan memutar tiga keadaan.
- `app_shell.dart` memakai `NavigationBar` untuk lebar < 720 dan `NavigationRail` untuk lebar ≥ 720. Isi satu kolom, lebar maksimal 720.
- Tombol **Load sample data** meminta konfirmasi kalau sudah ada perangkat, karena `loadSample` mengganti semuanya.
- Error: `try { ... } on AppException catch (e) { showErrorDialog(strings.errorMessage(e.code)); }`.
- Layar jangan dijadikan argumen utama untuk inheritance. Andalkan hirarki `Device` dan `User`.

### 3.8 Lokalisasi (dua bahasa)

Folder `l10n/` Dart murni (tanpa Flutter), jadi bisa diuji dengan `dart test`.

- **`enum AppLanguage { en, id }`**: punya `nativeName` ("English", "Bahasa Indonesia"). Nilai awal `en`.
- **`abstract class AppStrings`**: satu getter atau method abstrak per teks. Isinya:
  - teks UI umum (judul layar, tombol, label form, status kosong) dan validasi form (`requiredField`, `invalidNumber`, `invalidEmail`);
  - `String deviceTypeLabel(DeviceType)`, `costMethodLabel(CostMethod)`, `wasteReasonLabel(WasteReason)`, `errorMessage(ErrorCode)`;
  - `adviceAc`, `adviceRefrigerator`, `adviceWashingMachine`, `adviceFan`, `adviceLamp`, `adviceOther`, `scheduleAc`, `scheduleWashingMachine`;
  - `String formatNumber(double, {int decimals})`, `String formatMoney(double, {int decimals = 0})`, `double? parseNumber(String)`, `String formatDateTime(DateTime)` (`yyyy-MM-dd HH:mm`, sama di kedua bahasa, tanpa package `intl`);
  - teks dengan parameter berupa method: `greeting(name)`, `deviceSummary(watt, hours, days)`, `confirmDeleteBody(name)`, `tariffLine(tariff, method)`, `sharePercent(pct)`, `currentValue(value)`, `saveSentence(kwh, money)`, `extraSentence(kwh, money)`. Daftar lengkap kunci dan teks ada di `DESIGN.md` bagian 9.
- **`EnglishStrings`** dan **`IndonesianStrings`** mengimplementasi `AppStrings`. Karena semua anggotanya abstrak, teks yang belum diterjemahkan membuat kode **gagal compile**, jadi tidak ada teks bocor yang hanya ada di satu bahasa.
- **`factory AppStrings.of(AppLanguage)`**: Factory kedua selain `Device.create`.
- `AppState` memegang `language` dan `strings`. `setLanguage(l)` mengganti keduanya lalu `notifyListeners()`. Bahasa **tidak** lewat `AppContainer.reconfigure`, karena service dan calculator netral bahasa.

Aturan supaya data aman saat ganti bahasa:
- Exception membawa `ErrorCode`. Database menyimpan nama enum (`ac`, `flat`). Tidak ada kalimat di model atau di tabel.
- Yang tidak diterjemahkan: nama perangkat dan nama akun yang diketik pengguna. Nama perangkat contoh (`loadSample`) dibuat dari `deviceTypeLabel` saat tombol ditekan, lalu tersimpan apa adanya.
- `wasteful_devices` di `audit_records` berisi nama perangkat apa adanya, jadi riwayat tetap terbaca di bahasa mana pun.

Format angka (`formatMoney`, `formatNumber`, `parseNumber`) ditulis sendiri, kecil, dan Dart murni:
- English `Rp1,444.70`, Indonesia `Rp1.444,70`. Nilainya sama, hanya tampilan.
- `parseNumber` menerima titik atau koma sebagai pemisah desimal di kedua bahasa, tidak menerima pemisah ribuan, dan mengembalikan `null` kalau bukan angka (UI lalu menampilkan error validasi).

Kenapa tidak pakai `gen-l10n` atau file ARB bawaan Flutter: butuh tooling Flutter, hasilnya tidak bisa dipakai di `models` dan `services` yang Dart murni, dan polymorphism-nya tidak terlihat di kode. Kekurangan pendekatan ini: format angka ditulis sendiri.

Widget bawaan Flutter (menu salin-tempel, tooltip) ikut bahasa lewat `MaterialApp(locale: ..., localizationsDelegates: GlobalMaterialLocalizations.delegates, supportedLocales: [en, id])`. `flutter_localizations` adalah paket bawaan SDK Flutter, bukan paket pihak ketiga, dan hanya di-import di `app/` dan `main.dart`.

Pilihan bahasa tidak disimpan, balik ke English saat app dibuka lagi (sama seperti metode hitung).

## 4. Pemetaan konsep OOP (untuk laporan dan demo)

| Konsep | Dibuktikan di |
|---|---|
| Class, object, constructor | Semua model, `Household` |
| Encapsulation | Field `_` + getter/setter bervalidasi di `Device` |
| Inheritance | `User → Guest/Member`, `Device → AC/Refrigerator/...` |
| Abstract class | `Device`, `User`, `CostStrategy`, `AppStrings`, semua repository |
| Interface | `Calculable` (diimplementasi `Device`), `Schedulable` (diimplementasi `AC`, `WashingMachine`), `PasswordHasher` |
| Polymorphism | `recommendation(s)` per jenis, `CostStrategy` bisa diganti, `DeviceRepository` bisa diganti, `AppStrings` bisa diganti (English/Indonesia) |
| Exception handling | 4 exception turunan `AppException`, ditangkap di UI |
| Collection | `List<Device>`, `Map<DeviceType, double?>`, `Set<WasteReason>` |
| Factory | `Device.create`, `AppStrings.of` |
| Singleton | `AppDatabase` |
| Strategy | `CostStrategy` + 2 implementasi, dipilih lewat dropdown Cost method di Dashboard |
| Dependency Inversion | Service menerima abstraksi lewat constructor, dirakit di `AppContainer` |
| Single Responsibility | Satu class satu tugas (bagian 3.5) |
| Pengujian | Unit test di folder `test/` |

`Schedulable` **dibuat** dan dipakai `SchedulerService`. Kalau waktu mepet dan Scheduler batal, hapus `schedulable.dart`, `scheduler_service.dart`, `schedule_suggestion.dart`, dan `implements Schedulable` di `AC`/`WashingMachine` sekaligus. Jangan sisakan interface yang tidak dipakai.

## 5. Tabel SQLite

Semua kolom teks tanggal memakai format ISO-8601. Email disimpan huruf kecil.

```sql
CREATE TABLE users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  name          TEXT    NOT NULL,
  email         TEXT    NOT NULL UNIQUE,
  password_hash TEXT    NOT NULL,
  salt          TEXT    NOT NULL,
  created_at    TEXT    NOT NULL
);

CREATE TABLE devices (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id        INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type           TEXT    NOT NULL,   -- nama enum DeviceType, misal 'ac'
  name           TEXT    NOT NULL,
  watt           REAL    NOT NULL CHECK (watt > 0),
  hours_per_day  REAL    NOT NULL CHECK (hours_per_day BETWEEN 0 AND 24),
  days_per_month INTEGER NOT NULL CHECK (days_per_month BETWEEN 0 AND 31),
  created_at     TEXT    NOT NULL
);

CREATE TABLE audit_records (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id           INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at        TEXT    NOT NULL,
  total_kwh         REAL    NOT NULL,
  total_cost        REAL    NOT NULL,
  tariff_per_kwh    REAL    NOT NULL,
  cost_method       TEXT    NOT NULL,  -- nama enum CostMethod, misal 'flat'
  wasteful_devices  TEXT    NOT NULL   -- nama perangkat boros dipisah koma
);

CREATE TABLE settings (
  user_id        INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  tariff_per_kwh REAL    NOT NULL CHECK (tariff_per_kwh > 0)
);
```

Catatan:
- Validasi utama ada di model (`InvalidDataError`). `CHECK` di tabel hanya jaring pengaman kedua.
- `DeviceType` disimpan sebagai nama enum (teks), dipetakan balik lewat `Device.create`.
- Guest tidak punya baris di tabel mana pun.
- `audit_records` cuma snapshot ringkas, bukan salinan seluruh hasil. Cukup untuk "hasil audit tersimpan" di PRD dan untuk Dashboard.

## 6. Package

| Package | Fungsi |
|---|---|
| `sqflite` | SQLite di Android |
| `sqflite_common_ffi` | SQLite di Windows desktop dan untuk unit test repository |
| `path` | Menyambung path file `wattwise.db` |
| `path_provider` | Folder penyimpanan database di Windows dan Android (`getApplicationSupportDirectory`). Jangan pakai `getDatabasesPath()` di aplikasi, hasilnya tidak cocok untuk app desktop |
| `crypto` | Hash SHA-256 untuk kata sandi (dengan salt acak per akun) |
| `flutter_localizations` (sdk: flutter) | Teks widget bawaan Flutter ikut bahasa (lihat bagian l10n). Paket bawaan SDK. Hanya di-import di `app/` dan `main.dart` |
| `material_ui` | Widget dan tema Material (dulu `package:flutter/material.dart`, sekarang paket resmi terpisah dari flutter.dev). Bawaan `flutter create`. Hanya di-import di `app/`, `ui/`, dan `main.dart` |
| `flutter_test` / `test` | Pengujian |

Kunci versi di `pubspec.yaml` (tulis versi persis, tanpa `^`, sesuai hasil `flutter pub get` yang sudah berjalan di semua laptop). `sqflite_common_ffi` versi 2.4 ke atas membawa SQLite lewat build hooks, jadi tidak perlu menyalin `sqlite3.dll`. Build hooks jalan lewat `flutter run`, `flutter test`, dan `flutter build`; jalankan salah satunya minimal sekali. Versi lama (di bawah 2.4) di mode release butuh `sqlite3.dll` di folder yang sama dengan `.exe`. Di `main.dart` untuk Windows: panggil `sqfliteFfiInit()` lalu set `databaseFactory = databaseFactoryFfi`. Jangan jalankan di web.

Soal hash: SHA-256 + salt cukup untuk prototype dan sudah memenuhi B7 (bukan teks asli). Di laporan tulis jujur bahwa produk sungguhan sebaiknya memakai algoritma lambat seperti bcrypt atau Argon2.

## 7. Rencana pengujian

| File tes | Yang dibuktikan |
|---|---|
| `device_test.dart` | Validasi watt/jam/hari melempar `InvalidDataError` dengan `ErrorCode` yang benar; rumus B1; `Device.create` untuk 6 jenis; `recommendation(strings)` beda tiap jenis, di kedua bahasa |
| `strings_test.dart` | Setiap `ErrorCode`, `DeviceType`, `CostMethod`, `WasteReason` punya teks tidak kosong di kedua bahasa; teks English ≠ Indonesia; `formatMoney(1444.70, decimals: 2)` = `Rp1,444.70` (en) dan `Rp1.444,70` (id); `formatMoney(450746.4)` = `Rp450,746` (en) dan `Rp450.746` (id); `parseNumber` menerima "1,5" dan "1.5", menolak "abc" dan "1.444,70" |
| `household_test.dart` | `totalKwh`, `shareOf`, `copy` tidak berbagi objek dengan aslinya |
| `electricity_calculator_test.dart` | Data contoh 7.6: total 312 kWh, sekitar Rp450.746, AC sekitar Rp312.055; ganti strategi tanpa ubah kode lain; strategi progresif untuk 312 kWh = sekitar Rp491.198 |
| `waste_detector_test.dart` | Data contoh: hanya AC boros; aturan porsi mati jika perangkat < 3; aturan jam; kulkas tidak kena aturan jam; batas pas: porsi tepat 30% ditandai, jam tepat sama dengan batas tidak ditandai |
| `what_if_simulator_test.dart` | Skenario 1-3 di 7.7 (48 kWh, 6 kWh, 2,4 kWh); rupiah dibandingkan dengan toleransi Rp1 (`closeTo(..., 1)`), karena angka tampil dibulatkan sendiri-sendiri; household asli tidak berubah (B6) |
| `auth_service_test.dart` | Email unik (B8), login salah → `LoginFailedError`, hash ≠ kata sandi asli (B7), kata sandi 7 karakter ditolak dan 8 karakter diterima (`invalidPassword`, B9), login dengan kata sandi pendek tidak diperiksa panjangnya |
| `sqlite_*_test.dart` | CRUD lewat database in-memory; data bertahan setelah tutup dan buka lagi; error dibungkus `DatabaseError`; snapshot audit tersimpan dan terbaca (termasuk `cost_method`) |
| `audit_service_test.dart` | Guest tidak menulis ke audit repository; `buildReport` tidak menyimpan apa pun; Member menyimpan snapshot hanya setelah `saveReport` |
| `scheduler_service_test.dart` | Hanya `AC` dan `WashingMachine` dapat saran; kulkas, kipas, lampu tidak |
| `settings_service_test.dart` | Tarif ≤ 0 melempar `InvalidDataError`; belum pernah diubah → nilai awal |
| `sqlite_settings_repository_test.dart` | Tarif Member bertahan setelah tutup dan buka lagi |
| `device_service_test.dart` | Data valid tersimpan lewat repository; data tidak valid melempar `InvalidDataError` dan tidak tersimpan (F1); `loadSample()` memuat 5 perangkat |
| `theme_contrast_test.dart` | Pasangan warna di `DESIGN.md` 2.2, termasuk `heroGradientEnd` (teks ≥ 4,5, garis dan bar ≥ 3,0), lolos di tema light dan dark, dihitung dari `theme.dart` |
| `app_container_test.dart` | `reconfigure` dengan tarif baru mengubah biaya; ganti `CostMethod` ke progresif mengubah biaya 312 kWh menjadi sekitar Rp491.198 tanpa mengubah kode lain |

Semua tes bisa dijalankan dengan `flutter test`. Tes di `models` dan `services` juga bisa dengan `dart test` karena tidak meng-import Flutter.

Pakai `toStringAsFixed` atau `closeTo` untuk membandingkan angka desimal, jangan `==`.

## 8. Urutan slice dan file-nya (bahan untuk PLAN.md)

| Slice | Isi | File utama | Lolos jika |
|---|---|---|---|
| S0 | Setup | `pubspec.yaml`, `main.dart` | Jendela kosong jalan di semua laptop, SQLite FFI siap |
| S1 | Model + exception + l10n | `models/*` (termasuk `schedulable.dart`, karena `AC` dan `WashingMachine` meng-implementasinya), `exceptions/*`, `l10n/*` (teks untuk model dan error dulu, teks UI menyusul di S6), `core/defaults.dart` | `device_test`, `household_test`, `strings_test` lolos |
| S2 | Hitung kWh dan biaya | `cost_strategy`, `flat_rate`, `block_rate`, `electricity_calculator`, `sample_data` | `electricity_calculator_test` lolos |
| S3 | Database + repository + service dasar | `app_database`, `*_repository`, `auth_service`, `password_hasher`, `sha256_password_hasher`, `device_service`, `settings_service` | `sqlite_*_test`, `auth_service_test`, `device_service_test`, `settings_service_test` lolos |
| S4 | Waste Detector + rekomendasi + audit + saran jadwal | `waste_rules`, `waste_detector`, `audit_service`, `scheduler_service`, `schedule_suggestion` | `waste_detector_test`, `audit_service_test`, `scheduler_service_test` lolos |
| S5 | What-If | `scenario`, `what_if_simulator` | `what_if_simulator_test` lolos |
| S6 | UI 5 layar | `app/*`, `ui/*` | Alur demo penuh jalan dengan data sungguhan; ubah tarif dan ganti Cost method di Dashboard mengubah angka; ganti bahasa mengubah semua teks termasuk dialog error; ganti mode terang/gelap mengubah semua layar; setiap kunci teks di `DESIGN.md` bagian 9 ada di kedua `AppStrings`; `app_container_test` dan `theme_contrast_test` lolos |
| S7 | Tes, rapikan, demo | semua | Semua tes hijau, laporan, PPT, video |

S6 dipecah menjadi S6a sampai S6g di `PLAN.md` supaya bisa dicek satu per satu. Tiap slice satu commit git. S1 jadi lebih berat karena `l10n`. Kalau kepepet, isi `IndonesianStrings` dengan teks sementara dulu (wajib ada supaya compile), lalu rapikan di S6.

## 9. Aturan untuk agen (akan diringkas di AGENTS.md)

- Folder `models`, `exceptions`, `services`, `l10n` dilarang meng-import Flutter atau sqflite.
- Service hanya bergantung pada kelas abstrak repository, dirakit di `AppContainer`.
- Dilarang menaruh rumus atau angka ambang/tarif di UI dan di dalam logika. Angka hanya di `defaults.dart`.
- File yang sudah ditandai Stabil tidak boleh diubah tanpa izin.
- Tiap slice harus punya tes yang lolos sebelum lanjut.
- Tarif dan metode hitung hanya diubah lewat `AppState` → `AppContainer.reconfigure`. Layar tidak membuat strategi sendiri.
- Semua teks yang tampil di UI lewat `AppStrings`, tersedia di English dan Indonesia. Dilarang string tampilan di layar, `models`, `exceptions`, dan `services`. Teks baru wajib ditulis di kedua bahasa sekaligus.
- Warna, radius, dan ukuran font hanya di `ui/theme.dart`. Layar dan widget memakai `Theme.of(context)`. Desain mengikuti `DESIGN.md`.
- Layar memakai komponen di `ui/widgets` (daftar di `DESIGN.md` bagian 5). Warna amber hanya untuk perangkat boros. Jangan menyalin kode HTML atau CSS dari Stitch, desain dari Stitch hanya referensi visual.
- Gambar hanya lewat `Image.asset` dari `assets/images/` (didaftarkan di `pubspec.yaml`), tanpa package tambahan. Setiap gambar dicatat di `assets/images/CREDITS.md`. Jangan menaruh teks di atas gambar.

## 10. Keputusan yang perlu dicek kelompok

1. **Strategi kedua (`BlockRateCostStrategy`)**: dibuat supaya Strategy tidak jadi klaim kosong. Angka blok (200 kWh, pengali 1,25) asumsi demo, bukan data PLN, sudah ditetapkan di PRD 7.8. Strategi dipilih pengguna lewat dropdown Cost method di Dashboard.
2. **Tabel `audit_records`**: PRD bilang "hasil audit disimpan", jadi ditambah. Kalau terlalu berat untuk prototype, hapus tabel dan class `AuditRepository`.
3. **Tarif disimpan** ke tabel `settings` untuk Member. Guest hanya di memori. Pesan error "Tariff must be greater than 0." sudah ada di PRD bagian 5.
4. **Guest** memakai `InMemoryDeviceRepository`, sesuai PRD 7.5.
5. **State management**: `ChangeNotifier` bawaan, tanpa package tambahan.
6. **Hash kata sandi**: SHA-256 + salt (lihat catatan di bagian 6).
7. **Izin dosen**: sudah dikonfirmasi, dosen membebaskan bahasa dan framework (PRD bagian 11).
8. **`Schedulable` + `SchedulerService`** dimasukkan atas permintaan kelompok. PRD sudah disinkronkan: jadi F6, tampil sebagai bagian di Audit Results, teks saran di PRD 7.9, tanpa klaim penghematan angka.
9. **Tarif dan metode hitung** berubah lewat `AppState` → `AppContainer.reconfigure` (bagian 3.6). Hanya tarif yang disimpan, metode balik ke Flat saat app dibuka lagi.
10. **Dua bahasa** (English default, Indonesia): lewat `AppStrings` abstrak dengan dua implementasi, bukan ARB. Pilihan tidak disimpan. Teks Indonesia asumsi kelompok (PRD 7.10).
11. **Desain dan tema**: hijau sage, mode terang dan gelap (mengikuti sistem, tidak disimpan), detail di `DESIGN.md`. Audit disimpan hanya lewat tombol **Save audit** (Member), supaya riwayat tidak penuh oleh setiap kali layar dibuka. Navigasi responsif (bar bawah < 720, rail ≥ 720, isi satu kolom maksimal 720) dan tombol Sign out di Dashboard (konfirmasi untuk Guest).
