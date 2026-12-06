# Riwayat Perubahan

Format mengikuti [Keep a Changelog](https://keepachangelog.com/id-ID/1.1.0/).

## [1.0.0] - 2026-12-06

Rilis pertama untuk presentasi UAS. APK ada di halaman Releases.

### Ditambahkan
- Anggota bisa mengembalikan barang dari tab Riwayat (tombol **Kembalikan Barang**); admin mengecek barangnya lalu menekan **Konfirmasi Kembali**.
- Dashboard admin menampilkan jumlah pengembalian yang menunggu dicek.
- Pengingat di beranda anggota bila ada barang yang lewat batas kembali.
- Aturan Firestore: anggota hanya boleh mengisi `return_requested_at` pada pinjaman miliknya yang berstatus `approved`.
- Upload gambar barang dari galeri (disimpan sebagai base64, maksimal 600 KB).

### Diubah
- Tampilan baru: header bergradasi, kartu dan kolom isian membulat, badge status berikon, dan halaman detail barang dengan gambar besar.
- Login, registrasi, beranda, profil, detail barang, dan dashboard admin didesain ulang.

### Diperbaiki
- Stok dicek ulang di dalam transaksi saat admin menyetujui pengajuan.

## [0.3.0] - 2026-11-30

- Fitur inti selesai: katalog dan filter, pengajuan pinjaman, persetujuan dan penolakan, konfirmasi pengembalian, riwayat, kelola barang, dashboard admin, lupa password.
- Firestore rules dan 2 indeks gabungan untuk `borrowings`.
- Unit test dan widget test.

## [0.1.0] - 2026-11-17

- Inisialisasi repo, rancangan UI, skema Firestore, dan pembagian tugas.
