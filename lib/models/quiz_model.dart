/// Satu soal kuis: quiz/{kuisId}/questions/{soalId}
class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> data) {
    return QuizQuestion(
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? const []),
      correctIndex: (data['correctIndex'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Informasi satu kuis untuk daftar kuis: quiz/{kuisId}
class QuizInfo {
  final String id;
  final String title;
  final int totalQuestions;
  final int order;

  QuizInfo({
    required this.id,
    required this.title,
    required this.totalQuestions,
    required this.order,
  });

  factory QuizInfo.fromMap(String id, Map<String, dynamic> data) {
    return QuizInfo(
      id: id,
      title: data['title'] ?? id,
      totalQuestions: (data['totalQuestions'] as num?)?.toInt() ?? 0,
      order: (data['order'] as num?)?.toInt() ?? 9999,
    );
  }
}