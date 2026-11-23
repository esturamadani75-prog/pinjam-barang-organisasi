# Laporan Progres Minggu 1 - Identifikasi Masalah dan Perancangan

Periode: 17-23 November 2026. Laporan lengkap (dengan gambar rancangan) dikumpulkan di SPADA. Ringkasan:

## Yang diselesaikan
- [x] Identifikasi masalah: pencatatan manual, stok tidak jelas, pengembalian sulit dipantau, riwayat tidak terpusat
- [x] Target pengguna: anggota dan admin/pengurus Himpunan Mahasiswa Prodi Pendidikan Informatika
- [x] Tiga fitur utama: katalog & inventaris, pengajuan & persetujuan, pengembalian & riwayat
- [x] Rancangan antarmuka 9 halaman ([docs/design](../design/)) dan panduan gaya ([docs/design/README.md](../design/README.md))
- [x] Skema Firestore: `users`, `items`, `borrowings` dan indeks gabungan ([detail](../firestore-schema.md))
- [x] Pembagian tugas ([detail](../pembagian-tugas.md))
- [x] Repository GitHub, README awal, dan inisialisasi proyek Flutter

## Aktivitas GitHub Minggu 1

Rancangan dan dokumen awal disusun bersama, lalu diunggah melalui commit inisialisasi proyek oleh Hammam. Setelah itu setiap anggota menambahkan bagian yang menjadi tanggung jawabnya dari akun GitHub masing-masing. Mulai Minggu 2 setiap anggota mendapat giliran hari sendiri untuk commit dan push ke `main` dari akunnya sendiri, sehingga tidak ada dua orang yang mengubah repo bersamaan.

<!-- Ganti blok di bawah dengan hasil perintah:
git log --since=2026-11-10 --format="%h %an %ad %s" --date=short
-->

```
[Isi: tempel hasil git log di sini]
```

| Anggota | Commit Minggu 1 |
|---|---|
| Estu | `Initial commit`, `docs: panduan gaya antarmuka dan pemetaan halaman` |
| Hammam | `chore: inisialisasi proyek Flutter` |
| Miko | `docs: tambah field purpose dan indeks query peminjaman` |
| Ramdhoni | `docs: perbarui laporan progres minggu 1` |

## Rencana Minggu 2 (24-30 November)
- Struktur proyek Flutter dan navigasi anggota
- Koneksi Firebase, autentikasi, dan pengalihan halaman sesuai role
- UI login, registrasi, beranda, katalog, form peminjaman, profil
- Dashboard admin dan daftar barang
- Pengujian awal, commit dan push bergiliran setiap hari
