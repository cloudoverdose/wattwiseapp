# PRD — WattWise

Status: **Stabil**. Ubah hanya dengan izin kelompok.
Mata kuliah: Pemrograman Berorientasi Objek (UAS). Bahasa: **Dart**. Framework: **Flutter**.
Bentuk hasil akhir: **prototype untuk demo**. Bahasa tampilan aplikasi: **dua bahasa, English (default) dan Indonesia**, pengguna bisa pindah kapan saja.
Arsitektur: lihat `ARCHITECTURE.md`. Revisi 9 Des 2026: disinkronkan dengan `ARCHITECTURE.md` (Scheduler jadi fitur, strategi biaya kedua, tarif tersimpan, riwayat audit). Revisi 9 Des 2026 (2): tambah dua bahasa tampilan (English dan Indonesia), lihat 7.10. Revisi 9 Des 2026 (3): mode terang dan gelap, tombol Save audit, lihat 7.11 dan `DESIGN.md`. Revisi 9 Des 2026 (4): `DESIGN.md` selesai. Tambah tombol Sign out, cara kerja tombol tema, format tanggal, dan aturan Load sample data. Revisi 9 Des 2026 (5): aturan B9 (kata sandi minimal 8 karakter) dan catatan pembulatan What-If. Revisi 9 Des 2026 (6): aturan gambar di desain (ungu tidak dipakai, gradasi dan gambar boleh, sumber gambar dicatat).

## 1. Masalah

Rumah tangga tidak tahu perangkat listrik mana yang paling boros dan berapa biayanya per bulan. Tagihan listrik hanya menunjukkan total, bukan rincian per perangkat.

## 2. Pengguna

- **Guest**: coba aplikasi tanpa akun. Data tidak disimpan permanen.
- **Member**: daftar dan masuk. Data perangkat dan hasil audit disimpan.

## 3. Ruang lingkup

WattWise adalah aplikasi **Audit Energi Rumah Tangga berbasis aturan** (bukan AI). Semua hasil berasal dari rumus dan ambang batas, bukan model pembelajaran mesin.

### Status dan bahasa

- **Prototype untuk demo.** Fokusnya alur utama jalan mulus dari awal sampai akhir, bukan produk siap rilis. Tetap memakai SQLite dan logika sungguhan, bukan data palsu di layar.
- **Aplikasi dua bahasa: English (default) dan Indonesia.** Semua teks bawaan aplikasi ada di kedua bahasa: label, tombol, judul layar, dialog error, nama jenis perangkat, rekomendasi, dan saran jadwal. Aturan lengkap di 7.10. Dokumen (PRD, DESIGN, dan lainnya) tetap berbahasa Indonesia.
- Nama class, method, dan variabel di kode memakai bahasa Inggris.

Data konsumsi berasal dari input pengguna (daya, jam pakai, hari pakai) dan data simulasi. Tidak ada server online dan tidak ada integrasi API PLN.

## 4. Aturan bisnis

| Kode | Aturan |
|---|---|
| B1 | kWh per perangkat per bulan = watt × jam per hari × hari per bulan ÷ 1000 |
| B2 | Biaya dihitung lewat metode hitung yang bisa dipilih (Strategy), metode awal flat. Metode dipakai pada **total kWh rumah**, biaya per perangkat = total biaya × porsi perangkat. Untuk metode flat hasilnya sama dengan kWh × tarif. Metode ada di bagian 7.8 |
| B3 | Tarif listrik adalah nilai yang bisa diubah, harus lebih dari 0. Nilai awal ada di bagian 7. Member: tarif tersimpan per akun. Guest: hanya di memori, balik ke nilai awal saat app dibuka lagi. Cek tarif resmi PLN terbaru sebelum masuk laporan |
| B4 | Perangkat ditandai boros jika porsi konsumsinya terhadap total kWh **mencapai atau melewati** ambang (≥), atau jam pakai per hari **melebihi** batas jenisnya (>). Nilai ada di bagian 7. **Ambang = asumsi kelompok** |
| B5 | Rekomendasi berbeda untuk tiap jenis perangkat (polymorphism) |
| B6 | Simulasi What-If tidak boleh mengubah data asli |
| B7 | Kata sandi disimpan sebagai hash, bukan teks asli |
| B8 | Email harus unik |
| B9 | Kata sandi saat daftar minimal 8 karakter. Tidak ada aturan huruf besar atau simbol. Login tidak memeriksa panjang |

## 5. Validasi dan error

Pesan dialog tampil dalam bahasa yang sedang dipilih (English atau Indonesia).

| Kondisi | Exception (kode) | Pesan English | Pesan Indonesia |
|---|---|---|---|
| Watt ≤ 0 | `InvalidDataError` (`invalidPower`) | Power must be greater than 0 watts. | Daya harus lebih dari 0 watt. |
| Jam pakai < 0 atau > 24 | `InvalidDataError` (`invalidHours`) | Hours per day must be between 0 and 24. | Jam pakai per hari harus antara 0 dan 24. |
| Hari pakai < 0 atau > 31 | `InvalidDataError` (`invalidDays`) | Days per month must be between 0 and 31. | Hari pakai per bulan harus antara 0 dan 31. |
| Tarif ≤ 0 | `InvalidDataError` (`invalidTariff`) | Tariff must be greater than 0. | Tarif harus lebih dari 0. |
| Kata sandi kurang dari 8 karakter saat daftar | `InvalidDataError` (`invalidPassword`) | Password must be at least 8 characters. | Kata sandi minimal 8 karakter. |
| Email sudah terdaftar | `EmailAlreadyRegisteredError` | This email is already registered. | Email ini sudah terdaftar. |
| Email atau kata sandi salah | `LoginFailedError` | Incorrect email or password. | Email atau kata sandi salah. |
| Database gagal diakses | `DatabaseError` | Could not access the database. Please try again. | Tidak bisa mengakses database. Silakan coba lagi. |

## 6. Fitur dan kriteria selesai

### Fitur inti

**F1. Manajemen Perangkat**
- Tambah, ubah, hapus perangkat (jenis, nama, watt, jam/hari, hari/bulan).
- Selesai jika: data valid tersimpan ke database dan masih ada setelah aplikasi ditutup lalu dibuka lagi.
- Selesai jika: data tidak valid menampilkan dialog error dan tidak tersimpan.

**F2. Perhitungan Konsumsi dan Biaya**
- Hitung kWh dan biaya tiap perangkat dan total rumah.
- Selesai jika: hasil sesuai rumus B1 dan B2, dibuktikan dengan unit test.
- Selesai jika: metode hitung bisa diganti tanpa mengubah kode layar, dibuktikan dengan dua metode (flat dan progresif, bagian 7.8) dan unit test.
- Pengguna bisa mengubah tarif (harus lebih dari 0, B3) dan memilih metode hitung (Flat atau Progressive) lewat dropdown **Cost method** di Dashboard.

**F3. Energy Waste Detector**
- Tandai perangkat yang terindikasi boros sesuai B4.
- Selesai jika: perangkat di atas ambang ditandai, yang di bawah ambang tidak, dibuktikan dengan unit test.

**F4. Rekomendasi Penghematan**
- Tiap jenis perangkat memberi saran sendiri (contoh: AC → suhu dan jam pakai, kulkas → karet pintu dan isi).
- Selesai jika: minimal 3 jenis perangkat punya rekomendasi berbeda.

**F5. What-If Energy Simulator**
- Pengguna ubah skenario (contoh: AC dipakai 2 jam lebih sedikit per hari), sistem hitung selisih kWh dan biaya.
- Selesai jika: selisih benar, dan data asli di database tidak berubah (B6).

**F6. Smart Energy Scheduler (Saran Jadwal)**
- Beri saran waktu pemakaian untuk perangkat yang pemakaiannya bisa digeser: **AC** dan **Washing Machine**. Kulkas, kipas, dan lampu tidak.
- Tampil sebagai bagian di layar Audit Results, bukan layar baru. Teks saran ada di 7.9.
- Tanpa klaim angka penghematan.
- Selesai jika: hanya AC dan Washing Machine yang dapat saran, dibuktikan dengan unit test.

### Pendukung

- **P1. Akun lokal**: daftar, masuk Guest atau Member, kata sandi ter-hash, minimal 8 karakter saat daftar (B9).
- **P2. Penyimpanan**: SQLite. Tabel: `users`, `devices`, `audit_records`, `settings` (detail di `ARCHITECTURE.md` bagian 5).
- **P3. Pengujian**: unit test untuk model, service, dan repository.
- **P4. Riwayat audit**: untuk Member, tiap kali menekan tombol **Save audit** di layar Audit Results, ringkasan disimpan (total kWh, total biaya, tarif, metode hitung, nama perangkat boros). Bukan salinan seluruh hasil. Dashboard menampilkan audit tersimpan terakhir. Guest tidak melihat tombol ini.
- **P5. Dua bahasa**: English dan Indonesia, bisa diganti kapan saja dari layar Login dan Dashboard (7.10).
- **P6. Mode terang dan gelap**: semua layar punya dua tema, hijau sebagai warna utama (7.11).

### Tambahan (hanya jika waktu cukup)

Ekspor CSV, Budget, notifikasi, simulasi panel surya. (Smart Energy Scheduler sudah pindah ke F6.)

## 7. Nilai awal

Semua angka di bagian ini adalah **nilai awal yang bisa diubah**. Simpan sebagai konstanta atau pengaturan, jangan ditulis langsung di dalam logika.

### 7.1 Tarif

| Item | Nilai |
|---|---|
| Tarif awal | **Rp1.444,70 per kWh** |
| Dasar | Golongan rumah tangga nonsubsidi R-1/TR 1.300 VA dan 2.200 VA |
| Berlaku | Triwulan IV 2026, sampai 31 Des 2026. Tarif Jan-Mar 2027 belum diumumkan per akhir Nov 2026 |
| Status | Angka dari pemberitaan media. **Cek ke situs resmi PLN atau ESDM sebelum masuk laporan** |

Pengguna boleh mengganti tarif di aplikasi (contoh: golongan 900 VA = Rp1.352, golongan 3.500 VA ke atas = Rp1.699,53).

### 7.2 Jenis perangkat (6)

| Label English | Label Indonesia | Kelas | Daya contoh | Batas jam/hari (aturan jam B4) |
|---|---|---|---|---|
| Air Conditioner | AC | `AC` | 800 W | 8 jam |
| Refrigerator | Kulkas | `Refrigerator` | 100 W | tidak dipakai (menyala 24 jam itu normal) |
| Washing Machine | Mesin Cuci | `WashingMachine` | 400 W | 2 jam |
| Fan | Kipas Angin | `Fan` | 50 W | 12 jam |
| Lamp | Lampu | `Lamp` | 10 W | 12 jam |
| Other | Lainnya | `OtherDevice` | diisi pengguna | 12 jam |

Daya contoh hanya nilai isian awal di form, pengguna bisa mengubahnya. Semua angka ini asumsi kelompok.

### 7.3 Ambang boros (B4)

- **Aturan porsi**: perangkat boros jika konsumsinya **30% atau lebih** dari total kWh rumah. Aturan ini hanya dipakai jika perangkat ada **3 atau lebih**. Kalau kurang, satu perangkat selalu 100% dan jadi tidak berarti.
- **Aturan jam**: perangkat boros jika jam pakai per hari melebihi batas jenisnya (tabel 7.2).
- Perangkat boros jika **salah satu** aturan terpenuhi.

### 7.4 Rekomendasi per jenis (B5)

Teks ini tampil di aplikasi, jadi tersedia dalam dua bahasa.

| Jenis | English | Indonesia |
|---|---|---|
| Air Conditioner | Set the temperature to 24-26 °C and reduce usage hours. Clean the filter regularly. | Atur suhu di 24-26 °C dan kurangi jam pemakaian. Bersihkan filter secara rutin. |
| Refrigerator | Check the door seal and avoid overfilling. Do not store hot food inside. | Periksa karet pintu dan jangan diisi terlalu penuh. Jangan simpan makanan panas di dalamnya. |
| Washing Machine | Run it with a full load and avoid washing too often. | Cuci dengan beban penuh dan hindari mencuci terlalu sering. |
| Fan | Turn it off when the room is empty. | Matikan saat ruangan kosong. |
| Lamp | Switch to LED bulbs and turn them off when not in use. | Ganti dengan lampu LED dan matikan saat tidak dipakai. |
| Other | Unplug it when not in use. | Cabut dari stopkontak saat tidak dipakai. |

### 7.5 Guest vs Member

| | Guest | Member |
|---|---|---|
| Akses 5 fitur | Ya | Ya |
| Data tersimpan di database | **Tidak**, hanya di memori selama aplikasi terbuka | **Ya**, per akun, tetap ada setelah aplikasi ditutup |
| Tarif | Hanya di memori, balik ke nilai awal saat app dibuka lagi | Tersimpan per akun |
| Riwayat audit | Tidak ada tombol Save audit, tidak disimpan | Ringkasan tersimpan lewat tombol Save audit (P4) |
| Pilihan metode hitung | Balik ke Flat saat app dibuka lagi | Balik ke Flat saat app dibuka lagi |
| Pilihan bahasa | Balik ke English saat app dibuka lagi | Balik ke English saat app dibuka lagi |
| Mode tampilan | Balik ke mengikuti sistem saat app dibuka lagi | Balik ke mengikuti sistem saat app dibuka lagi |
| Daftar akun | Bisa daftar kapan saja dari layar login | Sudah punya akun |

### 7.6 Data contoh (untuk demo dan unit test)

Tombol **"Load sample data"** memuat 5 perangkat berikut, tarif Rp1.444,70.

| Perangkat | Watt | Jam/hari | Hari/bulan | kWh/bulan |
|---|---|---|---|---|
| AC | 800 | 9 | 30 | 216 |
| Kulkas | 100 | 24 | 30 | 72 |
| Mesin cuci | 400 | 1 | 12 | 4,8 |
| Kipas angin | 50 | 8 | 30 | 12 |
| Lampu (total) | 40 | 6 | 30 | 7,2 |
| **Total** | | | | **312** |

Nama perangkat contoh diambil dari label jenis sesuai bahasa yang aktif saat tombol ditekan (misal "Air Conditioner" atau "AC", "Refrigerator" atau "Kulkas"). Nama tersimpan apa adanya dan tidak ikut berubah kalau bahasa diganti sesudahnya. Angkanya sama di kedua bahasa. Jika sudah ada perangkat, tombol meminta konfirmasi lalu **mengganti semua perangkat lama** dengan 5 contoh ini.

Hasil yang diharapkan (dipakai sebagai unit test):
- Total biaya: sekitar **Rp450.746**.
- Biaya AC: sekitar **Rp312.055**.
- Perangkat boros: **hanya AC** (porsi sekitar 69%, dan 9 jam melebihi batas 8 jam). Kulkas sekitar 23%, tidak boros.

### 7.7 Skenario What-If contoh

| # | Skenario | Hasil yang diharapkan (data contoh) |
|---|---|---|
| 1 | AC dipakai **2 jam lebih sedikit** per hari (9 jadi 7) | Hemat 48 kWh, sekitar Rp69.346 per bulan |
| 2 | Kipas angin dipakai 4 jam lebih sedikit per hari (8 jadi 4) | Hemat 6 kWh, sekitar Rp8.668 per bulan |
| 3 | Mesin cuci dipakai 6 hari lebih sedikit per bulan (12 jadi 6) | Hemat 2,4 kWh, sekitar Rp3.467 per bulan |

Selisih dihitung dari data awal. Data asli di database tidak berubah (B6).

Pembulatan: selisih dihitung dari nilai yang belum dibulatkan, lalu tiap angka dibulatkan sendiri saat tampil. Contoh skenario 1: sebelum Rp450.746, sesudah Rp381.401, hemat Rp69.346, padahal 450.746 dikurangi 381.401 = 69.345. Selisih Rp1 ini wajar dan sudah ditangani dengan kata "sekitar" di kalimat hemat. Unit test membandingkan rupiah dengan toleransi Rp1.

### 7.8 Metode hitung biaya (B2)

| Metode | Rumus | Status |
|---|---|---|
| Flat (**default**) | kWh × tarif | Sesuai tarif rumah tangga PLN |
| Progresif (blok) | kWh sampai **200** × tarif, kWh di atas 200 × (tarif × **1,25**) | **Asumsi demo**, bukan struktur resmi PLN. Tulis jujur di laporan sebagai strategi alternatif contoh |

- Contoh data 7.6 (312 kWh, tarif Rp1.444,70): flat sekitar **Rp450.746**, progresif sekitar **Rp491.198**.
- Metode default tetap flat, jadi semua angka di 7.6 dan 7.7 tidak berubah.
- Angka blok disimpan sebagai konstanta, bisa diganti kelompok.
- Pengguna memilih metode lewat dropdown **Cost method** di Dashboard (label English: Flat rate, Progressive blocks. Label Indonesia: Tarif flat, Blok progresif). Pilihan tidak disimpan, balik ke Flat saat app dibuka lagi.

### 7.9 Saran jadwal (F6)

Teks tampil di aplikasi dalam dua bahasa. Isinya asumsi kelompok, tanpa angka penghematan.

| Jenis | English | Indonesia |
|---|---|---|
| Air Conditioner | Use it in the evening or at night when the room is cooler, and avoid the hottest hours of the day. | Gunakan di sore atau malam hari saat ruangan lebih sejuk, dan hindari jam terpanas. |
| Washing Machine | Wash during the day or on weekends in one batch instead of spreading loads across the week. | Cuci di siang hari atau akhir pekan sekaligus dalam satu kali, bukan menyebar sepanjang minggu. |
| Jenis lain | Tidak ada saran jadwal | Tidak ada saran jadwal |

### 7.10 Dua bahasa (P5)

| Hal | Aturan |
|---|---|
| Bahasa | **English** (default) dan **Indonesia** (nama di pemilih: "English" dan "Bahasa Indonesia", selalu ditulis dalam bahasanya sendiri) |
| Pemilih | Tombol di layar Login & Register dan di Dashboard. Ganti bahasa langsung mengubah semua teks tanpa mulai ulang aplikasi |
| Disimpan? | Tidak. Balik ke English saat app dibuka lagi (sama seperti metode hitung). Boleh disimpan nanti kalau ada waktu |
| Diterjemahkan | Judul layar, tombol, label form, dialog error, nama jenis perangkat, label metode hitung, alasan boros, rekomendasi, saran jadwal |
| Tidak diterjemahkan | Nama perangkat dan nama akun yang diketik pengguna, serta alamat email |
| Data | Bahasa tidak memengaruhi data. Jenis perangkat dan metode hitung disimpan sebagai kode (misal `ac`, `flat`), bukan teks, jadi ganti bahasa tidak merusak data |
| Format angka | English: `Rp1,444.70` dan `312.0 kWh`. Indonesia: `Rp1.444,70` dan `312,0 kWh`. Nilainya sama, hanya tampilannya. Total biaya dibulatkan tanpa desimal (`Rp450,746`), tarif 2 desimal, kWh 1 desimal |
| Format tanggal | `yyyy-MM-dd HH:mm` di kedua bahasa (contoh `2026-12-10 14:30`), tanpa package `intl` |
| Input angka | Kolom angka menerima titik atau koma sebagai pemisah desimal di kedua bahasa. Pemisah ribuan tidak diterima |
| Teks bawaan | Daftar lengkap teks UI di kedua bahasa ada di `DESIGN.md`. Teks error, rekomendasi, dan saran jadwal ada di 5, 7.4, dan 7.9 |

Teks Indonesia di dokumen ini adalah asumsi kelompok. Cek ejaan sebelum masuk laporan.

### 7.11 Mode terang dan gelap (P6)

| Hal | Aturan |
|---|---|
| Mode | Light dan Dark. Nilai awal **mengikuti pengaturan sistem** (Windows atau Android) |
| Pemilih | Satu tombol ikon di layar Login & Register dan di Dashboard. Ketukan pertama mengatur mode yang berlawanan dengan tampilan saat ini, ketukan berikutnya membalik lagi. Ganti mode langsung mengubah semua layar |
| Disimpan? | Tidak. Balik ke mengikuti sistem saat app dibuka lagi |
| Warna utama | Hijau dan putih, mengacu pada desain referensi kelompok. **Ungu tidak dipakai.** Gradasi, foto, dan ilustrasi boleh selama nadanya hijau dan putih. Nilai warna di `DESIGN.md` |
| Aturan | Kedua mode berlaku di semua 5 layar dan semua dialog. Teks harus tetap terbaca (kontras minimal 4.5:1), termasuk di atas gradasi. Penanda boros tidak boleh hanya berupa warna, harus ada ikon dan teks |

## 8. Layar (5)

| Judul layar (English) | Judul layar (Indonesia) | Isi |
|---|---|---|
| Login & Register | Masuk & Daftar | Masuk sebagai Guest atau Member, daftar akun, pilih bahasa, pilih mode terang/gelap |
| Dashboard | Dashboard | Ringkasan kWh, biaya bulan ini, perangkat paling boros, ubah tarif, pilih metode hitung, audit tersimpan terakhir (Member), pilih bahasa, pilih mode terang/gelap, tombol keluar (Sign out, Guest diminta konfirmasi karena datanya hilang) |
| Manage Devices | Kelola Perangkat | Tambah, ubah, hapus perangkat, Load sample data |
| Audit Results | Hasil Audit | Konsumsi per perangkat, penanda boros, rekomendasi, saran jadwal (F6), tombol Save audit (Member) |
| What-If Simulator | Simulasi What-If | Ubah jam pakai per hari dan hari pakai per bulan satu perangkat lewat stepper, hasil selisih langsung berubah |

Detail ada di `DESIGN.md`.

## 9. Batasan

- Data disimpan lokal di satu perangkat.
- Prototype: dua fitur nilai jual (Waste Detector dan What-If Simulator) wajib jalan penuh. Fitur tambahan boleh dilewati.
- Tombol "Load sample data" (Indonesia: "Muat data contoh") wajib ada supaya demo tidak perlu mengetik data satu per satu.
- Tidak ada teks UI yang hanya ada di satu bahasa. Teks baru wajib ditulis di kedua bahasa sekaligus.
- Target jalan: **Windows desktop atau Android**. Jangan target web, karena `sqflite` tidak jalan di web.
- Versi Flutter dan semua package dikunci di `pubspec.yaml`.
- Logika perhitungan terpisah dari UI supaya bisa diuji tanpa tampilan.
- Ilustrasi di desain wajib dicantumkan sumbernya jika bukan buatan sendiri. Gambar boleh dipakai (hero di Login, ilustrasi layar kosong). Setiap gambar disimpan di `assets/images/` dan sumbernya dicatat di `assets/images/CREDITS.md`: buatan sendiri, dibuat dengan alat AI atau Stitch (sebut alatnya), atau lisensi bebas dengan tautan. Logo digambar dengan widget Flutter, ikon dari Material Icons bawaan Flutter, font bawaan platform.
- Waste Detector dan What-If Simulator adalah nilai jual utama. Dua fitur ini harus paling rapi dan ditunjukkan di demo.

## 10. Di luar ruang lingkup

Integrasi API PLN, server online, AI atau machine learning, pembayaran, multi-pengguna online.

## 11. Asumsi dan keputusan

Sudah dikonfirmasi atau diputuskan:
- Dosen membebaskan bahasa dan framework, jadi Dart/Flutter boleh dipakai. `Ide_Proyek_UAS_OOP.pdf` hanya acuan, versi Python/Flet di dalamnya tidak dipakai.
- Panjang minimal kata sandi 8 karakter (B9) adalah konstanta `minPasswordLength` di `defaults.dart`.
- Tarif, ambang boros (30%, minimal 3 perangkat), batas jam per jenis, dan daya contoh di bagian 7 dipakai sebagai nilai awal prototype. Semuanya konstanta di `defaults.dart`, jadi mudah diganti. Khusus tarif: cek situs resmi PLN atau ESDM sebelum angkanya masuk laporan.
- Angka blok di 7.8 (200 kWh, pengali 1,25) dan teks saran jadwal di 7.9 ditetapkan sebagai asumsi demo. Di laporan ditulis jujur sebagai asumsi.
- Metode hitung dipilih lewat dropdown di Dashboard, bukan hanya lewat konfigurasi atau tes, supaya strategi kedua terlihat di demo.
- Aplikasi dua bahasa (English default, Indonesia). Pilihan bahasa tidak disimpan. Teks Indonesia adalah asumsi kelompok (7.10).
- Tampilan mengikuti `DESIGN.md`: hijau dan putih (ungu tidak dipakai, gradasi dan gambar boleh), mode terang dan gelap (mengikuti sistem, tidak disimpan). Audit hanya tersimpan saat Member menekan Save audit.
- Navigasi: bar bawah untuk lebar < 720, rail kiri untuk lebar ≥ 720. Isi satu kolom, lebar maksimal 720.
- Dashboard punya tombol Sign out. Guest diminta konfirmasi sebelum keluar karena datanya hilang.

Masih terbuka: tidak ada, selain pengecekan tarif resmi di atas.
