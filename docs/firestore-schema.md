# Skema Cloud Firestore - ORGLOAN

Tiga koleksi utama. Data pengembalian disimpan dalam dokumen peminjaman yang sama agar pengelolaan transaksi lebih sederhana.

ID dokumen `items` dan `borrowings` dibuat otomatis oleh Firestore (Auto-ID). ID itu yang dipakai aplikasi sebagai `item_id` dan `borrowing_id`, jadi field tersebut tidak perlu disimpan ulang di dalam dokumen.

## Koleksi `users`
Dokumen ID = `uid` dari Firebase Authentication.

| Field | Tipe | Keterangan |
|---|---|---|
| uid | String | Primary key (dari Firebase Auth) |
| name | String | Nama pengguna |
| email | String | Email |
| role | String | `admin` atau `member` |
| created_at | Timestamp | Waktu pendaftaran |

## Koleksi `items`
Data inventaris organisasi.

| Field | Tipe | Keterangan |
|---|---|---|
| item_id | String | Primary key (ID dokumen) |
| name | String | Nama barang |
| category | String | Kategori (mis. Elektronik, Audio, Kabel) |
| description | String | Deskripsi barang |
| total_stock | Integer | Jumlah seluruh stok |
| available_stock | Integer | Jumlah stok tersedia |
| condition | String | Kondisi barang |
| image_url | String | Alamat gambar barang (URL publik, boleh kosong) |
| created_at | Timestamp | Waktu dibuat |

## Koleksi `borrowings`
Transaksi peminjaman dan pengembalian.

| Field | Tipe | Keterangan |
|---|---|---|
| borrowing_id | String | Primary key (ID dokumen) |
| user_id | String | Referensi ke `users` |
| borrower_name | String | Nama peminjam |
| item_id | String | Referensi ke `items` |
| item_name | String | Nama barang |
| quantity | Integer | Jumlah dipinjam |
| purpose | String | Keperluan peminjaman |
| borrow_date | Timestamp | Tanggal peminjaman |
| due_date | Timestamp | Batas pengembalian (maksimal 7 hari setelah tanggal pinjam) |
| return_date | Timestamp | Tanggal pengembalian aktual (null sebelum kembali) |
| status | String | `pending`, `approved`, `rejected`, `returned` |
| admin_note | String | Catatan admin |
| admin_id | String | UID admin yang memproses |
| created_at | Timestamp | Waktu pengajuan |

## Alur Status

```
pending -> approved -> returned
        -> rejected
```

- `pending -> approved`: `items.available_stock` berkurang sebesar `quantity`.
- `approved -> returned`: `return_date` diisi, `available_stock` bertambah kembali.
- `pending -> rejected`: stok tidak berubah.

Pembaruan stok dan status memakai **Firestore transaction** agar konsisten.

## Indeks Gabungan

Query yang memakai `where` pada satu field dan `orderBy` pada field lain membutuhkan indeks gabungan. Indeksnya disimpan di `firestore.indexes.json`:

| Koleksi | Field | Dipakai untuk |
|---|---|---|
| borrowings | `user_id` naik, `created_at` turun | Riwayat peminjaman milik anggota |
| borrowings | `status` naik, `created_at` turun | Daftar pengajuan per status di panel admin |

## Contoh Dokumen

```json
// items/<auto-id>
{
  "name": "Proyektor Epson",
  "category": "Elektronik",
  "description": "Proyektor untuk kegiatan himpunan",
  "total_stock": 2,
  "available_stock": 2,
  "condition": "Baik",
  "image_url": "",
  "created_at": "<Timestamp>"
}
```
