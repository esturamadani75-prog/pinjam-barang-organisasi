# Skenario dan Hasil Pengujian Fungsional

Pengujian 1: Minggu, 29 November 2026 di HP
Pengujian akhir: Selasa, 1 Desember 2026 di HP Android dengan dua akun (anggota dan admin) sekaligus.

Setiap skenario diuji oleh anggota yang bukan pembuat fiturnya. Bug yang ditemukan dicatat sebagai GitHub Issue berlabel `bug`, lalu nomornya ditulis di kolom Hasil.

Akun uji ada di `docs/seed-data.md` (tanpa password).

| No | Skenario | Langkah | Hasil yang diharapkan | Hasil | Status | Penguji |
|---|---|---|---|---|---|---|
| 1 | Registrasi dan login sesuai role | Daftar akun baru, masuk sebagai anggota, keluar, masuk sebagai admin | Dokumen `users` ber-role `member` terbentuk; anggota ke Beranda, admin ke Dashboard | Dokumen `users` role `member` tersimpan; redirect anggota & admin sesuai | Lulus | Ramdhoni |
| 2 | Login dengan password salah | Email terdaftar dan password salah | Pesan "Email atau password salah.", aplikasi tidak crash | Pesan "Email atau password salah." tampil, aplikasi tetap stabil | Lulus | Hammam |
| 3 | Ketersediaan barang | Bandingkan stok di katalog dengan Console, lalu ubah stok di Console | Angka sama dan katalog berubah tanpa restart | Jumlah stok sinkron dan katalog ter-update real-time tanpa restart | Lulus | Hammam |
| 4 | Pengajuan peminjaman | Pilih barang, isi jumlah, tanggal, keperluan, tekan Ajukan | Dokumen `borrowings` berstatus `pending`; tampil di tab Aktif anggota dan tab Menunggu admin | Data `borrowings` status `pending` masuk; tampil di tab Aktif & Menunggu | Lulus | Estu |
| 5 | Validasi pengajuan | Jumlah 0, jumlah melebihi stok, tanggal terbalik, lama pinjam lebih dari 7 hari, keperluan kosong, barang stok 0 | Semua ditolak dengan pesan; tombol Ajukan nonaktif untuk stok 0 | Semua input tidak valid ditolak dengan pesan; tombol Ajukan nonaktif saat stok 0 | Lulus | Estu |
| 6 | Persetujuan | Setujui pengajuan 2 unit untuk barang berstok 2, lalu setujui pengajuan lain untuk barang yang sama | Status Disetujui dan stok 0; persetujuan kedua gagal dengan pesan "Stok tidak cukup" | Pengajuan pertama Disetujui (stok 0); pengajuan kedua ditolak "Stok tidak cukup" | Lulus | Miko |
| 7 | Penolakan | Tolak dengan catatan; coba tolak tanpa catatan | Status Ditolak dan catatan tampil di riwayat anggota; tanpa catatan ditolak; stok tetap | Status Ditolak & catatan muncul di riwayat; tolak tanpa catatan gagal; stok tetap | Lulus | Miko |
| 8 | Pengembalian | Konfirmasi Kembali pada peminjaman berstatus Disetujui | Status Dikembalikan, `return_date` terisi, stok bertambah sebesar jumlah pinjaman | Status berubah Dikembalikan, `return_date` terisi, stok kembali bertambah | Lulus | Estu |
| 9 | Riwayat sesuai hak akses | Dua akun anggota dan satu admin membuka riwayat | Anggota hanya melihat miliknya; admin melihat semua | Akun anggota hanya memuat riwayat pribadi; admin memuat seluruh riwayat | Lulus | Hammam |
| 10 | Kelola inventaris | Tambah barang, ubah stok, hapus barang tanpa pinjaman aktif, hapus barang yang sedang dipinjam | Barang baru muncul di katalog; perubahan tersimpan; hapus berhasil; hapus barang dipinjam ditolak | Tambah, ubah, dan hapus barang normal berhasil; hapus barang dipinjam ditolak | Lulus | Hammam |
| 11 | Keamanan Firestore rules | Rules Playground: anggota mengubah `borrowings`, membuat pengajuan `approved`, mengubah `role` sendiri | Ketiganya ditolak | Seluruh percobaan manipulasi data/role di Rules Playground ditolak | Lulus | Ramdhoni |
| 12 | Dashboard admin | Bandingkan angka dashboard dengan jumlah dokumen di Console, lalu ajukan satu peminjaman baru | Angka sesuai; jumlah pengajuan menunggu bertambah 1 tanpa restart | Counter dashboard cocok dengan Console dan langsung +1 saat ada pengajuan baru | Lulus | Miko |
| 13 | Anggota mengembalikan barang | Anggota menekan Kembalikan Barang pada pinjaman Disetujui, lalu admin membuka tab Dipinjam dan menekan Konfirmasi Kembali | Anggota melihat "menunggu konfirmasi admin"; kartu itu naik ke atas di tab Dipinjam admin; angka "Menunggu cek kembali" di dashboard bertambah; setelah konfirmasi status Dikembalikan dan stok bertambah | Status menunggu tampil, kartu naik ke atas di admin, counter +1, konfirmasi update stok | Lulus | Ramdhoni |
| 14 | Keamanan pengembalian | Rules Playground: anggota mengisi `return_requested_at` milik orang lain, dan mengubah `status` miliknya sendiri | Keduanya ditolak | Ubah `return_requested_at` orang lain maupun `status` sendiri ditolak oleh rules | Lulus | Miko |


## Pengujian Otomatis

Jalankan `flutter test` dari root proyek.

| File | Yang diuji | Hasil |
|---|---|---|
| `test/widget_test.dart` | Halaman sementara | Lulus |
| `test/borrow_validator_test.dart` | Validasi jumlah, tanggal, lama pinjam, keperluan | Lulus |
| `test/models_test.dart` | Parsing `Item`, `Borrowing`, `AppUser` | Lulus |
| `test/widgets_test.dart` | `StatusBadge`, `ItemCard`, `EmptyState` | Lulus |