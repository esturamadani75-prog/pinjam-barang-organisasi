/// Mengubah kode error Firebase Authentication menjadi pesan berbahasa
/// Indonesia yang bisa langsung ditampilkan ke pengguna.
String authErrorMessage(String code) => switch (code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'Email atau password salah.',
  'invalid-email' => 'Format email tidak valid.',
  'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
  'weak-password' => 'Password terlalu lemah, minimal 6 karakter.',
  'user-disabled' => 'Akun ini dinonaktifkan. Hubungi pengurus.',
  'too-many-requests' =>
    'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.',
  'network-request-failed' =>
    'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
  'missing-email' => 'Email wajib diisi.',
  _ => 'Terjadi kesalahan ($code).',
};
