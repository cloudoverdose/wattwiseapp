# DESIGN — WattWise

Status: **Stabil**. Ubah hanya dengan izin kelompok.
Acuan: `PRD.md` (fitur, teks, angka) dan `ARCHITECTURE.md` (widget, `theme.dart`, `AppStrings`).
Bahasa tampilan: English (default) dan Indonesia. Mode tampilan: terang dan gelap. Warna utama: hijau dan putih.
Kalau hasil Stitch berbeda dari dokumen ini, dokumen ini yang berlaku.

## 1. Arah desain

WattWise adalah kalkulator audit listrik. Layarnya menampilkan angka (kWh, rupiah, persen) dan satu keputusan per layar. Desain mengikuti itu: kartu besar berisi angka, daftar perangkat dengan bar porsi, dan satu tombol utama.

Dua screenshot referensi dipakai begini:

| Referensi | Diambil | Tidak diambil |
|---|---|---|
| Hijau (Home, Environment Control) | Kartu ringkasan hijau muda dengan sudut besar, tile statistik kecil, navigasi bawah berbentuk pil, banner hijau di akhir halaman, foto ruangan hijau untuk hero Login | Tombol ON/OFF perangkat, data kualitas udara dan suhu |
| Putih-ungu (Energy Usage) | Angka kWh besar di atas, daftar "Device Consumption" dengan bar persen, tab berbentuk pil, ilustrasi rumah (dalam nada hijau dan putih) untuk hero Login | Warna ungu, grafik batang per jam atau per hari, foto profil |

Alasan yang tidak diambil: WattWise tidak punya data per jam, tidak mengontrol perangkat, dan tidak membaca sensor. Layar tidak boleh menampilkan sesuatu yang tidak ada datanya.

Aturan visual:
- Palet hijau dan putih. **Ungu tidak dipakai.** Aksen lain hanya amber (perangkat boros) dan merah (error).
- Gradasi, foto, ilustrasi (termasuk 3D), bentuk dekoratif, dan bayangan lembut boleh dipakai sebagai aksen, selama warnanya hijau dan putih dan teks di atasnya lolos kontras (2.2 dan bagian 8).
- Rencana pemakaian: hero di Login, gradasi di kartu ringkasan, ilustrasi kecil di `empty_state` (opsional). Layar lain tetap datar supaya angka jadi pusat perhatian.
- Ikon fungsional: Material Icons Rounded bawaan Flutter.
- Font: font bawaan platform (Roboto di Android, Segoe UI di Windows). Tidak ada package font.
- Logo: kotak bulat hijau dengan ikon petir, digambar dengan widget Flutter.
- Gambar: setiap foto atau ilustrasi disimpan di `assets/images/` dan sumbernya dicatat di `assets/images/CREDITS.md`: buatan sendiri, dibuat dengan alat AI atau Stitch (sebut alatnya), atau lisensi bebas (tulis tautan dan lisensinya). Aturan ini dari PRD bagian 9.

## 2. Token desain

Semua token ada di `ui/theme.dart` dan tidak ditulis di tempat lain.

### 2.1 Warna

| Token | Light | Dark | Dipakai untuk |
|---|---|---|---|
| `bg` | `#F4F7F2` | `#0E1611` | Latar halaman |
| `surface` | `#FFFFFF` | `#162019` | Kartu, dialog, input |
| `surfaceAlt` | `#E7EFE3` | `#1F2D24` | Latar tile statistik, kolom disabled |
| `primary` | `#2E6B3E` | `#8CC99A` | Tombol utama, tab aktif, ikon aksen, bar normal |
| `onPrimary` | `#FFFFFF` | `#0A2312` | Teks di atas `primary` |
| `primaryContainer` | `#D6E8D2` | `#25402D` | Kartu ringkasan, ikon perangkat, banner hemat |
| `onPrimaryContainer` | `#17391F` | `#C9EBD1` | Teks di atas `primaryContainer` |
| `text` | `#18261C` | `#E5EEE7` | Teks utama |
| `textSecondary` | `#51635A` | `#A8BCAE` | Teks pendukung, label, satuan |
| `outline` | `#CBD6C8` | `#2F4036` | Garis tepi kartu, pembatas |
| `outlineStrong` | `#7C9482` | `#6F8A77` | Garis tepi input dan tombol outline |
| `barTrack` | `#DDE7D9` | `#2A3A2F` | Latar bar porsi |
| `warning` | `#8A4B00` | `#FFC86B` | Teks dan ikon penanda boros |
| `warningContainer` | `#FFF0D6` | `#3B2A0E` | Latar badge boros |
| `warningBar` | `#B45309` | `#F2A93B` | Bar porsi perangkat boros |
| `error` | `#B3261E` | `#F2B8B5` | Teks dan ikon error |
| `errorContainer` | `#FCE4E1` | `#442220` | Latar pesan error |
| `onErrorContainer` | `#7A1712` | `#FFDAD6` | Teks di atas `errorContainer` |
| `heroGradientEnd` | `#EAF3E6` | `#1B2E21` | Ujung gradasi kartu ringkasan. Pangkalnya `primaryContainer` |

Pemetaan ke Flutter: `bg` → `scaffoldBackgroundColor`, `surface` → `colorScheme.surface`, `surfaceAlt` → `colorScheme.surfaceContainerHighest`, `text` → `onSurface`, `textSecondary` → `onSurfaceVariant`, `outline` → `outlineVariant`, `outlineStrong` → `outline`. Token yang tidak punya slot (`barTrack`, `warning*`, `heroGradientEnd`) ada di `ThemeExtension` bernama `WattColors`. Kalau satu slot tidak ada di versi Flutter yang dikunci, pindahkan token itu ke `WattColors`.

### 2.2 Kontras (dihitung dengan rumus WCAG 2.x)

| Pasangan | Light | Dark | Syarat |
|---|---|---|---|
| `text` di `bg` | 14,58 | 15,52 | 4,5 |
| `text` di `surface` | 15,76 | 14,12 | 4,5 |
| `textSecondary` di `surface` | 6,40 | 8,34 | 4,5 |
| `textSecondary` di `surfaceAlt` | 5,44 | 7,18 | 4,5 |
| `textSecondary` di `primaryContainer` | 4,98 | 5,66 | 4,5 |
| `textSecondary` di `heroGradientEnd` | 5,62 | 7,17 | 4,5 |
| `onPrimaryContainer` di `heroGradientEnd` | 11,25 | 11,16 | 4,5 |
| `onPrimary` di `primary` | 6,39 | 8,67 | 4,5 |
| `onPrimaryContainer` di `primaryContainer` | 9,95 | 8,80 | 4,5 |
| `primary` di `surface` (teks tautan) | 6,39 | 8,72 | 4,5 |
| `warning` di `warningContainer` | 6,05 | 9,01 | 4,5 |
| `error` di `surface` | 6,54 | 9,80 | 4,5 |
| `onErrorContainer` di `errorContainer` | 8,84 | 10,87 | 4,5 |
| `outlineStrong` di `surface` (garis input) | 3,27 | 4,45 | 3,0 |
| `primary` di `barTrack` (bar normal) | 5,02 | 6,27 | 3,0 |
| `warningBar` di `barTrack` (bar boros) | 3,95 | 6,03 | 3,0 |

Semua pasangan lolos. Tes `theme_contrast_test.dart` menghitung ulang pasangan ini dari `theme.dart` dan gagal kalau ada yang turun di bawah syarat.

### 2.3 Tipografi

Panjang baris 1,4. Angka memakai `FontFeature.tabularFigures()` supaya kolom angka rata.

| Peran | Ukuran | Berat | Dipakai untuk |
|---|---|---|---|
| `display` | 40 | 700 | Angka kWh di kartu ringkasan |
| `headline` | 24 | 700 | Judul layar, sapaan, angka rupiah besar |
| `title` | 18 | 600 | Judul kartu, nama perangkat |
| `body` | 16 | 400 | Isi, isian form |
| `label` | 14 | 600 | Tombol, chip, badge, label navigasi |
| `caption` | 12 | 400 | Satuan, petunjuk, tanggal |

### 2.4 Jarak, sudut, gerak

| Token | Nilai |
|---|---|
| Jarak | 4, 8, 12, 16, 24, 32 |
| Padding halaman | 16 (lebar < 720), 24 (lebar ≥ 720) |
| Radius `sm` | 12 (input, chip kecil) |
| Radius `md` | 16 (tombol) |
| Radius `lg` | 24 (kartu, bottom sheet) |
| Radius `pill` | 999 (tab, badge, navigasi, bar) |
| Tinggi tombol | 52 |
| Target sentuh | minimal 48 × 48 |
| Bayangan kartu | Mode terang: blur 16, offset y 4, hitam 6%. Mode gelap: tanpa bayangan, garis `outline` yang membatasi |
| Gerak | 200 ms ease-out untuk tab dan dialog. Bar porsi tumbuh 400 ms saat pertama tampil. Tidak ada animasi yang berulang |

### 2.5 Ikon perangkat

| Jenis | Ikon (`Icons.*`) |
|---|---|
| Air Conditioner | `ac_unit_rounded` |
| Refrigerator | `kitchen_rounded` |
| Washing Machine | `local_laundry_service_rounded` |
| Fan | `air_rounded` |
| Lamp | `lightbulb_rounded` |
| Other | `power_rounded` |

Navigasi: Dashboard `space_dashboard_rounded`, Devices `devices_other_rounded`, Audit `fact_check_rounded`, What-If `trending_down_rounded`.

## 3. Tema dan bahasa

**Mode terang dan gelap**
- Nilai awal mengikuti sistem (`ThemeMode.system`).
- `theme_toggle` berupa satu tombol ikon. Ikon `dark_mode_rounded` tampil saat layar sedang terang, `light_mode_rounded` saat sedang gelap.
- Ketukan pertama mengatur mode eksplisit yang berlawanan dengan tampilan saat ini. Ketukan berikutnya membalik lagi.
- Tidak disimpan (PRD 7.11).

**Pemilih bahasa**
- Login & Register: kontrol dua segmen dengan teks penuh, **English** dan **Bahasa Indonesia**.
- Dashboard: tombol menu di header (ikon `translate_rounded` + kode `EN` atau `ID`). Menu berisi dua nama yang sama.
- Nama bahasa selalu ditulis dalam bahasanya sendiri dan tidak ikut diterjemahkan.
- Ganti bahasa langsung mengubah semua teks tanpa mulai ulang aplikasi. Tidak disimpan (PRD 7.10).

## 4. Kerangka dan navigasi

- `app_shell.dart` hanya membungkus empat layar setelah masuk: Dashboard, Manage Devices, Audit Results, What-If Simulator. Login berdiri sendiri tanpa navigasi.
- Lebar < 720: `NavigationBar` di bawah. Item aktif berbentuk pil `primary` berisi ikon dan label (mengikuti referensi hijau).
- Lebar ≥ 720: `NavigationRail` di kiri. Isi halaman di tengah dengan lebar maksimal 720.
- Isi selalu satu kolom, scroll vertikal. Tidak ada tata letak dua kolom.
- Header tiap layar: judul 24/700 di kiri, kontrol (bahasa, tema, keluar) di kanan.
- Tombol aksi utama yang menempel di bawah (Save audit, Add device) berada di atas navigasi dan tidak menutup isi daftar. Daftar diberi padding bawah 88.

## 5. Komponen

Semua komponen ada di `ui/widgets/`. Layar tidak menulis gaya sendiri.

| Widget | Isi dan gaya |
|---|---|
| `app_card` | `surface`, garis 1 px `outline`, radius 24, padding 16, bayangan lembut di mode terang (2.4). Varian `highlight`: gradasi diagonal dari `primaryContainer` ke `heroGradientEnd`, tanpa garis dan tanpa bayangan |
| `section_header` | Judul `title` di kiri, aksi teks opsional di kanan |
| `pill_tabs` | Dua atau lebih tab berbentuk pil. Aktif: `primary` dengan teks `onPrimary`. Tidak aktif: `surfaceAlt` dengan teks `text` |
| `primary_button` | Tiga varian. Filled: `primary`, teks `onPrimary`. Outlined: garis `outlineStrong`, teks `primary`. Text: tanpa latar. Tinggi 52, radius 16. Bisa menampilkan ikon di kiri dan status loading |
| `device_icon` | Kotak 44 × 44, radius 12, latar `primaryContainer`, ikon `primary` 24 px, sesuai jenis (2.5) |
| `share_bar` | Bar tinggi 8, radius pill, latar `barTrack`, isi `primary` atau `warningBar` (boros). Persen di kanan dalam `label`. Punya `Semantics` berisi nama, persen, dan status boros |
| `stat_tile` | Kotak `surfaceAlt`, radius 16, angka `headline` di atas, label `caption` di bawah |
| `waste_badge` | Pil `warningContainer`, ikon `warning_amber_rounded` dan teks "Wasteful" (`warning`). Ikon dan teks selalu muncul bersama, tidak pernah hanya warna |
| `empty_state` | Ikon 48 px dalam lingkaran `primaryContainer`, judul `title`, isi `body` di `textSecondary`, satu atau dua tombol. Ikon boleh diganti ilustrasi kecil (tinggi maksimal 120) kalau gambarnya ada |
| `error_dialog` | Judul "Error", isi `strings.errorMessage(code)`, satu tombol OK. Ikon `error_outline_rounded` berwarna `error` |
| `language_switcher` | Dua varian: segmen penuh (Login) dan tombol menu (header). Lihat bagian 3 |
| `theme_toggle` | Tombol ikon 48 × 48 dengan tooltip. Lihat bagian 3 |
| `stepper_field` | Label, nilai besar (`headline`) di tengah, tombol bulat − dan + di kedua sisi (mengikuti kontrol suhu di referensi hijau). Batas min dan maks mematikan tombol terkait. Di bawah nilai: "Current: 9" dalam `caption` |
| `hero_image` | Gambar hero Login: `Image.asset` dalam kotak radius 24, tinggi 200, `BoxFit.cover`, `excludeFromSemantics`. Tersembunyi saat keyboard terbuka atau tinggi layar < 640. Tanpa teks di atas gambar |
| `device_form_sheet` | Bottom sheet (lebar < 720) atau dialog (lebar ≥ 720) berisi form perangkat. Lihat 6.3 |

## 6. Layar

### 6.0 Splash

Tujuan: layar tunggu saat aplikasi menyiapkan AppDatabase dan AppContainer.

- Latar `background`. Di tengah: logo yang sama dengan Login (kotak 72 × 72, radius 24, `primary`, ikon `bolt_rounded` putih), di bawahnya "WattWise" (`headline`), lalu `CircularProgressIndicator` kecil.
- Tanpa teks lain. Splash tampil minimal 2 detik supaya logo terlihat jelas saat demo, lalu pindah ke Login. Kalau persiapan lebih lama dari 2 detik, splash menunggu persiapan selesai, tanpa tambahan jeda.
- Mengikuti mode terang/gelap sistem.
- Android: latar layar pembuka bawaan memakai warna `background` mode terang dan gelap, termasuk Android 12 ke atas, supaya tidak ada kilatan putih sebelum splash Flutter tampil.

### 6.1 Login & Register

Tujuan: masuk sebagai Member atau Guest dalam satu layar.

Susunan dari atas:
1. Baris atas: `theme_toggle` di kanan.
2. Logo (kotak 72 × 72, radius 24, `primary`, ikon `bolt_rounded` putih), nama "WattWise" (`headline`), tagline (`body`, `textSecondary`).
3. `hero_image`: ilustrasi atau foto rumah dengan tanaman, nada hijau dan putih, tanpa teks di atasnya.
4. `language_switcher` segmen penuh.
5. `pill_tabs`: Sign in | Register.
6. Form. Sign in: Email, Password. Register: Name, Email, Password.
7. `primary_button` filled: "Sign in" atau "Create account".
8. Pembatas "or".
9. `primary_button` outlined: "Continue as guest". Di bawahnya teks `caption`: Guest data is not saved after you close the app.

Perilaku:
- Hero tersembunyi saat keyboard terbuka atau tinggi layar < 640 supaya form tidak tertutup.
- Password punya tombol tampil dan sembunyi.
- Enter mengirim form. Fokus awal di kolom pertama.
- Kolom kosong: pesan `requiredField` di bawah kolom. Email tidak valid: `invalidEmail`.
- Error server (`LoginFailedError`, `EmailAlreadyRegisteredError`, `DatabaseError`): `error_dialog`.
- Tombol menampilkan loading selama proses dan mati agar tidak terkirim dua kali.
- Setelah berhasil: ke Dashboard.
- Tab Register menampilkan petunjuk `passwordHint` di bawah kolom Password. Kata sandi kurang dari 8 karakter menampilkan `error_dialog` (`invalidPassword`, PRD B9). Tab Sign in tidak memeriksa panjang.

### 6.2 Dashboard

Tujuan: satu pandangan tentang bulan ini, ditambah pengaturan biaya.

Susunan dari atas:
1. Header: "Hello, {name}" (Guest: "Hello, Guest"). Kanan: menu bahasa, `theme_toggle`, tombol keluar (`logout_rounded`).
2. Kartu ringkasan (`app_card` highlight): caption "This month", angka `display` "312.0 kWh", rupiah `headline` "Rp450,746", dua chip kecil: tarif ("Rp1,444.70/kWh") dan metode ("Flat rate").
3. Dua `stat_tile` berdampingan: Devices (jumlah), Wasteful (jumlah perangkat boros).
4. Kartu "Top consumer": `device_icon`, nama, "216.0 kWh · Rp312,055", `share_bar` boros 69%, `waste_badge`. Sumber: `AuditReport.mostWasteful`. Kalau tidak ada perangkat boros: ikon centang, teks "No wasteful devices found.".
5. Kartu "Cost settings": kolom Tariff (Rp per kWh), tombol "Update tariff", dropdown "Cost method" (Flat rate, Progressive blocks).
6. Kartu "Last saved audit" (hanya Member): tanggal, "312.0 kWh · Rp450,746", daftar nama perangkat boros. Kosong: "No saved audit yet. Save one from Audit Results.". Guest tidak melihat kartu ini.

Perilaku:
- Ubah tarif: validasi lewat `AppState.setTariff`. Tarif ≤ 0 menampilkan `error_dialog` dan kolom kembali ke nilai aktif. Berhasil: snackbar "Tariff updated.".
- Ganti Cost method langsung mengubah semua angka di layar (lewat `AppState.setCostMethod`).
- Keluar: Member langsung keluar. Guest melihat dialog konfirmasi karena datanya hilang.
- Tanpa perangkat: `empty_state` menggantikan kartu 2 sampai 4. Kartu 5 tetap tampil.

### 6.3 Manage Devices

Tujuan: tambah, ubah, hapus perangkat (F1).

Susunan dari atas:
1. Header: judul. Kanan: `primary_button` outlined kecil "Load sample data".
2. Daftar `app_card` per perangkat: `device_icon`, nama (`title`), ringkasan "800 W · 9 h/day · 30 days/month" (`caption`), di kanan "216.0 kWh" (`title`) dengan label "per month", lalu tombol ubah (`edit_rounded`) dan hapus (`delete_outline_rounded`).
3. Tombol `primary_button` filled "Add device" melayang di kanan bawah, di atas navigasi.

Form perangkat (`device_form_sheet`), urutan kolom:
1. Device type (dropdown, 6 jenis).
2. Device name.
3. Power (watts).
4. Hours per day.
5. Days per month.
6. Tombol Cancel dan Save.

Aturan form:
- Saat menambah, memilih jenis mengisi Power dengan `defaultWatt` dan Name dengan label jenis, selama kolom itu belum diubah pengguna. Jenis Other tidak mengisi Power.
- Saat mengubah, ganti jenis tidak menimpa kolom lain.
- Angka memakai `parseNumber` (titik atau koma). Teks bukan angka: `invalidNumber`. Hari pakai harus bilangan bulat, kalau tidak: `invalidNumber`.
- Di luar rentang: `error_dialog` dengan `InvalidDataError` (PRD bagian 5). Data tidak tersimpan dan form tetap terbuka.
- Hapus: dialog konfirmasi "Delete device?".
- Load sample data: kalau sudah ada perangkat, dialog konfirmasi "Load sample data?" karena semua perangkat lama diganti (`DeviceRepository.clear()` lalu 5 contoh). Kalau kosong, langsung dimuat.
- Tanpa perangkat: `empty_state` dengan tombol "Add device" dan "Load sample data".

### 6.4 Audit Results

Tujuan: lihat hasil hitung, penanda boros, rekomendasi, dan saran jadwal (F2 sampai F4, F6).

Susunan dari atas:
1. Header: judul.
2. Kartu ringkasan (highlight): tiga angka (kWh, rupiah, jumlah boros) dan satu baris `caption`: "Tariff Rp1,444.70/kWh · Flat rate".
3. Daftar perangkat, urut kWh terbesar dulu. Tiap kartu: `device_icon`, nama, "216.0 kWh · Rp312,055", `share_bar` dengan persen, `waste_badge` jika boros.
4. Perangkat boros menampilkan alasan di bawah bar, satu baris per alasan (`wasteReasonLabel`).
5. Bagian "Saving tips" di tiap kartu: baris yang bisa dibuka (ikon `lightbulb_rounded`) berisi rekomendasi jenis perangkat. Terbuka sejak awal untuk perangkat boros, tertutup untuk yang lain.
6. Bagian "Smart schedule" di bawah daftar, hanya tampil kalau ada perangkat AC atau Washing Machine. Satu kartu per perangkat: ikon `schedule_rounded`, nama, teks saran (PRD 7.9). Tanpa angka penghematan.
7. `primary_button` filled "Save audit" menempel di bawah. **Hanya Member.** Guest tidak melihatnya.

Perilaku:
- Menampilkan layar ini tidak menyimpan apa pun. Hanya tombol Save audit yang menyimpan, lalu snackbar "Audit saved.".
- Tanpa perangkat: `empty_state` dengan tombol "Add device" dan "Load sample data".

### 6.5 What-If Simulator

Tujuan: lihat selisih jika kebiasaan berubah, tanpa mengubah data (F5, B6).

Susunan dari atas:
1. Header: judul.
2. Dropdown "Choose a device". Nilai awal: perangkat boros terbesar, kalau tidak ada maka konsumen terbesar.
3. `stepper_field` "Hours per day" (0 sampai 24, langkah 0,5).
4. `stepper_field` "Days per month" (0 sampai 31, langkah 1).
5. Tombol teks "Reset".
6. Kartu hasil: dua kolom Before dan After. Baris pertama kWh total rumah, baris kedua rupiah total rumah.
7. Banner hemat (`primaryContainer`, ikon `eco_rounded`): "You would save about 48.0 kWh and Rp69,346 per month." Kalau nilai baru lebih besar dari nilai awal, banner memakai gaya `surfaceAlt` dan teks "This would use about … more per month.". Kalau tidak ada perubahan: "Change a value to see the savings.".
8. Catatan `caption`: "This is only a simulation. Your devices stay unchanged."

Perilaku:
- Hasil dihitung ulang tiap nilai berubah (`WhatIfSimulator.simulate`, sinkron, tanpa tombol Hitung).
- Angka tampil dibulatkan masing-masing, jadi selisih bisa beda Rp1 dari pengurangan dua angka yang tampil. Kalimat hemat memakai kata "about" untuk itu.
- Tanpa perangkat: `empty_state`.

## 7. Kondisi umum

| Kondisi | Tampilan |
|---|---|
| Memuat data | `CircularProgressIndicator` kecil di tengah area isi |
| Kosong | `empty_state` (6.2 sampai 6.5) |
| Error | `error_dialog`, form tidak ditutup |
| Berhasil tanpa dialog | `SnackBar` 3 detik di atas navigasi |
| Guest | Tidak ada kartu Last saved audit dan tombol Save audit. Dialog konfirmasi saat keluar |
| Teks panjang | Nama perangkat dipotong satu baris dengan elipsis di kartu. Teks lain membungkus ke baris berikutnya |
| Skala teks sistem hingga 1,3 | Tidak ada overflow. Tidak ada tinggi tetap pada kartu |

## 8. Aksesibilitas

- Kontras lolos (2.2) di kedua mode.
- Teks di atas gradasi diuji pada ujung yang paling berat (2.2). Jangan menaruh teks di atas foto atau ilustrasi.
- Penanda boros selalu memakai ikon dan teks, bukan warna saja (PRD 7.11).
- Target sentuh minimal 48 × 48.
- Cincin fokus 2 px `primary` terlihat di desktop. Urutan Tab mengikuti urutan visual.
- Setiap tombol ikon punya tooltip dan label semantik dari `AppStrings`.
- `share_bar` membaca "{nama}, {persen} dari total, boros" lewat `Semantics`.

## 9. Teks UI (English dan Indonesia)

Semua teks ini ada di `AppStrings` dan kedua implementasinya. Teks error ada di PRD bagian 5, label jenis di 7.2, rekomendasi di 7.4, metode hitung di 7.8, saran jadwal di 7.9. Tanda `{x}` berarti parameter, jadi teksnya method di `AppStrings`. Teks Indonesia adalah asumsi kelompok, cek ejaan sebelum masuk laporan.

### Umum

| Kunci | English | Indonesia |
|---|---|---|
| `appName` | WattWise | WattWise |
| `tagline` | Know where your electricity goes. | Ketahui ke mana listrikmu terpakai. |
| `buttonCancel` | Cancel | Batal |
| `buttonSave` | Save | Simpan |
| `buttonDelete` | Delete | Hapus |
| `buttonOk` | OK | OK |
| `dialogErrorTitle` | Error | Kesalahan |
| `requiredField` | This field is required. | Kolom ini wajib diisi. |
| `invalidNumber` | Enter a valid number. | Masukkan angka yang valid. |
| `invalidEmail` | Enter a valid email address. | Masukkan alamat email yang valid. |
| `tooltipLanguage` | Language | Bahasa |
| `tooltipToDark` | Switch to dark mode | Ganti ke mode gelap |
| `tooltipToLight` | Switch to light mode | Ganti ke mode terang |
| `buttonAddDevice` | Add device | Tambah perangkat |
| `buttonLoadSample` | Load sample data | Muat data contoh |
| `emptyDevicesTitle` | No devices yet | Belum ada perangkat |
| `emptyDevicesBody` | Add your first device or load sample data to see how it works. | Tambahkan perangkat pertamamu atau muat data contoh untuk mencoba. |
| `unitKwh` | kWh | kWh |
| `perMonth` | per month | per bulan |
| `sharePercent({pct})` | {pct}% of total | {pct}% dari total |

### Navigasi dan judul layar

| Kunci | English | Indonesia |
|---|---|---|
| `navDashboard` | Dashboard | Dashboard |
| `navDevices` | Devices | Perangkat |
| `navAudit` | Audit | Audit |
| `navWhatIf` | What-If | What-If |
| `titleManageDevices` | Manage Devices | Kelola Perangkat |
| `titleAuditResults` | Audit Results | Hasil Audit |
| `titleWhatIf` | What-If Simulator | Simulasi What-If |

### Login & Register

| Kunci | English | Indonesia |
|---|---|---|
| `tabSignIn` | Sign in | Masuk |
| `tabRegister` | Register | Daftar |
| `fieldName` | Name | Nama |
| `fieldEmail` | Email | Email |
| `fieldPassword` | Password | Kata sandi |
| `buttonSignIn` | Sign in | Masuk |
| `buttonCreateAccount` | Create account | Buat akun |
| `buttonContinueGuest` | Continue as guest | Lanjut sebagai Guest |
| `dividerOr` | or | atau |
| `guestNote` | Guest data is not saved after you close the app. | Data Guest tidak disimpan setelah aplikasi ditutup. |
| `passwordHint` | At least 8 characters. | Minimal 8 karakter. |
| `tooltipShowPassword` | Show password | Tampilkan kata sandi |
| `tooltipHidePassword` | Hide password | Sembunyikan kata sandi |

### Dashboard

| Kunci | English | Indonesia |
|---|---|---|
| `greeting({name})` | Hello, {name} | Halo, {name} |
| `guestName` | Guest | Guest |
| `tooltipSignOut` | Sign out | Keluar |
| `confirmSignOutTitle` | Sign out? | Keluar? |
| `confirmSignOutGuestBody` | Guest data is not saved and will be lost. | Data Guest tidak disimpan dan akan hilang. |
| `thisMonth` | This month | Bulan ini |
| `statDevices` | Devices | Perangkat |
| `statWasteful` | Wasteful | Boros |
| `topConsumer` | Top consumer | Paling boros |
| `noWastefulDevices` | No wasteful devices found. | Tidak ada perangkat boros. |
| `costSettings` | Cost settings | Pengaturan biaya |
| `fieldTariff` | Tariff (Rp per kWh) | Tarif (Rp per kWh) |
| `fieldCostMethod` | Cost method | Metode hitung |
| `buttonUpdateTariff` | Update tariff | Ubah tarif |
| `tariffUpdated` | Tariff updated. | Tarif diperbarui. |
| `lastSavedAudit` | Last saved audit | Audit tersimpan terakhir |
| `noSavedAudit` | No saved audit yet. Save one from Audit Results. | Belum ada audit tersimpan. Simpan dari layar Hasil Audit. |
| `wastefulDevicesLabel` | Wasteful devices | Perangkat boros |
| `noneLabel` | None | Tidak ada |

### Manage Devices

| Kunci | English | Indonesia |
|---|---|---|
| `dialogAddDevice` | Add device | Tambah perangkat |
| `dialogEditDevice` | Edit device | Ubah perangkat |
| `fieldDeviceType` | Device type | Jenis perangkat |
| `fieldDeviceName` | Device name | Nama perangkat |
| `fieldWatt` | Power (watts) | Daya (watt) |
| `fieldHours` | Hours per day | Jam pakai per hari |
| `fieldDays` | Days per month | Hari pakai per bulan |
| `deviceSummary({watt},{hours},{days})` | {watt} W · {hours} h/day · {days} days/month | {watt} W · {hours} jam/hari · {days} hari/bulan |
| `tooltipEdit` | Edit | Ubah |
| `tooltipDelete` | Delete | Hapus |
| `confirmDeleteTitle` | Delete device? | Hapus perangkat? |
| `confirmDeleteBody({name})` | "{name}" will be removed. | "{name}" akan dihapus. |
| `confirmSampleTitle` | Load sample data? | Muat data contoh? |
| `confirmSampleBody` | This replaces all current devices. | Ini akan mengganti semua perangkat saat ini. |
| `deviceSaved` | Device saved. | Perangkat disimpan. |
| `deviceDeleted` | Device deleted. | Perangkat dihapus. |
| `sampleLoaded` | Sample data loaded. | Data contoh dimuat. |

### Audit Results

| Kunci | English | Indonesia |
|---|---|---|
| `tariffLine({tariff},{method})` | Tariff {tariff}/kWh · {method} | Tarif {tariff}/kWh · {method} |
| `badgeWasteful` | Wasteful | Boros |
| `wasteReasonLabel(highShare)` | High share of total usage | Porsi pemakaian tinggi dari total |
| `wasteReasonLabel(overHours)` | Used longer than the recommended hours | Dipakai lebih lama dari jam yang disarankan |
| `tipsTitle` | Saving tips | Tips hemat |
| `scheduleTitle` | Smart schedule | Jadwal pintar |
| `scheduleSubtitle` | Suggested usage times for devices you can shift. | Saran waktu pakai untuk perangkat yang bisa digeser. |
| `buttonSaveAudit` | Save audit | Simpan audit |
| `auditSaved` | Audit saved. | Audit disimpan. |

### What-If Simulator

| Kunci | English | Indonesia |
|---|---|---|
| `chooseDevice` | Choose a device | Pilih perangkat |
| `currentValue({value})` | Current: {value} | Saat ini: {value} |
| `buttonReset` | Reset | Atur ulang |
| `resultBefore` | Before | Sebelum |
| `resultAfter` | After | Sesudah |
| `saveSentence({kwh},{money})` | You would save about {kwh} kWh and {money} per month. | Kamu bisa hemat sekitar {kwh} kWh dan {money} per bulan. |
| `extraSentence({kwh},{money})` | This would use about {kwh} kWh and {money} more per month. | Ini akan memakai sekitar {kwh} kWh dan {money} lebih banyak per bulan. |
| `whatIfHint` | Change a value to see the savings. | Ubah salah satu nilai untuk melihat penghematan. |
| `simulationNote` | This is only a simulation. Your devices stay unchanged. | Ini hanya simulasi. Data perangkatmu tidak berubah. |

### Format

- Tanggal dan jam: `yyyy-MM-dd HH:mm` di kedua bahasa (contoh `2026-12-10 14:30`), lewat `AppStrings.formatDateTime`. Tanpa package `intl`.
- Angka dan rupiah: PRD 7.10.

## 10. Prompt untuk Stitch

Stitch menghasilkan referensi visual. Kode Flutter tetap mengikuti dokumen ini, bukan HTML dari Stitch.

### 10.1 Cara pakai

1. Pilih target **Mobile** (390 × 844). Layout lebar (≥ 720) dibuat di Flutter, tidak di Stitch.
2. Kalau Stitch menerima gambar referensi, unggah screenshot hijau dan tambahkan "use as a layout and mood reference, keep our green and white palette, never purple". Kalau tidak, prompt di bawah sudah cukup.
3. Mulai dari Prompt 0, lalu satu prompt per layar. Satu layar per prompt, jangan digabung.
4. Setelah lima layar terang selesai, jalankan Prompt 6 untuk versi gelap.
5. Isi prompt memakai angka dari data contoh PRD 7.6, jadi hasilnya bisa dicocokkan dengan aplikasi saat demo.

Kenapa prompt ditulis begini: kata sifat seperti "modern", "clean", "premium" membuat Stitch memakai pola umum (warna acak, gradasi berlebih, ilustrasi generik). Prompt ini memberi hex, ukuran, urutan blok, isi teks nyata, dan satu larangan warna: ungu.

### Prompt 0: sistem visual

```
Design a mobile app called WattWise (390 x 844, Android). It audits household electricity use. The user enters appliances with watts and hours of use. The app shows kWh and rupiah cost per month, flags wasteful appliances, and simulates savings. It is a rule-based calculator, not a smart-home controller: no on/off switches, no live sensor data, no AI features, no charts over time.

Visual system:
- Page background #F4F7F2. Cards #FFFFFF with a 1px border #CBD6C8, 24px corner radius, and a very soft shadow.
- Primary green #2E6B3E. Soft green container #D6E8D2 with text #17391F. Body text #18261C. Secondary text #51635A.
- Amber is used only to mark wasteful appliances: text #8A4B00 on #FFF0D6, bar #B45309.
- Buttons: 52px high, 16px radius, filled #2E6B3E with white text. Outlined buttons use a 1px border #7C9482 and green text.
- Inputs: 12px radius, 1px border #7C9482, white fill, label above.
- Bottom navigation: 4 items inside a pill, selected item filled #2E6B3E with white icon and label.
- Icons: Material Rounded, 24px. Font: Roboto. Numbers use tabular figures.
- Type sizes: hero number 40px bold, screen title 24px bold, card title 18px semibold, body 16px, caption 12px.

Color rule: the palette is green and white. Never use purple. Do not add other accent colors, except the amber for wasteful appliances and red for error states.
Gradients in green and white tones, photos, illustrations (including 3D), and decorative shapes are allowed when they support the screen. Keep text readable: text must keep strong contrast against any gradient or image behind it, and no text sits directly on a photo.
Use only the text given in each screen prompt. No lorem ipsum or invented labels.

Acknowledge this style, then wait for the screen prompts.
```

### Prompt 1: Login & Register

```
Screen 1 of 5, Login & Register, using the WattWise visual system.

Top to bottom:
1. Top row: a round icon button with a moon icon, right aligned.
2. App mark: a 72px rounded square (#2E6B3E, 24px radius) with a white lightning bolt icon, centered. Below it "WattWise" (32px bold) and the line "Know where your electricity goes." (16px, secondary text).
3. A hero image, 200px tall with 24px corners, centered between the app mark and the language control: a bright home interior or house with plants, as an illustration or photo, in white and green tones, with no text on it.
4. A two-segment control: "English" (selected, filled #2E6B3E) and "Bahasa Indonesia".
5. A pill tab switch: "Sign in" (selected) and "Register".
6. Two fields: "Email" and "Password" (with a show-password eye icon).
7. A filled button "Sign in".
8. A divider with the word "or".
9. An outlined button "Continue as guest". Under it, a 12px caption: "Guest data is not saved after you close the app."

White and green only. Never use purple.
```

### Prompt 2: Dashboard

```
Screen 2 of 5, Dashboard, using the WattWise visual system. Bottom navigation with 4 items: Dashboard (selected), Devices, Audit, What-If.

Top to bottom:
1. Header: "Hello, Alex" (24px bold) on the left. On the right: a small menu button with a translate icon and "EN", a moon icon button, and a logout icon button.
2. Summary card, background a soft diagonal gradient from #D6E8D2 to #EAF3E6, no border, 24px radius: caption "This month", then "312.0 kWh" (40px bold), then "Rp450,746" (24px bold). Two small chips: "Rp1,444.70/kWh" and "Flat rate".
3. Two stat tiles side by side (background #E7EFE3, 16px radius): "5" with label "Devices", and "1" with label "Wasteful".
4. Card "Top consumer": a 44px rounded-square icon (snowflake, soft green background), "Air Conditioner", "216.0 kWh · Rp312,055", a progress bar at 69% in amber #B45309 on a #DDE7D9 track with the label "69% of total", and an amber badge with a warning icon and the word "Wasteful".
5. Card "Cost settings": an input labeled "Tariff (Rp per kWh)" with value "1,444.70", a filled button "Update tariff", and a dropdown labeled "Cost method" with value "Flat rate".
6. Card "Last saved audit": "2026-12-10 14:30", "312.0 kWh · Rp450,746", and the line "Wasteful devices: Air Conditioner".

Keep amber on item 4 only.
```

### Prompt 3: Manage Devices

```
Screen 3 of 5, Manage Devices, using the WattWise visual system. Bottom navigation: Devices selected.

Top to bottom:
1. Header: "Manage Devices" (24px bold). On the right, a small outlined button "Load sample data".
2. Five device cards, each with a 44px rounded-square icon on the left (soft green background, green icon), the device name (18px semibold), a 12px caption line, the monthly kWh on the right, and two icon buttons (edit, delete):
   - Air Conditioner: "800 W · 9 h/day · 30 days/month", "216.0 kWh"
   - Refrigerator: "100 W · 24 h/day · 30 days/month", "72.0 kWh"
   - Washing Machine: "400 W · 1 h/day · 12 days/month", "4.8 kWh"
   - Fan: "50 W · 8 h/day · 30 days/month", "12.0 kWh"
   - Lamp: "40 W · 6 h/day · 30 days/month", "7.2 kWh"
   Under each kWh value, the caption "per month".
3. A filled extended button "Add device" with a plus icon, floating at the bottom right above the navigation.

Also design a second frame: the "Add device" bottom sheet over a dimmed Devices screen. Fields in order: "Device type" (dropdown, value "Air Conditioner"), "Device name", "Power (watts)", "Hours per day", "Days per month". Two buttons at the bottom: "Cancel" (outlined) and "Save" (filled).
```

### Prompt 4: Audit Results

```
Screen 4 of 5, Audit Results, using the WattWise visual system. Bottom navigation: Audit selected.

Top to bottom:
1. Header: "Audit Results" (24px bold).
2. Summary card, background a soft diagonal gradient from #D6E8D2 to #EAF3E6: three numbers in a row, "312.0 kWh", "Rp450,746", "1 wasteful", each with a caption. Below them one caption line: "Tariff Rp1,444.70/kWh · Flat rate".
3. Device cards sorted by usage, largest first. Each has an icon, the name, "kWh · Rp" line, and a progress bar with a percent label:
   - Air Conditioner, "216.0 kWh · Rp312,055", 69% (amber bar), amber badge "Wasteful" with a warning icon. Under the bar, two lines with small warning icons: "High share of total usage" and "Used longer than the recommended hours". Below that, an expanded section "Saving tips" with a lightbulb icon and the text "Set the temperature to 24-26 °C and reduce usage hours. Clean the filter regularly."
   - Refrigerator, "72.0 kWh · Rp104,018", 23% (green bar), collapsed "Saving tips" row.
   - Fan, "12.0 kWh · Rp17,336", 4% (green bar), collapsed "Saving tips" row.
   - Lamp, "7.2 kWh · Rp10,402", 2% (green bar), collapsed "Saving tips" row.
   - Washing Machine, "4.8 kWh · Rp6,935", 2% (green bar), collapsed "Saving tips" row.
4. Section "Smart schedule" with the line "Suggested usage times for devices you can shift." Two cards with a clock icon: "Air Conditioner: Use it in the evening or at night when the room is cooler, and avoid the hottest hours of the day." and "Washing Machine: Wash during the day or on weekends in one batch instead of spreading loads across the week."
5. A filled button "Save audit", pinned above the bottom navigation.

Amber appears only on the Air Conditioner card.
```

### Prompt 5: What-If Simulator

```
Screen 5 of 5, What-If Simulator, using the WattWise visual system. Bottom navigation: What-If selected.

Top to bottom:
1. Header: "What-If Simulator" (24px bold).
2. A dropdown labeled "Choose a device", value "Air Conditioner".
3. A stepper card "Hours per day": large value "7" (24px bold) centered, a round minus button on the left and a round plus button on the right, caption "Current: 9".
4. A stepper card "Days per month": value "30", same controls, caption "Current: 30".
5. A text button "Reset".
6. Result card with two columns. Column "Before": "312.0 kWh" and "Rp450,746". Column "After": "264.0 kWh" and "Rp381,401".
7. A banner, background #D6E8D2, with a leaf icon: "You would save about 48.0 kWh and Rp69,346 per month."
8. A 12px caption: "This is only a simulation. Your devices stay unchanged."

No charts.
```

### Prompt 6: versi gelap

```
Create dark-mode versions of all five screens. Keep every layout, text, and size unchanged. Change only the colors:
- Page background #0E1611. Cards #162019 with a 1px border #2F4036 and no shadow.
- Primary #8CC99A. Text on filled primary buttons and the selected navigation item #0A2312.
- Soft container #25402D with text #C9EBD1. The summary card gradient runs from #25402D to #1B2E21. Stat tiles #1F2D24.
- Body text #E5EEE7. Secondary text #A8BCAE.
- Input borders and outlined buttons #6F8A77.
- Progress bar track #2A3A2F. Normal bars #8CC99A. Amber bar #F2A93B. Amber badge text #FFC86B on #3B2A0E.
No pure black, no pure white text, no purple.
```

### 10.2 Perbaikan yang sering perlu

| Masalah di hasil | Prompt perbaikan |
|---|---|
| Gradasi memakai warna selain hijau dan putih | `Gradients must use only the green and white tones from the palette.` |
| Muncul ungu | `Replace every purple element with #2E6B3E or #D6E8D2.` |
| Amber muncul di item normal | `Use amber only on the Air Conditioner card. All other bars and badges use green.` |
| Gambar bernuansa selain hijau dan putih | `Recolor the image in white and green tones.` |
| Teks di atas gambar sulit dibaca | `Move the text off the image onto a white card, or add a white overlay at 90% opacity behind it.` |
| Muncul grafik waktu atau tombol ON/OFF | `Remove the time chart and all on/off switches. This app only shows monthly totals.` |
| Teks berubah dari yang diminta | `Use exactly the text from the prompt. Do not add or rename any label.` |

## 11. Pemeriksaan sebelum desain dianggap selesai

- Lima layar terang dan lima layar gelap ada di Stitch.
- Tidak ada warna ungu. Aksen selain hijau hanya amber (perangkat boros) dan merah (error).
- Sumber setiap gambar tercatat di `assets/images/CREDITS.md`.
- Semua teks cocok dengan bagian 9 dan PRD.
- Nilai hex di Stitch sama dengan tabel 2.1.
- Setiap layar punya keadaan kosong (6.2 sampai 6.5).
