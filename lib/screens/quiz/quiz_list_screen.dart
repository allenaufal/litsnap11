import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/quiz_model.dart';
import '../../services/quiz_service.dart';
import 'quiz_screen.dart';

class QuizListScreen extends StatefulWidget {
  const QuizListScreen({super.key});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  late final Stream<List<QuizInfo>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = QuizService().getQuizList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "Daftar Kuis",
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Pilih Kuis",
              style: GoogleFonts.montserrat(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: StreamBuilder<List<QuizInfo>>(
                stream: _stream,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return _pesan(
                      Icons.error_outline,
                      'Gagal memuat daftar kuis.\n\n${snap.error}',
                    );
                  }
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final quizzes = snap.data ?? [];
                  if (quizzes.isEmpty) {
                    return _pesan(
                      Icons.quiz_outlined,
                      'Belum ada kuis.\nJalankan seed data terlebih dahulu.',
                    );
                  }
                  return ListView.builder(
                    itemCount: quizzes.length,
                    itemBuilder: (context, index) => _kartu(context, quizzes[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartu(BuildContext context, QuizInfo quiz) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QuizScreen(quizId: quiz.id, quizTitle: quiz.title),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Color(0xFF4A90E2), Color(0xFF7B61FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.quiz_rounded, size: 40, color: Colors.white),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quiz.title,
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (quiz.totalQuestions > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${quiz.totalQuestions} soal',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  Widget _pesan(IconData icon, String teks) {
    return Center(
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
    );
  }
}