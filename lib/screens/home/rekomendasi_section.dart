import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/rekomendasi_service.dart';
import '../materi/materi_detail_screen.dart';
import '../materi/materi_list_screen.dart';

/// Isi bagian "Rekomendasi untukmu" di beranda:
/// materi yang ditambahkan pengguna dari menu Materi.
class RekomendasiSection extends StatefulWidget {
  const RekomendasiSection({super.key});

  @override
  State<RekomendasiSection> createState() => _RekomendasiSectionState();
}

class _RekomendasiSectionState extends State<RekomendasiSection> {
  final RekomendasiService _service = RekomendasiService();
  late final Stream<List<Rekomendasi>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = _service.getAll();
  }

  void _snack(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  void _snackUrungkan(String teks, List<Rekomendasi> dihapus) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(teks),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () async {
            try {
              await _service.pulihkan(dihapus);
            } catch (_) {}
          },
        ),
      ),
    );
  }

  Future<void> _hapus(Rekomendasi r) async {
    try {
      await _service.hapus(r.id);
      if (mounted) _snackUrungkan('Dihapus dari rekomendasi', [r]);
    } catch (e) {
      if (mounted) _snack('Gagal menghapus: $e');
    }
  }

  Future<void> _hapusSemua(List<Rekomendasi> semua) async {
    final ya = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Hapus semua rekomendasi?'),
            content: const Text(
              'Semua materi di Rekomendasi untukmu akan dihapus dari beranda. '
              'Materinya sendiri tidak terhapus.',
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
      final n = await _service.hapusSemua();
      if (mounted) _snackUrungkan('$n rekomendasi dihapus', semua);
    } catch (e) {
      if (mounted) _snack('Gagal menghapus: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Rekomendasi>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Text(
            'Gagal memuat rekomendasi.\n${snap.error}',
            style: GoogleFonts.montserrat(fontSize: 13, color: Colors.redAccent),
          );
        }
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snap.data ?? [];
        if (data.isEmpty) return _kosong();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${data.length} materi',
                  style: GoogleFonts.montserrat(fontSize: 12, color: Colors.black45),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _hapusSemua(data),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: const Text('Hapus semua'),
                ),
              ],
            ),
            ...data.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: _kartu(r),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _kosong() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.bookmark_add_outlined, size: 44, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          Text(
            'Belum ada rekomendasi.\n'
            'Buka menu Materi, lalu ketuk ikon bookmark pada materi yang '
            'ingin kamu pelajari.',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A90E2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MateriListScreen()),
              );
            },
            child: Text(
              'Buka Materi',
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu(Rekomendasi r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A90E2), Color(0xFF7B61FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.judul,
            style: GoogleFonts.montserrat(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            r.deskripsi.isNotEmpty ? r.deskripsi : 'Materi pilihanmu',
            style: GoogleFonts.montserrat(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF4A90E2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => MateriDetailScreen(
                            title: r.judul,
                            desc: r.deskripsi,
                            isi: r.isi,
                          ),
                    ),
                  );
                },
                child: Text(
                  "Mulai Belajar",
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Hapus dari rekomendasi',
                icon: const Icon(Icons.bookmark_remove_outlined, color: Colors.white),
                onPressed: () => _hapus(r),
              ),
            ],
          ),
        ],
      ),
    );
  }
}