import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/jawaban_kuis.dart';
import 'pembahasan_screen.dart';

class QuizResultScreen extends StatefulWidget {
  final int score;
  final int total;
  final String quizTitle;
  final String quizId;
  final List<JawabanKuis> jawaban;

  const QuizResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.quizTitle,
    this.quizId = '',
    this.jawaban = const [],
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  @override
  void initState() {
    super.initState();
    _simpanRiwayat();
  }

  // Menyimpan hasil ke users/{uid}/riwayat (dibaca oleh layar Riwayat Belajar).
  // Kegagalan menyimpan tidak mengganggu tampilan hasil.
  Future<void> _simpanRiwayat() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('riwayat')
          .add({
            'quizId': widget.quizId,
            'quizTitle': widget.quizTitle,
            'score': widget.score,
            'total': widget.total,
            'createdAt': FieldValue.serverTimestamp(),
          });
    } catch (_) {
      // abaikan
    }
  }

  @override
  Widget build(BuildContext context) {
    final double percent =
        widget.total == 0 ? 0 : widget.score / widget.total;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
        title: Text(
          "Hasil Kuis",
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.quizTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              // Lingkaran skor
              Container(
                width: 150,
                height: 150,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF4A90E2), Color(0xFF7B61FF)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    "${widget.score} / ${widget.total}",
                    style: GoogleFonts.montserrat(
                      fontSize: 32,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              Text(
                percent >= 0.6
                    ? "🎉 Keren! Kamu lulus!"
                    : "✨ Tetap semangat belajar!",
                style: GoogleFonts.montserrat(fontSize: 18),
              ),

              const SizedBox(height: 40),

              if (widget.jawaban.isNotEmpty) ...[
                OutlinedButton.icon(
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => PembahasanScreen(jawaban: widget.jawaban),
                        ),
                      ),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Lihat Pembahasan'),
                ),
                const SizedBox(height: 16),
              ],

              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A90E2),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 30,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  "Kembali",
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}