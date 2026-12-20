import 'package:firebase_auth/firebase_auth.dart';

/// Mengubah kode error Firebase Auth menjadi pesan bahasa Indonesia.
String pesanErrorAuth(FirebaseAuthException e) {
  switch (e.code) {
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return 'Password saat ini salah.';
    case 'weak-password':
      return 'Password baru terlalu lemah (minimal 6 karakter).';
    case 'requires-recent-login':
      return 'Demi keamanan, silakan logout lalu login kembali, kemudian coba lagi.';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
    case 'network-request-failed':
      return 'Tidak ada koneksi internet.';
    case 'user-not-found':
    case 'user-disabled':
      return 'Akun tidak ditemukan atau dinonaktifkan.';
    default:
      return 'Terjadi kesalahan: ${e.message ?? e.code}';
  }
}