import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/materi_disarankan_service.dart';
import 'materi_disarankan_form_screen.dart';

class MateriDisarankanDetailScreen extends StatefulWidget {
  final MateriDisarankan item;

  const MateriDisarankanDetailScreen({super.key, required this.item});

  @override
  State<MateriDisarankanDetailScreen> createState() =>
      _MateriDisarankanDetailScreenState();
}

class _MateriDisarankanDetailScreenState
    extends State<MateriDisarankanDetailScreen> {
  final MateriDisarankanService _service = MateriDisarankanService();
  late MateriDisarankan _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _edit() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MateriDisarankanFormScreen(item: _item)),
    );
    if (berhasil != true) return;
    final baru = await _service.getById(_item.id);
    if (!mounted) return;
    if (baru == null) {
      Navigator.pop(context);
      return;
    }
    setState(() => _item = baru);
  }

  Future<void> _hapus() async {
    final ya = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Hapus materi?'),
            content: Text('"${_item.judul}" akan dihapus dari daftar Disarankan.'),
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
      await _service.hapus(_item.id);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  Future<void> _ubahSelesai(bool? v) async {
    final nilai = v ?? false;
    setState(() => _item = _item.copyWith(selesai: nilai));
    try {
      await _service.setSelesai(_item.id, nilai);
    } catch (_) {
      if (!mounted) return;
      setState(() => _item = _item.copyWith(selesai: !nilai));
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warna.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: warna.shade700),
            const SizedBox(width: 4),
          ],
          Text(
            teks,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: warna.shade700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tgl = _item.tanggalUjian;
    final sisa = tgl == null ? null : selisihHari(tgl);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
        title: Text(
          'Materi Disarankan',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: _edit,
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: _hapus,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _item.judul,
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4A90E2),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _chip(_item.mapel, Colors.blue),
                  if (tgl != null && sisa != null)
                    _chip(
                      'Ujian ${formatTanggal(tgl)} • ${labelSisa(sisa)}',
                      _item.selesai ? Colors.grey : _warna(sisa),
                      icon: Icons.event,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: const Color(0xFF7B61FF),
                value: _item.selesai,
                onChanged: _ubahSelesai,
                title: Text(
                  'Sudah dipelajari',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                ),
              ),
              const Divider(),
              const SizedBox(height: 10),
              Text(
                'Catatan:',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _item.isi.isNotEmpty ? _item.isi : 'Belum ada catatan.',
                style: GoogleFonts.montserrat(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}