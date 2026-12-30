# Skenario uji DompetKos

Isi kolom Hasil dengan **lolos** atau catat bug-nya. Kolom Di Edge: "tidak"
berarti fitur itu hanya bisa diuji di Android.

| No | Skenario | Hasil yang diharapkan | Di Edge | Hasil |
|---|---|---|---|---|
| 1 | Buka pertama kali | Onboarding, lalu pengaturan awal | ya | |
| 2 | Simpan pengaturan awal dengan isian kosong | Ditolak dengan pesan jelas | ya | |
| 3 | Isi saldo 1.500.000, kiriman 30 hari lagi | Beranda menampilkan saldo dan jatah harian | ya | |
| 4 | Tambah pengeluaran 25.000 | Saldo jadi 1.475.000, jatah hari ini tidak menyusut | ya | |
| 5 | Edit lalu hapus transaksi | Ada konfirmasi, saldo ikut berubah | ya | |
| 6 | Tambah tagihan 500.000 lalu bayar | Satu transaksi tercatat, tagihan lunas | ya | |
| 7 | Belanja jauh melebihi jatah | Status berubah Waspada atau Boros | ya | |
| 8 | Cari dan filter di Riwayat | Hasil sesuai, filter bisa digabung | ya | |
| 9 | Mulai periode baru | Saldo terbawa, periode lama tidak bisa diubah | ya | |
| 10 | Statistik | Angka sama dengan Riwayat | ya | |
| 11 | Kalender | Transaksi tampil di tanggal yang benar | ya | |
| 12 | Batas kategori 100.000, belanja 85.000 | Muncul peringatan | ya | |
| 13 | Target tabungan: nabung dan ambil | Progres benar, tidak bisa minus | ya | |
| 14 | Patungan 100.000 dengan 2 teman, tandai lunas | Masing-masing 33.333, status tersimpan | ya | |
| 15 | Hapus kategori yang sedang dipakai | Ditolak | ya | |
| 16 | Tutup lalu buka lagi aplikasi | Data tetap ada | tidak | |
| 17 | Cadangkan, hapus satu transaksi, pulihkan | Data kembali utuh | tidak | |
| 18 | Ekspor CSV dan buka di spreadsheet | Kolom dan nominal benar | tidak | |
| 19 | Notifikasi: coba dan pengingat terjadwal | Muncul di HP | tidak | |
| 20 | Daftar, login, unggah, pulihkan cadangan online | Data kembali utuh | tidak | |
| 21 | Cadangan online saat server mati | Pesan jelas, aplikasi tetap bisa dipakai | tidak | |
| 22 | Hapus seluruh data | Dua konfirmasi, akun online ikut keluar | ya | |
| 23 | Huruf HP diperbesar, keyboard terbuka | Tidak ada tampilan terpotong | tidak | |
