# Panduan Gaya Antarmuka ORGLOAN

Panduan ini menjadi acuan saat rancangan di folder ini diubah menjadi kode Flutter, supaya semua halaman terlihat seragam walaupun dikerjakan anggota yang berbeda.

## Pemetaan Rancangan ke Kode

| Rancangan | File Dart | Pemilik |
|---|---|---|
| `01-login.png` | `lib/screens/auth/login_screen.dart`, `register_screen.dart` | Estu |
| `02-beranda-anggota.png` | `lib/screens/member/home_screen.dart` | Estu |
| `03-katalog-barang.png` | `lib/screens/member/catalog_screen.dart` | Estu |
| `04-detail-barang.png` | `lib/screens/member/item_detail_screen.dart` | Estu |
| `05-form-peminjaman.png` | `lib/screens/member/borrow_form_screen.dart` | Hammam |
| `06-riwayat-peminjaman.png` | `lib/screens/member/my_borrowings_screen.dart` | Hammam |
| `07-dashboard-admin.png` | `lib/screens/admin/admin_dashboard_screen.dart` | Ramdhoni |
| `08-kelola-barang.png` | `lib/screens/admin/manage_items_screen.dart`, `item_form_screen.dart` | Ramdhoni |
| `09-kelola-peminjaman.png` | `lib/screens/admin/manage_borrowings_screen.dart` | Ramdhoni |

## Warna

| Nama | Kode | Dipakai untuk |
|---|---|---|
| Biru utama | `#2F6BC6` | Seed `ColorScheme`, tombol utama, menu aktif |
| Biru tua | `#14284B` | Judul halaman dan teks penting |
| Latar | `#F7F9FC` | Latar belakang halaman |
| Menunggu | `#E08A00` | Status `pending` |
| Disetujui | `#1E8E5A` | Status `approved` |
| Ditolak | `#D14343` | Status `rejected`, stok habis |
| Dikembalikan | `#5B6B82` | Status `returned` |

Badge status memakai warna di atas sebagai teks, dengan latar warna yang sama pada transparansi 12%.

## Teks

- Judul halaman: 20, tebal.
- Judul kartu: 16, semi-tebal.
- Isi: 14.
- Keterangan kecil (tanggal, kategori): 12, abu-abu.
- Semua label memakai bahasa Indonesia.

## Bentuk dan Jarak

- Sudut kartu dan tombol: radius 12.
- Jarak tepi halaman: 16.
- Jarak antarkartu: 12.
- Tombol utama setinggi 48 dan memenuhi lebar layar di halaman formulir; di dalam dialog lebarnya secukupnya.

## Komponen Bersama (`lib/core/widgets/`)

| Komponen | Kegunaan |
|---|---|
| `ItemCard` | Kartu barang: ikon atau gambar, nama, kategori, kondisi, stok |
| `StatusBadge` | Label berwarna untuk status peminjaman |
| `EmptyState` | Tampilan saat daftar kosong atau data gagal dimuat |
| `LoadingView` | Indikator saat data sedang dimuat |

## Navigasi

- Anggota: menu bawah dengan 4 tab, yaitu Beranda, Barang, Riwayat, Profil.
- Admin: menu bawah dengan 3 tab, yaitu Dashboard, Barang, Peminjaman.
- Halaman detail dan formulir dibuka di atas tab dengan tombol kembali di AppBar.
