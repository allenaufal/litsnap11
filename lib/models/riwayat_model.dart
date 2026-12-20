import 'package:cloud_firestore/cloud_firestore.dart';

class RiwayatModel {
  final String id;
  final String quizId;
  final String quizTitle;
  final int score;
  final int total;
  final DateTime? createdAt;

  RiwayatModel({
    required this.id,
    required this.quizId,
    required this.quizTitle,
    required this.score,
    required this.total,
    this.createdAt,
  });

  double get percent => total == 0 ? 0 : score / total;
  bool get lulus => percent >= 0.6;

  factory RiwayatModel.fromMap(String id, Map<String, dynamic> data) {
    final ts = data['createdAt'];
    return RiwayatModel(
      id: id,
      quizId: data['quizId'] ?? '',
      quizTitle: data['quizTitle'] ?? '',
      score: (data['score'] as num?)?.toInt() ?? 0,
      total: (data['total'] as num?)?.toInt() ?? 0,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}