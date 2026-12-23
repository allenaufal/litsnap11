import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/jawaban_kuis.dart';
import 'quiz_result_screen.dart';

/// Satu soal (dipakai hanya di file ini).
class _Soal {
  final String question;
  final List<String> options;
  final int correctIndex;

  _Soal({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

class QuizScreen extends StatefulWidget {
  final String quizId;
  final String quizTitle;

  const QuizScreen({super.key, required this.quizId, required this.quizTitle});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentQuestion = 0;
  int score = 0;
  final List<JawabanKuis> jawaban = [];

  List<_Soal> questions = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Mengambil soal dari Firestore: quiz/{quizId}/questions
  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final snap =
          await FirebaseFirestore.instance
              .collection('quiz')
              .doc(widget.quizId)
              .collection('questions')
              .get();

      final docs = snap.docs.toList();
      docs.sort((a, b) {
        final oa = (a.data()['order'] as num?)?.toInt() ?? 9999;
        final ob = (b.data()['order'] as num?)?.toInt() ?? 9999;
        final c = oa.compareTo(ob);
        return c != 0 ? c : a.id.compareTo(b.id);
      });

      final data =
          docs.map((d) {
            final m = d.data();
            return _Soal(
              question: (m['question'] ?? '').toString(),
              options: List<String>.from(m['options'] ?? const []),
              correctIndex: (m['correctIndex'] as num?)?.toInt() ?? 0,
            );
          }).toList();

      if (!mounted) return;
      setState(() {
        questions = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void selectAnswer(int selected) {
    final soal = questions[currentQuestion];
    jawaban.add(
      JawabanKuis(
        soal: soal.question,
        pilihan: soal.options,
        kunci: soal.correctIndex,
        dipilih: selected,
      ),
    );

    if (selected == questions[currentQuestion].correctIndex) {
      score++;
    }

    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (_) => QuizResultScreen(
                score: score,
                total: questions.length,
                quizTitle: widget.quizTitle,
                quizId: widget.quizId,
                jawaban: jawaban,
              ),
        ),
      );
    }
  }

  PreferredSizeWidget _appBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
      title: Text(
        widget.quizTitle,
        style: GoogleFonts.montserrat(
          color: const Color(0xFF4A90E2),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _pesan(IconData icon, String teks, {bool coba = false}) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: _appBar(),
      body: Center(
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
                style: GoogleFonts.montserrat(
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),
              if (coba) ...[
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _load,
                  child: const Text('Coba lagi'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6FF),
        appBar: _appBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return _pesan(
        Icons.error_outline,
        'Gagal memuat soal.\n\n$error',
        coba: true,
      );
    }

    if (questions.isEmpty) {
      return _pesan(Icons.quiz_outlined, 'Belum ada soal untuk kuis ini.');
    }

    final q = questions[currentQuestion];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: _appBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Soal ${currentQuestion + 1} dari ${questions.length}",
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: (currentQuestion + 1) / questions.length,
              color: const Color(0xFF7B61FF),
              backgroundColor: Colors.grey[300],
            ),

            const SizedBox(height: 30),

            // Pertanyaan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                q.question,
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Pilihan jawaban
            ...List.generate(
              q.options.length,
              (i) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(15),
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF4A90E2),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: Color(0xFF4A90E2)),
                    ),
                  ),
                  onPressed: () => selectAnswer(i),
                  child: Text(
                    q.options[i],
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(fontSize: 16),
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