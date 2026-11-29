# Skenario dan Hasil Pengujian Fungsional

Pengujian 1: Minggu, 29 November 2026 di **[Isi: emulator/HP, versi Android]**.
Pengujian akhir: Selasa, 1 Desember 2026 di HP Android **[Isi: merek, versi Android]** dengan dua akun (anggota dan admin) sekaligus.

Setiap skenario diuji oleh anggota yang **bukan** pembuat fiturnya. Bug yang ditemukan dicatat sebagai GitHub Issue berlabel `bug`, lalu nomornya ditulis di kolom Hasil.

Akun uji ada di `docs/seed-data.md` (tanpa password).

| No | Skenario | Langkah | Hasil yang diharapkan | Hasil | Status | Penguji |
|---|---|---|---|---|---|---|
| 1 | Registrasi dan login sesuai role | Daftar akun baru, masuk sebagai anggota, keluar, masuk sebagai admin | Dokumen `users` ber-role `member` terbentuk; anggota ke Beranda, admin ke Dashboard | | | Ramdhoni |
| 2 | Login dengan password salah | Email terdaftar dan password salah | Pesan "Email atau password salah.", aplikasi tidak crash | | | Hammam |
| 3 | Ketersediaan barang | Bandingkan stok di katalog dengan Console, lalu ubah stok di Console | Angka sama dan katalog berubah tanpa restart | | | Hammam |
| 4 | Pengajuan peminjaman | Pilih barang, isi jumlah, tanggal, keperluan, tekan Ajukan | Dokumen `borrowings` berstatus `pending`; tampil di tab Aktif anggota dan tab Menunggu admin | | | Estu |
| 5 | Validasi pengajuan | Jumlah 0, jumlah melebihi stok, tanggal terbalik, lama pinjam lebih dari 7 hari, keperluan kosong, barang stok 0 | Semua ditolak dengan pesan; tombol Ajukan nonaktif untuk stok 0 | | | Estu |
| 6 | Persetujuan | Setujui pengajuan 2 unit untuk barang berstok 2, lalu setujui pengajuan lain untuk barang yang sama | Status Disetujui dan stok 0; persetujuan kedua gagal dengan pesan "Stok tidak cukup" | | | Miko |
| 7 | Penolakan | Tolak dengan catatan; coba tolak tanpa catatan | Status Ditolak dan catatan tampil di riwayat anggota; tanpa catatan ditolak; stok tetap | | | Miko |
| 8 | Pengembalian | Konfirmasi Kembali pada peminjaman berstatus Disetujui | Status Dikembalikan, `return_date` terisi, stok bertambah sebesar jumlah pinjaman | | | Estu |
| 9 | Riwayat sesuai hak akses | Dua akun anggota dan satu admin membuka riwayat | Anggota hanya melihat miliknya; admin melihat semua | | | Hammam |
| 10 | Kelola inventaris | Tambah barang, ubah stok, hapus barang tanpa pinjaman aktif, hapus barang yang sedang dipinjam | Barang baru muncul di katalog; perubahan tersimpan; hapus berhasil; hapus barang dipinjam ditolak | | | Hammam |
| 11 | Keamanan Firestore rules | Rules Playground: anggota mengubah `borrowings`, membuat pengajuan `approved`, mengubah `role` sendiri | Ketiganya ditolak | | | Ramdhoni |
| 12 | Dashboard admin | Bandingkan angka dashboard dengan jumlah dokumen di Console, lalu ajukan satu peminjaman baru | Angka sesuai; jumlah pengajuan menunggu bertambah 1 tanpa restart | | | Miko |

Isi kolom **Status** dengan `Lulus`, `Gagal`, atau `Lulus setelah perbaikan (#nomor issue)`.

## Pengujian Otomatis

Jalankan `flutter test` dari root proyek.

| File | Yang diuji | Hasil |
|---|---|---|
| `test/widget_test.dart` | Halaman sementara | |
| `test/borrow_validator_test.dart` | Validasi jumlah, tanggal, lama pinjam, keperluan | |
| `test/models_test.dart` | Parsing `Item`, `Borrowing`, `AppUser` | |
| `test/widgets_test.dart` | `StatusBadge`, `ItemCard`, `EmptyState` | |
