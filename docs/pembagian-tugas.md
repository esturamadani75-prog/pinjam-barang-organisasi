# Pembagian Tugas & Konvensi Kolaborasi

## Peran Anggota
| Anggota | GitHub | Peran | Tanggung jawab |
|---|---|---|---|
| Miko | lumienmiko | Project Manager & Backend Lead | Koordinasi; konfigurasi Firebase Auth & Firestore; struktur database dan hak akses |
| Estu | esturamadani75-prog | UI/UX & Member Interface Lead | Rancangan UI; halaman login, beranda, katalog, detail; implementasi UI anggota |
| Hammam | hammamhehe | Borrowing Feature Lead | Inisialisasi proyek Flutter dan navigasi; form peminjaman; proses dan status transaksi |
| Ramdhoni | Ramdhani23 | Admin & Documentation Lead | UI dashboard admin; kelola inventaris dan persetujuan; dokumentasi dan progress SPADA |

## Target Minggu 1
| Anggota | Tugas pokok | Target commit |
|---|---|---|
| Miko | Konfigurasi awal Firebase dan struktur Firestore | `docs: perancangan struktur database dan konfigurasi Firebase` |
| Estu | Wireframe UI anggota (Login, Beranda, Katalog, Detail) | `docs: rancangan antarmuka anggota` |
| Hammam | Inisialisasi proyek Flutter, rancangan navigasi dan form peminjaman | `chore: inisialisasi proyek Flutter` |
| Ramdhoni | Wireframe UI admin dan dokumentasi progress | `docs: rancangan dashboard admin dan dokumentasi proyek` |

## Alur Git: Giliran Harian

Kelompok bekerja **bergiliran**: dalam satu waktu hanya satu orang yang mengubah repository, jadi semua orang bisa push langsung ke `main` tanpa branch dan tanpa bentrok.

1. Tunggu kabar di grup bahwa giliran sebelumnya sudah push.
2. `git pull` sebelum mulai mengerjakan apa pun.
3. Kerjakan bagianmu, jalankan `flutter analyze`, `flutter test`, dan aplikasinya.
4. Commit kecil per bagian (boleh beberapa commit dalam satu giliran), lalu `git push`.
5. Kabari grup: "Giliran <nama> selesai, sudah push."

Aturan tambahan:
- `main` harus selalu bisa dijalankan. Jangan push kode yang error.
- Ubah file milikmu saja. Perlu mengubah file orang lain? Bilang dulu di grup.
- Jangan commit `google-services.json`, `firebase_options.dart`, password, atau token.
- Jangan memakai `git push --force` dan jangan mengubah tanggal commit.

## Jadwal Giliran

| Minggu | Tanggal | Giliran |
|---|---|---|
| 1 | Sen 23 Nov | Miko (pagi) → Estu (siang) → Ramdhoni (sore) |
| 2 | Sel 24 Nov | Hammam |
| 2 | Rab 25 Nov | Miko |
| 2 | Kam 26 Nov | Estu |
| 2 | Jum 27 Nov | Hammam |
| 2 | Sab 28 Nov | Ramdhoni |
| 2 | Min 29 Nov | Estu, lalu uji bersama (tanpa push) |
| 2 | Sen 30 Nov | Ramdhoni (laporan Minggu 2) |
| 3 | Sel 1 Des | Estu |
| 3 | Rab 2 Des | Hammam |
| 3 | Kam 3 Des | Ramdhoni |
| 3 | Jum 4 Des | Miko |
| 3 | Sab 5 Des | Estu, lalu pengujian fungsional (tanpa push) |
| 3 | Min 6 Des | Hammam, lalu perbaikan bug: Miko → Estu → Ramdhoni |
| 3 | Sen 7 Des | Ramdhoni (laporan Minggu 3) |
| 4 | Sel 8 Des | Uji akhir di HP Android (tanpa push) |
| 4 | Rab 9 Des | Hammam |
| 4 | Kam 10 Des | Estu → Miko |
| 4 | Jum 11 Des | Ramdhoni, lalu code freeze |

## Format Pesan Commit
`<tipe>: <deskripsi singkat>`

| Tipe | Pemakaian |
|---|---|
| `feat` | fitur baru |
| `fix` | perbaikan bug |
| `docs` | dokumentasi / rancangan |
| `chore` | konfigurasi, inisialisasi |
| `refactor` | merapikan kode |
| `test` | pengujian |

Contoh: `feat: tambah halaman katalog barang`, `fix: stok tidak berkurang saat disetujui`.

> Pembagian tugas dapat disesuaikan berdasarkan kesepakatan kelompok.
