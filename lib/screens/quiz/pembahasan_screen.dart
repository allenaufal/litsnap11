import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/jawaban_kuis.dart';
import '../../services/ai_service.dart';

class PembahasanScreen extends StatefulWidget {
  final List<JawabanKuis> jawaban;

  const PembahasanScreen({super.key, required this.jawaban});

  @override
  State<PembahasanScreen> createState() => _PembahasanScreenState();
}

class _PembahasanScreenState extends State<PembahasanScreen> {
  final _ai = AiService();

  // Disimpan di sini agar tidak hilang saat daftar digulir.
  final Map<int, String> _penjelasan = {};
  final Set<int> _memuat = {};
  final Set<int> _gagal = {};

  Future<void> _jelaskan(int i) async {
    final j = widget.jawaban[i];
    setState(() {
      _memuat.add(i);
      _penjelasan.remove(i);
    });
    String hasil;
    bool gagal = false;
    try {
      hasil = await _ai.bahasSoal(
        soal: j.soal,
        pilihan: j.pilihan,
        kunci: j.kunci,
        dipilih: j.dipilih,
      );
    } catch (e) {
      hasil = AiService.pesanGalat(e);
      gagal = true;
    }
    if (!mounted) return;
    setState(() {
      _memuat.remove(i);
      _penjelasan[i] = hasil;
      gagal ? _gagal.add(i) : _gagal.remove(i);
    });
  }

  String _teksPilihan(JawabanKuis j, int i) =>
      i >= 0 && i < j.pilihan.length ? j.pilihan[i] : '-';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
        title: Text(
          'Pembahasan',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: widget.jawaban.length,
        itemBuilder: (context, i) {
          final j = widget.jawaban[i];
          final teks = _penjelasan[i];
          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${i + 1}. ${j.soal}',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jawabanmu: ${_teksPilihan(j, j.dipilih)}',
                    style: GoogleFonts.montserrat(
                      color: j.benar
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ),
                  if (!j.benar)
                    Text(
                      'Jawaban benar: ${_teksPilihan(j, j.kunci)}',
                      style: GoogleFonts.montserrat(
                        color: Colors.green.shade700,
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (teks != null)
                    SelectableText(
                      teks,
                      style: GoogleFonts.montserrat(fontSize: 14, height: 1.4),
                    ),
                  if (_memuat.contains(i))
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: LinearProgressIndicator(),
                    )
                  else if (AiService.didukung &&
                      (teks == null || _gagal.contains(i)))
                    TextButton.icon(
                      onPressed: () => _jelaskan(i),
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(
                        teks == null ? 'Jelaskan dengan AI' : 'Coba lagi',
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
