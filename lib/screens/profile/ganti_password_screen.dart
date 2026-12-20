import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/auth_error.dart';

class GantiPasswordScreen extends StatefulWidget {
  const GantiPasswordScreen({super.key});

  @override
  State<GantiPasswordScreen> createState() => _GantiPasswordScreenState();
}

class _GantiPasswordScreenState extends State<GantiPasswordScreen> {
  final TextEditingController _lamaC = TextEditingController();
  final TextEditingController _baruC = TextEditingController();
  final TextEditingController _konfC = TextEditingController();
  bool _hideLama = true;
  bool _hideBaru = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _lamaC.dispose();
    _baruC.dispose();
    _konfC.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final lama = _lamaC.text;
    final baru = _baruC.text;
    final konf = _konfC.text;

    if (lama.isEmpty || baru.isEmpty || konf.isEmpty) {
      setState(() => _error = 'Semua kolom wajib diisi.');
      return;
    }
    if (baru.length < 6) {
      setState(() => _error = 'Password baru minimal 6 karakter.');
      return;
    }
    if (baru != konf) {
      setState(() => _error = 'Konfirmasi password tidak sama.');
      return;
    }
    if (baru == lama) {
      setState(() => _error = 'Password baru harus berbeda dari yang lama.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      setState(() => _error = 'Sesi habis. Silakan login kembali.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: lama,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(baru);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password berhasil diganti', style: GoogleFonts.montserrat()),
        ),
      );
      Navigator.pop(context);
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

  Widget _field(
    String label,
    TextEditingController c, {
    required bool hide,
    VoidCallback? onToggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        obscureText: hide,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          suffixIcon:
              onToggle == null
                  ? null
                  : IconButton(
                    icon: Icon(hide ? Icons.visibility_off : Icons.visibility),
                    onPressed: onToggle,
                  ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
        title: Text(
          'Ganti Password',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Masukkan password saat ini untuk konfirmasi, lalu pilih password baru.',
              style: GoogleFonts.montserrat(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            _field(
              'Password saat ini',
              _lamaC,
              hide: _hideLama,
              onToggle: () => setState(() => _hideLama = !_hideLama),
            ),
            _field(
              'Password baru',
              _baruC,
              hide: _hideBaru,
              onToggle: () => setState(() => _hideBaru = !_hideBaru),
            ),
            _field('Ulangi password baru', _konfC, hide: _hideBaru),
            if (_error != null) ...[
              Text(
                _error!,
                style: GoogleFonts.montserrat(color: Colors.redAccent),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A90E2),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child:
                    _loading
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                        : Text(
                          'Ganti Password',
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}