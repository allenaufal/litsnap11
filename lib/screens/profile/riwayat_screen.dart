import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/riwayat_model.dart';
import '../../services/riwayat_service.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final RiwayatService _service = RiwayatService();
  late final Stream<List<RiwayatModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = _service.getRiwayat();
  }

  String _formatTanggal(DateTime? d) {
    if (d == null) return 'Baru saja';
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final l = d.toLocal();
    final jam = l.hour.toString().padLeft(2, '0');
    final menit = l.minute.toString().padLeft(2, '0');
    return '${l.day} ${bulan[l.month - 1]} ${l.year}, $jam:$menit';
  }

  void _snack(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<bool> _konfirmasi(String judul, String pesan) async {
    final ya = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(judul),
            content: Text(pesan),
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
    return ya == true;
  }

  Future<void> _hapusSatu(RiwayatModel r) async {
    final ya = await _konfirmasi(
      'Hapus riwayat ini?',
      '${r.quizTitle} (${r.score}/${r.total}) akan dihapus.',
    );
    if (!ya) return;
    try {
      await _service.hapus(r.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Riwayat dihapus'),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () async {
              try {
                await _service.pulihkan(r);
              } catch (_) {}
            },
          ),
        ),
      );
    } catch (e) {
      if (mounted) _snack('Gagal menghapus: $e');
    }
  }

  Future<void> _hapusSemua() async {
    final ya = await _konfirmasi(
      'Hapus semua riwayat?',
      'Seluruh riwayat kuis akan dihapus dan tidak bisa dikembalikan.',
    );
    if (!ya) return;
    try {
      final n = await _service.hapusSemua();
      if (mounted) _snack(n == 0 ? 'Tidak ada riwayat' : '$n riwayat dihapus');
    } catch (e) {
      if (mounted) _snack('Gagal menghapus: $e');
    }
  }

  Future<void> _hapusLama() async {
    final ya = await _konfirmasi(
      'Hapus riwayat lama?',
      'Riwayat yang lebih dari 30 hari akan dihapus.',
    );
    if (!ya) return;
    try {
      final batas = DateTime.now().subtract(const Duration(days: 30));
      final n = await _service.hapusSebelum(batas);
      if (mounted) {
        _snack(n == 0 ? 'Tidak ada riwayat lama' : '$n riwayat dihapus');
      }
    } catch (e) {
      if (mounted) _snack('Gagal menghapus: $e');
    }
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
          'Riwayat Belajar',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Menu',
            onSelected: (v) {
              if (v == 'lama') _hapusLama();
              if (v == 'semua') _hapusSemua();
            },
            itemBuilder:
                (_) => const [
                  PopupMenuItem<String>(
                    value: 'lama',
                    child: Text('Hapus riwayat > 30 hari'),
                  ),
                  PopupMenuItem<String>(
                    value: 'semua',
                    child: Text('Hapus semua riwayat'),
                  ),
                ],
          ),
        ],
      ),
      body: StreamBuilder<List<RiwayatModel>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return _pesan(
              Icons.error_outline,
              'Gagal memuat riwayat.\n\n${snap.error}',
            );
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data ?? [];
          if (data.isEmpty) {
            return _pesan(
              Icons.history,
              'Belum ada riwayat.\nKerjakan kuis pertamamu!',
            );
          }

          final rata =
              data.map((e) => e.percent).reduce((a, b) => a + b) / data.length;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(child: _statBox('Kuis dikerjakan', '${data.length}')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statBox('Rata-rata nilai', '${(rata * 100).round()}%'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ...data.map(_item),
            ],
          );
        },
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF4A90E2), Color(0xFF7B61FF)],
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 26,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.montserrat(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _item(RiwayatModel r) {
    final warna = r.lulus ? Colors.green : Colors.orange;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: warna.shade50,
            child: Icon(
              r.lulus ? Icons.check_circle_outline : Icons.replay,
              color: warna,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.quizTitle,
                  style: GoogleFonts.montserrat(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTanggal(r.createdAt),
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: Colors.black45,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${r.score}/${r.total}',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline, color: Colors.black38),
            onPressed: () => _hapusSatu(r),
          ),
        ],
      ),
    );
  }

  Widget _pesan(IconData icon, String teks) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 70, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              teks,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(fontSize: 15, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}