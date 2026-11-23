# Data Awal dan Akun Uji

Data ini diisi manual lewat Firebase Console (Firestore Database → Start collection / Add document) supaya aplikasi punya isi sejak Minggu 2, sebelum fitur tambah barang di panel admin selesai.

## Koleksi `items`

Gunakan **Auto-ID** untuk ID dokumen. Isi `available_stock` sama dengan `total_stock`, `image_url` boleh dikosongkan, dan `created_at` bertipe *timestamp* (waktu saat mengisi).

| name | category | description | total_stock | condition |
|---|---|---|---|---|
| Proyektor Epson | Elektronik | Proyektor untuk presentasi dan nonton bareng | 2 | Baik |
| Layar Proyektor | Elektronik | Layar tripod 70 inci | 1 | Baik |
| Speaker Aktif | Audio | Speaker aktif 15 inci dengan stand | 2 | Baik |
| Mikrofon Wireless | Audio | Sepasang mikrofon wireless dan receiver | 2 | Baik |
| Kabel HDMI 10 m | Kabel | Kabel HDMI untuk proyektor | 4 | Baik |
| Kabel Roll 15 m | Kabel | Stop kontak gulung 4 lubang | 3 | Rusak ringan |
| Kamera DSLR | Kamera | Kamera dokumentasi kegiatan | 1 | Baik |
| Tripod Kamera | Kamera | Tripod untuk kamera dan ponsel | 2 | Baik |

Tipe field angka (`total_stock`, `available_stock`) dipilih **number**, bukan *string*.

## Akun Uji

| Peran | Email | Cara membuat |
|---|---|---|
| Admin | **[Isi email akun admin]** | Daftar lewat aplikasi atau Authentication → Add user, lalu buat/ubah dokumen `users/{uid}` dengan `role: admin` |
| Anggota | **[Isi email akun anggota]** | Daftar lewat halaman registrasi aplikasi (otomatis `role: member`) |

Password akun uji **tidak** ditulis di repository. Bagikan lewat grup kelompok, dan untuk dosen lewat SPADA bila diminta.

Jika akun dibuat lewat Authentication → Add user, dokumen `users/{uid}` harus dibuat manual dengan field `uid`, `name`, `email`, `role`, dan `created_at`. Tanpa dokumen itu aplikasi akan tertahan di layar "Menyiapkan akun".
