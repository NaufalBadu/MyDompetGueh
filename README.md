# DompetKos

Aplikasi Android (Flutter, SQLite, tanpa backend) untuk membantu anak kos mengatur uang agar cukup sampai kiriman berikutnya.

Setiap tahap dikerjakan satu per satu: selesaikan, tes, commit, baru lanjut.

## A. Fondasi

| Tahap | Isi | Selesai kalau | Status |
|---|---|---|---|
| 1 | Proyek Flutter, dependensi, struktur folder | APK kosong terpasang di HP | proses |
| 2 | Tema Premium Dark, font, warna | Semua warna diambil dari tema | belum |
| 3 | Komponen bersama: tombol, kartu, input, tampilan kosong | Tampil konsisten di halaman contoh | belum |
| 4 | Format rupiah dan tanggal | Lolos unit test | belum |
| 5 | Database: tabel, foreign key, migrasi, kategori bawaan | Data tersimpan setelah aplikasi ditutup | belum |
| 6 | Model dan repository | Simpan dan baca data lolos tes | belum |

## B. Awal pemakaian

| Tahap | Isi | Selesai kalau | Status |
|---|---|---|---|
| 7 | Splash screen dan ikon aplikasi | Logo tampil saat dibuka | belum |
| 8 | Onboarding 3 halaman | Hanya muncul sekali | belum |
| 9 | Pengaturan awal dan periode pertama, dengan validasi | Input salah ditolak dengan pesan jelas | belum |
| 10 | Navigasi bawah 5 menu | Pindah halaman lancar | belum |

## C. Fitur inti

| Tahap | Isi | Selesai kalau | Status |
|---|---|---|---|
| 11 | Tambah transaksi | Saldo berubah sesuai nominal | belum |
| 12 | Detail, edit, hapus transaksi | Ada konfirmasi hapus, saldo ikut berubah | belum |
| 13 | Beranda: saldo, sisa hari, transaksi terakhir | Data sesuai database | belum |
| 14 | Tagihan: tambah, edit, hapus, jatuh tempo | Daftar terurut menurut jatuh tempo | belum |
| 15 | Bayar tagihan secara atomik | Sekali bayar, satu transaksi | belum |
| 16 | Jatah harian dan dana aman | Lolos unit test, termasuk kasus minus dan hari terakhir | belum |
| 17 | Peringatan boros, rata-rata, prediksi uang bertahan | Warna status berubah dengan benar | belum |
| 18 | Riwayat dan pencarian | Transaksi mudah ditemukan | belum |
| 19 | Filter jenis, kategori, tanggal, periode | Filter bisa digabung | belum |
| 20 | Mulai periode baru | Saldo lama terbawa, kiriman tidak terhitung dua kali | belum |
| 21 | Riwayat periode | Data periode lama tidak berubah | belum |

## D. Statistik dan pengaturan

| Tahap | Isi | Selesai kalau | Status |
|---|---|---|---|
| 22 | Ringkasan dan grafik kategori | Angka sama dengan riwayat | belum |
| 23 | Grafik harian dan perbandingan periode | Benar walau datanya masih sedikit | belum |
| 24 | Profil dan kelola kategori | Kategori terpakai tidak bisa dihapus | belum |
| 25 | Backup dan impor JSON | Data kembali utuh setelah dipulihkan | belum |
| 26 | Ekspor CSV | File terbuka di spreadsheet | belum |
| 27 | Hapus seluruh data | Ada konfirmasi dua kali | belum |

## E. Nilai tambah

| Tahap | Isi | Selesai kalau | Status |
|---|---|---|---|
| 28 | Target tabungan | Progres tampil benar | belum |
| 29 | Batas pengeluaran per kategori | Peringatan muncul saat mendekati batas | belum |
| 30 | Notifikasi tagihan dan pengingat catat | Muncul di HP asli | belum |
| 31 | Kalender keuangan | Transaksi tampil per tanggal | belum |
| 32 | Patungan dan utang teman | Status lunas tersimpan | belum |

## F. Penyempurnaan

| Tahap | Isi | Selesai kalau | Status |
|---|---|---|---|
| 33 | Animasi halus, tampilan kosong, pesan error | Tidak ada halaman polos atau membingungkan | belum |
| 34 | Cek layar kecil, keyboard, ukuran huruf besar | Tidak ada tampilan terpotong | belum |
| 35 | Pengujian menyeluruh dan perbaikan bug | Semua skenario uji lolos | belum |
| 36 | Build APK rilis dan uji di HP | APK rilis jalan tanpa internet | belum |
| 37 | README, laporan, persiapan demo | Siap dipresentasikan | belum |

## Aturan perhitungan

- Saldo = saldo awal + pemasukan - pengeluaran
- Dana aman = saldo - tagihan belum dibayar
- Jatah hari ini = (dana aman + pengeluaran harian hari ini) / sisa hari
- Pembayaran tagihan (transaksi yang punya `bill_id`) tidak masuk pengeluaran harian dan rata-rata
- Kiriman baru masuk ke saldo awal periode, tidak dicatat lagi sebagai pemasukan
- Sisa hari 0 atau kurang: jangan membagi, tampilkan status periode
- Dana aman minus: tampilkan "dana kurang"

## Cara mendapatkan APK

Setiap push ke `main` otomatis dibuild di tab **Actions**. Buka hasil build yang berhasil, unduh **dompetkos-apk** di bagian Artifacts, ekstrak, lalu pasang di HP.

## Menjalankan di laptop

```bash
flutter create --platforms=android --org id.dompetkos --project-name dompetkos .
flutter pub get
flutter run
```
