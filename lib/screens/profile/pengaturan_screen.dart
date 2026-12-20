import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/rekomendasi_service.dart';
import '../../services/riwayat_service.dart';
import '../../utils/auth_error.dart';
import '../auth/login_screen.dart';
import 'ganti_password_screen.dart';

class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  String _tanggalDaftar(DateTime? d) {
    if (d == null) return '-';
    const bulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final l = d.toLocal();
    return '${l.day} ${bulan[l.month - 1]} ${l.year}';
  }

  Future<void> _hapusRiwayat(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Hapus Riwayat?', style: GoogleFonts.montserrat()),
            content: Text(
              'Semua riwayat kuis kamu akan dihapus dan tidak bisa dikembalikan.',
              style: GoogleFonts.montserrat(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
    if (ya != true) return;

    try {
      await RiwayatService().hapusSemua();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Riwayat dihapus', style: GoogleFonts.montserrat())),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus riwayat: $e')),
      );
    }
  }

  Future<void> _hapusRekomendasi(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Hapus Rekomendasi?', style: GoogleFonts.montserrat()),
            content: Text(
              'Semua materi di "Rekomendasi untukmu" pada beranda akan dihapus. '
              'Materinya sendiri tidak terhapus.',
              style: GoogleFonts.montserrat(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
    if (ya != true) return;

    try {
      final n = await RekomendasiService().hapusSemua();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            n == 0 ? 'Tidak ada rekomendasi' : '$n rekomendasi dihapus',
            style: GoogleFonts.montserrat(),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus rekomendasi: $e')),
      );
    }
  }

  Future<void> _hapusAkun(BuildContext context) async {
    final berhasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _HapusAkunDialog(),
    );
    if (berhasil != true) return;
    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
        title: Text(
          'Pengaturan',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _label('Akun'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: _dekorasi(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email', style: GoogleFonts.montserrat(fontSize: 12, color: Colors.black45)),
                const SizedBox(height: 2),
                Text(user?.email ?? '-', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                Text('Bergabung sejak', style: GoogleFonts.montserrat(fontSize: 12, color: Colors.black45)),
                const SizedBox(height: 2),
                Text(
                  _tanggalDaftar(user?.metadata.creationTime),
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _label('Keamanan'),
          _menu(
            icon: Icons.lock_outline,
            title: 'Ganti Password',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GantiPasswordScreen()),
              );
            },
          ),
          const SizedBox(height: 24),
          _label('Data'),
          _menu(
            icon: Icons.delete_sweep_outlined,
            title: 'Hapus Riwayat Belajar',
            onTap: () => _hapusRiwayat(context),
          ),
          const SizedBox(height: 12),
          _menu(
            icon: Icons.bookmark_remove_outlined,
            title: 'Hapus Rekomendasi',
            onTap: () => _hapusRekomendasi(context),
          ),
          const SizedBox(height: 12),
          _menu(
            icon: Icons.person_remove_outlined,
            title: 'Hapus Akun',
            color: Colors.redAccent,
            onTap: () => _hapusAkun(context),
          ),
        ],
      ),
    );
  }

  Widget _label(String teks) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 4),
    child: Text(
      teks,
      style: GoogleFonts.montserrat(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Colors.black54,
      ),
    ),
  );

  BoxDecoration _dekorasi() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    boxShadow: const [
      BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
    ],
  );

  Widget _menu({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = const Color(0xFF7B61FF),
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: _dekorasi(),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

/// Dialog konfirmasi hapus akun: meminta password, menghapus data lalu akun.
class _HapusAkunDialog extends StatefulWidget {
  const _HapusAkunDialog();

  @override
  State<_HapusAkunDialog> createState() => _HapusAkunDialogState();
}

class _HapusAkunDialogState extends State<_HapusAkunDialog> {
  final TextEditingController _passC = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _passC.dispose();
    super.dispose();
  }

  Future<void> _hapus() async {
    final pass = _passC.text;
    final user = FirebaseAuth.instance.currentUser;
    if (pass.isEmpty) {
      setState(() => _error = 'Masukkan password untuk konfirmasi.');
      return;
    }
    if (user == null || user.email == null) {
      setState(() => _error = 'Sesi habis. Silakan login kembali.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final cred = EmailAuthProvider.credential(email: user.email!, password: pass);
      await user.reauthenticateWithCredential(cred);

      // Hapus data pengguna di Firestore selagi masih login.
      await RiwayatService().hapusSemua();
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
      } catch (_) {}

      await user.delete();

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = pesanErrorAuth(e);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Terjadi kesalahan: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Hapus Akun?', style: GoogleFonts.montserrat()),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Akun dan seluruh riwayat belajarmu akan dihapus permanen. '
            'Tindakan ini tidak bisa dibatalkan.',
            style: GoogleFonts.montserrat(fontSize: 13),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _passC,
            obscureText: true,
            enabled: !_loading,
            decoration: const InputDecoration(labelText: 'Password saat ini'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: _loading ? null : _hapus,
          child:
              _loading
                  ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Text('Hapus Akun', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}