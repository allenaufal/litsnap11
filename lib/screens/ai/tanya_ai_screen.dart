import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/ai_service.dart';

class _Pesan {
  String teks;
  final bool dariSaya;
  final bool galat;

  _Pesan(this.teks, {this.dariSaya = false, this.galat = false});
}

/// Chat dengan tutor AI. Bisa dibuka umum, atau dengan konteks satu materi.
class TanyaAiScreen extends StatefulWidget {
  final String? judulMateri;
  final String? isiMateri;

  /// Pertanyaan yang langsung dikirim saat layar dibuka (mis. "Rangkum").
  final String? pertanyaanAwal;

  const TanyaAiScreen({
    super.key,
    this.judulMateri,
    this.isiMateri,
    this.pertanyaanAwal,
  });

  @override
  State<TanyaAiScreen> createState() => _TanyaAiScreenState();
}

class _TanyaAiScreenState extends State<TanyaAiScreen> {
  final _ai = AiService();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_Pesan> _pesan = [];

  ChatSession? _chat;
  bool _menunggu = false;

  @override
  void initState() {
    super.initState();
    final awal = widget.pertanyaanAwal;
    if (awal != null && AiService.didukung) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _kirim(awal));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String? get _konteks {
    if (widget.isiMateri == null) return null;
    return '${widget.judulMateri ?? ''}\n${widget.isiMateri}';
  }

  Future<void> _kirim([String? teksLangsung]) async {
    final teks = (teksLangsung ?? _input.text).trim();
    if (teks.isEmpty || _menunggu || !mounted) return;

    final jawaban = _Pesan('');
    setState(() {
      _menunggu = true;
      _input.clear();
      _pesan.add(_Pesan(teks, dariSaya: true));
      _pesan.add(jawaban);
    });
    _keBawah();

    try {
      final chat = _chat ??= _ai.mulaiChat(materi: _konteks);
      final aliran = chat
          .sendMessageStream(Content.text(teks))
          .timeout(AiService.batasWaktu);
      await for (final potongan in aliran) {
        if (!mounted) return;
        setState(() => jawaban.teks += potongan.text ?? '');
        _keBawah();
      }
      if (jawaban.teks.trim().isEmpty) throw Exception('Jawaban kosong');
    } catch (e) {
      // Sesi dibuat ulang agar permintaan yang gagal tidak menahan antrean.
      final riwayat = _chat?.history.toList();
      _chat = null;
      try {
        _chat = _ai.mulaiChat(materi: _konteks, riwayat: riwayat);
      } catch (_) {
        // Dicoba lagi pada pengiriman berikutnya.
      }
      if (!mounted) return;
      setState(() {
        _pesan.remove(jawaban);
        _pesan.add(_Pesan(AiService.pesanGalat(e), galat: true));
        _input.text = teks; // supaya mudah dikirim ulang
      });
    } finally {
      if (mounted) {
        setState(() => _menunggu = false);
        _keBawah();
      }
    }
  }

  void _keBawah() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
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
          'Tanya AI',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: !AiService.didukung
          ? const Center(
              child: Text('Fitur AI belum tersedia di perangkat ini.'),
            )
          : SafeArea(
              child: Column(
                children: [
                  if (widget.judulMateri != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Materi: ${widget.judulMateri}',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  Expanded(child: _pesan.isEmpty ? _kosong() : _daftar()),
                  Text(
                    'Jawaban AI bisa keliru. Jangan kirim data pribadi.',
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      color: Colors.black45,
                    ),
                  ),
                  _kotakInput(),
                ],
              ),
            ),
    );
  }

  Widget _kosong() {
    final contoh = widget.isiMateri != null
        ? [
            'Rangkum materi ini',
            'Jelaskan dengan contoh',
            'Buatkan 3 soal latihan',
          ]
        : [
            'Jelaskan fotosintesis',
            'Bagaimana cara menghafal yang efektif?',
            'Bantu aku memahami pecahan',
          ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.auto_awesome, size: 60, color: Color(0xFF7B61FF)),
            const SizedBox(height: 12),
            Text(
              'Mau belajar apa hari ini?',
              style: GoogleFonts.montserrat(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final c in contoh)
                  ActionChip(label: Text(c), onPressed: () => _kirim(c)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _daftar() {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      itemCount: _pesan.length,
      itemBuilder: (context, i) {
        final p = _pesan[i];
        return Align(
          alignment: p.dariSaya ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
            ),
            decoration: BoxDecoration(
              color: p.galat
                  ? Colors.red.shade50
                  : p.dariSaya
                  ? const Color(0xFF7B61FF)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: p.teks.isEmpty
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : SelectableText(
                    p.teks,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      height: 1.4,
                      color: p.dariSaya ? Colors.white : Colors.black87,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _kotakInput() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              minLines: 1,
              maxLines: 4,
              maxLength: 1000,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _kirim(),
              decoration: InputDecoration(
                hintText: 'Tulis pertanyaanmu...',
                counterText: '',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Kirim',
            onPressed: _menunggu ? null : () => _kirim(),
            icon: const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}
