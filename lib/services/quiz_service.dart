import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';

class QuizService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Daftar semua kuis (koleksi `quiz`), diurutkan berdasarkan field `order`.
  Stream<List<QuizInfo>> getQuizList() {
    return _db.collection('quiz').snapshots().map((snapshot) {
      final list =
          snapshot.docs.map((d) => QuizInfo.fromMap(d.id, d.data())).toList();
      list.sort((a, b) {
        final c = a.order.compareTo(b.order);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
      return list;
    });
  }

  /// Soal untuk satu kuis, diambil sekali (supaya soal tidak berubah saat dikerjakan)
  /// dan diurutkan berdasarkan field `order`.
  Future<List<QuizQuestion>> getQuestions(String kategori) async {
    final snapshot =
        await _db
            .collection('quiz')
            .doc(kategori)
            .collection('questions')
            .get();

    final docs = snapshot.docs.toList();
    docs.sort((a, b) {
      final oa = (a.data()['order'] as num?)?.toInt() ?? 9999;
      final ob = (b.data()['order'] as num?)?.toInt() ?? 9999;
      final c = oa.compareTo(ob);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
    return docs.map((d) => QuizQuestion.fromMap(d.data())).toList();
  }

  /// Versi stream (tetap dipertahankan agar kode lama tidak rusak).
  Stream<List<QuizQuestion>> getQuiz(String kategori) {
    return _db
        .collection('quiz')
        .doc(kategori)
        .collection('questions')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => QuizQuestion.fromMap(doc.data()))
              .toList();
        });
  }
}