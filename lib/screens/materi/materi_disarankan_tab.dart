import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/materi_disarankan_service.dart';
import 'materi_disarankan_detail_screen.dart';
import 'materi_disarankan_form_screen.dart';

class MateriDisarankanTab extends StatefulWidget {
  const MateriDisarankanTab({super.key});

  @override
  State<MateriDisarankanTab> createState() => _MateriDisarankanTabState();
}

class _MateriDisarankanTabState extends State<MateriDisarankanTab> {
  final MateriDisarankanService _service = MateriDisarankanService();
  late final Stream<List<MateriDisarankan>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = _service.getAll();
  }

  Future<bool> _konfirmasi(String judul, String pesan, String tombol) async {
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
                child: Text(tombol, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
    return ya == true;
  }

  void _snack(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _tambah() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const MateriDisarankanFormScreen()),
    );
    if (berhasil == true && mounted) _snack('Materi ditambahkan');
  }

  Future<void> _edit(MateriDisarankan m) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MateriDisarankanFormScreen(item: m)),
    );
    if (berhasil == true && mounted) _snack('Materi diperbarui');
  }

  Future<void> _hapus(MateriDisarankan m) async {
    final ya = await _konfirmasi(
      'Hapus materi?',
      '"${m.judul}" akan dihapus dari daftar Disarankan.',
      'Hapus',
    );
    if (!ya) return;
    try {
      await _service.hapus(m.id);
      if (mounted) _snack('Materi dihapus');
    } catch (e) {
      if (mounted) _snack('Gagal menghapus: $e');
    }
  }

  Future<void> _hapusSelesai() async {
    final ya = await _konfirmasi(
      'Hapus yang sudah dipelajari?',
      'Semua materi yang sudah dicentang akan dihapus dari daftar.',
      'Hapus',
    );
    if (!ya) return;
    try {
      final n = await _service.hapusSelesai();
      if (mounted) {
        _snack(n == 0 ? 'Belum ada materi yang selesai' : '$n materi dihapus');
      }
    } catch (e) {
      if (mounted) _snack('Gagal menghapus: $e');
    }
  }

  MaterialColor _warna(int d) {
    if (d < 0) return Colors.grey;
    if (d <= 1) return Colors.red;
    if (d <= 3) return Colors.orange;
    return Colors.green;
  }

  Widget _chip(String teks, MaterialColor warna, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: warna.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: warna.shade700),
            const SizedBox(width: 4),
          ],
          Text(
            teks,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: warna.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu(MateriDisarankan m) {
    final tgl = m.tanggalUjian;
    final sisa = tgl == null ? null : selisihHari(tgl);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MateriDisarankanDetailScreen(item: m),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Checkbox(
              value: m.selesai,
              activeColor: const Color(0xFF7B61FF),
              onChanged: (v) async {
                try {
                  await _service.setSelesai(m.id, v ?? false);
                } catch (e) {
                  if (mounted) _snack('Gagal memperbarui: $e');
                }
              },
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.judul,
                    style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: m.selesai ? Colors.black38 : Colors.black87,
                      decoration:
                          m.selesai ? TextDecoration.lineThrough : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _chip(m.mapel, Colors.blue),
                      if (tgl != null && sisa != null)
                        _chip(
                          'Ujian ${formatTanggal(tgl)} • ${labelSisa(sisa)}',
                          m.selesai ? Colors.grey : _warna(sisa),
                          icon: Icons.event,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') _edit(m);
                if (v == 'hapus') _hapus(m);
              },
              itemBuilder:
                  (_) => const [
                    PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
                    PopupMenuItem<String>(value: 'hapus', child: Text('Hapus')),
                  ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Materi yang harus kamu pelajari',
                  style: GoogleFonts.montserrat(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Menu',
                onSelected: (v) {
                  if (v == 'selesai') _hapusSelesai();
                },
                itemBuilder:
                    (_) => const [
                      PopupMenuItem<String>(
                        value: 'selesai',
                        child: Text('Hapus yang sudah dipelajari'),
                      ),
                    ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _tambah,
              icon: const Icon(Icons.add, color: Colors.white),
              label: Text(
                'Tambah Materi',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7B61FF),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<List<MateriDisarankan>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return _pesan(
                    Icons.error_outline,
                    'Gagal memuat daftar.\n\n${snap.error}',
                  );
                }
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snap.data ?? [];
                if (data.isEmpty) {
                  return _pesan(
                    Icons.bookmark_add_outlined,
                    'Belum ada materi yang disarankan.\n\n'
                    'Tambahkan materi yang ingin kamu pelajari, '
                    'misalnya untuk ujian besok.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 20),
                  itemCount: data.length,
                  itemBuilder: (context, i) => _kartu(data[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _pesan(IconData icon, String teks) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 14),
            Text(
              teks,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}