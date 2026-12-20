import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/materi_disarankan_service.dart';

/// Form tambah / edit materi yang disarankan. [item] null = tambah baru.
class MateriDisarankanFormScreen extends StatefulWidget {
  final MateriDisarankan? item;

  const MateriDisarankanFormScreen({super.key, this.item});

  @override
  State<MateriDisarankanFormScreen> createState() =>
      _MateriDisarankanFormScreenState();
}

class _MateriDisarankanFormScreenState
    extends State<MateriDisarankanFormScreen> {
  final MateriDisarankanService _service = MateriDisarankanService();
  final TextEditingController _judulC = TextEditingController();
  final TextEditingController _isiC = TextEditingController();
  String _mapel = 'Lainnya';
  DateTime? _tanggal;
  bool _loading = false;
  String? _error;

  bool get _edit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final m = widget.item;
    if (m != null) {
      _judulC.text = m.judul;
      _isiC.text = m.isi;
      _mapel = daftarMapel.contains(m.mapel) ? m.mapel : 'Lainnya';
      _tanggal = m.tanggalUjian;
    }
  }

  @override
  void dispose() {
    _judulC.dispose();
    _isiC.dispose();
    super.dispose();
  }

  Future<void> _ambilDariMateri() async {
    try {
      final snap = await FirebaseFirestore.instance.collection('materi').get();
      if (!mounted) return;
      final docs = snap.docs.toList()..sort((a, b) => a.id.compareTo(b.id));

      final pilihan = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        builder:
            (ctx) => SafeArea(
              child:
                  docs.isEmpty
                      ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Belum ada materi di daftar.'),
                      )
                      : ListView(
                        shrinkWrap: true,
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                            child: Text(
                              'Pilih materi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          ...docs.map(
                            (d) => ListTile(
                              leading: const Icon(Icons.menu_book_outlined),
                              title: Text((d.data()['judul'] ?? '').toString()),
                              onTap: () => Navigator.pop(ctx, d.data()),
                            ),
                          ),
                        ],
                      ),
            ),
      );

      if (pilihan == null || !mounted) return;
      final judul = (pilihan['judul'] ?? '').toString();
      final desc = (pilihan['deskripsi'] ?? '').toString();
      final isi = (pilihan['isi'] ?? '').toString();
      setState(() {
        _judulC.text = judul;
        _isiC.text = desc.isNotEmpty ? '$desc\n\n$isi' : isi;
        _mapel = tebakMapel(judul);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat daftar materi: $e')),
      );
    }
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (hasil != null && mounted) setState(() => _tanggal = hasil);
  }

  Future<void> _simpan() async {
    final judul = _judulC.text.trim();
    if (judul.isEmpty) {
      setState(() => _error = 'Judul tidak boleh kosong.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (_edit) {
        await _service.ubah(
          widget.item!.id,
          judul: judul,
          mapel: _mapel,
          isi: _isiC.text.trim(),
          tanggalUjian: _tanggal,
        );
      } else {
        await _service.tambah(
          judul: judul,
          mapel: _mapel,
          isi: _isiC.text.trim(),
          tanggalUjian: _tanggal,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal menyimpan: $e';
      });
    }
  }

  InputDecoration _dekorasi(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _label(String teks) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(teks, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
        title: Text(
          _edit ? 'Edit Materi' : 'Tambah Materi',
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
            if (!_edit) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : _ambilDariMateri,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Ambil dari materi yang ada'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            _label('Judul'),
            TextField(
              controller: _judulC,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: _dekorasi('Contoh: Pancasila dan lambangnya'),
            ),
            const SizedBox(height: 8),
            _label('Mata pelajaran'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children:
                  daftarMapel
                      .map(
                        (m) => ChoiceChip(
                          label: Text(m),
                          selected: _mapel == m,
                          onSelected: (_) => setState(() => _mapel = m),
                        ),
                      )
                      .toList(),
            ),
            const SizedBox(height: 20),
            _label('Tanggal ujian (opsional)'),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pilihTanggal,
                    icon: const Icon(Icons.event),
                    label: Text(
                      _tanggal == null
                          ? 'Pilih tanggal'
                          : formatTanggal(_tanggal!),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                if (_tanggal != null)
                  IconButton(
                    tooltip: 'Hapus tanggal',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _tanggal = null),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _label('Catatan / isi materi'),
            TextField(
              controller: _isiC,
              minLines: 6,
              maxLines: 14,
              textCapitalization: TextCapitalization.sentences,
              decoration: _dekorasi('Tulis poin yang perlu dipelajari...'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(_error!, style: GoogleFonts.montserrat(color: Colors.redAccent)),
            ],
            const SizedBox(height: 24),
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
                          'Simpan',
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