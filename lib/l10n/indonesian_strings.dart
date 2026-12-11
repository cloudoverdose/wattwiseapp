import '../exceptions/error_code.dart';
import '../models/cost_method.dart';
import '../models/device_type.dart';
import '../models/waste_finding.dart';
import 'app_strings.dart';

class IndonesianStrings extends AppStrings {
  const IndonesianStrings();

  @override
  String get thousandsSeparator => '.';

  @override
  String get decimalSeparator => ',';

  @override
  String deviceTypeLabel(DeviceType type) {
    switch (type) {
      case DeviceType.ac:
        return 'AC';
      case DeviceType.refrigerator:
        return 'Kulkas';
      case DeviceType.washingMachine:
        return 'Mesin Cuci';
      case DeviceType.fan:
        return 'Kipas Angin';
      case DeviceType.lamp:
        return 'Lampu';
      case DeviceType.other:
        return 'Lainnya';
    }
  }

  @override
  String costMethodLabel(CostMethod method) {
    switch (method) {
      case CostMethod.flat:
        return 'Tarif flat';
      case CostMethod.progressive:
        return 'Blok progresif';
    }
  }

  @override
  String wasteReasonLabel(WasteReason reason) {
    switch (reason) {
      case WasteReason.highShare:
        return 'Porsi pemakaian tinggi dari total';
      case WasteReason.overHours:
        return 'Dipakai lebih lama dari jam yang disarankan';
    }
  }

  @override
  String errorMessage(ErrorCode code) {
    switch (code) {
      case ErrorCode.invalidPower:
        return 'Daya harus lebih dari 0 watt.';
      case ErrorCode.invalidHours:
        return 'Jam pakai per hari harus antara 0 dan 24.';
      case ErrorCode.invalidDays:
        return 'Hari pakai per bulan harus antara 0 dan 31.';
      case ErrorCode.invalidTariff:
        return 'Tarif harus lebih dari 0.';
      case ErrorCode.invalidPassword:
        return 'Kata sandi minimal 8 karakter.';
      case ErrorCode.emailAlreadyRegistered:
        return 'Email ini sudah terdaftar.';
      case ErrorCode.loginFailed:
        return 'Email atau kata sandi salah.';
      case ErrorCode.databaseFailed:
        return 'Tidak bisa mengakses database. Silakan coba lagi.';
    }
  }

  @override
  String get adviceAc =>
      'Atur suhu di 24-26 °C dan kurangi jam pemakaian. '
      'Bersihkan filter secara rutin.';

  @override
  String get adviceRefrigerator =>
      'Periksa karet pintu dan jangan diisi terlalu penuh. '
      'Jangan simpan makanan panas di dalamnya.';

  @override
  String get adviceWashingMachine =>
      'Cuci dengan beban penuh dan hindari mencuci terlalu sering.';

  @override
  String get adviceFan => 'Matikan saat ruangan kosong.';

  @override
  String get adviceLamp =>
      'Ganti dengan lampu LED dan matikan saat tidak dipakai.';

  @override
  String get adviceOther => 'Cabut dari stopkontak saat tidak dipakai.';

  @override
  String get scheduleAc =>
      'Gunakan di sore atau malam hari saat ruangan lebih sejuk, '
      'dan hindari jam terpanas.';

  @override
  String get scheduleWashingMachine =>
      'Cuci di siang hari atau akhir pekan sekaligus dalam satu kali, '
      'bukan menyebar sepanjang minggu.';

  @override
  String get appName => 'WattWise';

  @override
  String get buttonOk => 'OK';

  @override
  String get dialogErrorTitle => 'Kesalahan';

  @override
  String get tooltipLanguage => 'Bahasa';

  @override
  String get tooltipToDark => 'Ganti ke mode gelap';

  @override
  String get tooltipToLight => 'Ganti ke mode terang';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navDevices => 'Perangkat';

  @override
  String get navAudit => 'Audit';

  @override
  String get navWhatIf => 'What-If';

  @override
  String get titleManageDevices => 'Kelola Perangkat';

  @override
  String get titleAuditResults => 'Hasil Audit';

  @override
  String get titleWhatIf => 'Simulasi What-If';

  @override
  String get tagline => 'Ketahui ke mana listrikmu terpakai.';

  @override
  String get requiredField => 'Kolom ini wajib diisi.';

  @override
  String get invalidEmail => 'Masukkan alamat email yang valid.';

  @override
  String get tabSignIn => 'Masuk';

  @override
  String get tabRegister => 'Daftar';

  @override
  String get fieldName => 'Nama';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Kata sandi';

  @override
  String get buttonSignIn => 'Masuk';

  @override
  String get buttonCreateAccount => 'Buat akun';

  @override
  String get buttonContinueGuest => 'Lanjut sebagai Guest';

  @override
  String get dividerOr => 'atau';

  @override
  String get guestNote => 'Data Guest tidak disimpan setelah aplikasi ditutup.';

  @override
  String get passwordHint => 'Minimal 8 karakter.';

  @override
  String get tooltipShowPassword => 'Tampilkan kata sandi';

  @override
  String get tooltipHidePassword => 'Sembunyikan kata sandi';

  @override
  String get tooltipSignOut => 'Keluar';

  @override
  String get buttonCancel => 'Batal';

  @override
  String get buttonSave => 'Simpan';

  @override
  String get buttonDelete => 'Hapus';

  @override
  String get invalidNumber => 'Masukkan angka yang valid.';

  @override
  String get buttonAddDevice => 'Tambah perangkat';

  @override
  String get buttonLoadSample => 'Muat data contoh';

  @override
  String get emptyDevicesTitle => 'Belum ada perangkat';

  @override
  String get emptyDevicesBody =>
      'Tambahkan perangkat pertamamu atau muat data contoh untuk mencoba.';

  @override
  String get unitKwh => 'kWh';

  @override
  String get perMonth => 'per bulan';

  @override
  String get dialogAddDevice => 'Tambah perangkat';

  @override
  String get dialogEditDevice => 'Ubah perangkat';

  @override
  String get fieldDeviceType => 'Jenis perangkat';

  @override
  String get fieldDeviceName => 'Nama perangkat';

  @override
  String get fieldWatt => 'Daya (watt)';

  @override
  String get fieldHours => 'Jam pakai per hari';

  @override
  String get fieldDays => 'Hari pakai per bulan';

  @override
  String deviceSummary(String watt, String hours, String days) =>
      '$watt W · $hours jam/hari · $days hari/bulan';

  @override
  String get tooltipEdit => 'Ubah';

  @override
  String get tooltipDelete => 'Hapus';

  @override
  String get confirmDeleteTitle => 'Hapus perangkat?';

  @override
  String confirmDeleteBody(String name) => '"$name" akan dihapus.';

  @override
  String get confirmSampleTitle => 'Muat data contoh?';

  @override
  String get confirmSampleBody => 'Ini akan mengganti semua perangkat saat ini.';

  @override
  String get deviceSaved => 'Perangkat disimpan.';

  @override
  String get deviceDeleted => 'Perangkat dihapus.';

  @override
  String get sampleLoaded => 'Data contoh dimuat.';

  @override
  String sharePercent(int pct) => '$pct% dari total';

  @override
  String get statWasteful => 'Boros';

  @override
  String tariffLine(String tariff, String method) =>
      'Tarif $tariff/kWh · $method';

  @override
  String get badgeWasteful => 'Boros';

  @override
  String get tipsTitle => 'Tips hemat';

  @override
  String get scheduleTitle => 'Jadwal pintar';

  @override
  String get scheduleSubtitle =>
      'Saran waktu pakai untuk perangkat yang bisa digeser.';

  @override
  String get buttonSaveAudit => 'Simpan audit';

  @override
  String get auditSaved => 'Audit disimpan.';

  @override
  String greeting(String name) => 'Halo, $name';

  @override
  String get guestName => 'Guest';

  @override
  String get confirmSignOutTitle => 'Keluar?';

  @override
  String get confirmSignOutGuestBody =>
      'Data Guest tidak disimpan dan akan hilang.';

  @override
  String get thisMonth => 'Bulan ini';

  @override
  String get statDevices => 'Perangkat';

  @override
  String get topConsumer => 'Paling boros';

  @override
  String get noWastefulDevices => 'Tidak ada perangkat boros.';

  @override
  String get costSettings => 'Pengaturan biaya';

  @override
  String get fieldTariff => 'Tarif (Rp per kWh)';

  @override
  String get fieldCostMethod => 'Metode hitung';

  @override
  String get buttonUpdateTariff => 'Ubah tarif';

  @override
  String get tariffUpdated => 'Tarif diperbarui.';

  @override
  String get lastSavedAudit => 'Audit tersimpan terakhir';

  @override
  String get noSavedAudit =>
      'Belum ada audit tersimpan. Simpan dari layar Hasil Audit.';

  @override
  String get wastefulDevicesLabel => 'Perangkat boros';

  @override
  String get noneLabel => 'Tidak ada';

  @override
  String get chooseDevice => 'Pilih perangkat';

  @override
  String currentValue(String value) => 'Saat ini: $value';

  @override
  String get buttonReset => 'Atur ulang';

  @override
  String get resultBefore => 'Sebelum';

  @override
  String get resultAfter => 'Sesudah';

  @override
  String saveSentence(String kwh, String money) =>
      'Kamu bisa hemat sekitar $kwh kWh dan $money per bulan.';

  @override
  String extraSentence(String kwh, String money) =>
      'Ini akan memakai sekitar $kwh kWh dan $money lebih banyak per bulan.';

  @override
  String get whatIfHint => 'Ubah salah satu nilai untuk melihat penghematan.';

  @override
  String get simulationNote =>
      'Ini hanya simulasi. Data perangkatmu tidak berubah.';
}
