# Laporan Progres Minggu 2 - Implementasi Antarmuka dan Integrasi Data

Periode: 17-23 November 2026. Laporan lengkap dengan screenshot dikumpulkan di SPADA.

## Yang diselesaikan
- [x] Struktur proyek (`core`, `models`, `services`, `screens`), route bernama, navigasi bawah anggota dengan halaman sementara
- [x] Model `AppUser`, `Item`, `Borrowing`; `AuthService` dan `ItemService`
- [x] Project Firebase `orgloan-123ab`: Authentication Email/Password, Cloud Firestore (asia-southeast2)
- [x] Aplikasi terhubung ke Firebase untuk Android, Web, dan Windows; `AuthGate` mengarahkan pengguna sesuai status login dan role
- [x] Dokumentasi: skema Firestore dan indeks, panduan gaya antarmuka, pembagian tugas, data awal

## Bukti integrasi Firebase
- `flutterfire configure` mendaftarkan app Android dan Windows (serta Web) di project `orgloan-123ab`.
- Aplikasi berjalan di Chrome, Firebase berhasil diinisialisasi, dan pengguna yang belum login diarahkan ke halaman Masuk.
- File kunci (`firebase_options.dart`, `google-services.json`) tidak ikut di-commit.

## Aktivitas GitHub
```
[Isi: hasil git log --since=2026-11-17 --until=2026-11-24 --format="%h %an %ad %s" --date=short]
```

## Kendala
| Kendala | Penyelesaian |
|---|---|
| Perintah `firebase` dan `flutterfire` tidak dikenali | Buka ulang VS Code; `flutterfire` dijalankan lewat `dart pub global run flutterfire_cli:flutterfire` |
| Aplikasi putih di Chrome | Platform Web ditambahkan saat `flutterfire configure` |
| `flutter run -d windows` gagal | Visual Studio (Desktop development with C++) belum terpasang; sementara diuji di Chrome |

## Rencana Minggu 3 (24-30 November)
- Tema, login, registrasi, beranda, katalog, detail barang
- Form pengajuan, status dan riwayat, persetujuan dan pengembalian dengan transaksi stok
- Dashboard admin, kelola barang dan peminjaman
- Rules diperketat, lupa password, unit test dan widget test
- Pengujian fungsional 29 November
