class TestResultModel {
  final String id;
  final String userId;
  final String testName;
  final String topic;
  final List<QuestionResult> questionResults;
  final int totalQuestions;
  final int correctAnswers;
  final int totalPoints;
  final int timeTakenSeconds;
  final DateTime completedAt;
  final String difficulty;
  final String gameMode;
  final int maxCombo;

  TestResultModel({
    required this.id,
    required this.userId,
    required this.testName,
    required this.topic,
    required this.questionResults,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.totalPoints,
    required this.timeTakenSeconds,
    required this.completedAt,
    required this.difficulty,
    this.gameMode = 'practice',
    this.maxCombo = 0,
  });

  double get accuracy => totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0;
  double get percentage => totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0;

  Map<String, dynamic> toMap() => {
    'id': id, 'userId': userId, 'testName': testName, 'topic': topic,
    'questionResults': questionResults.map((q) => q.toMap()).toList(),
    'totalQuestions': totalQuestions, 'correctAnswers': correctAnswers,
    'totalPoints': totalPoints, 'timeTakenSeconds': timeTakenSeconds,
    'completedAt': completedAt.toIso8601String(), 'difficulty': difficulty,
    'gameMode': gameMode, 'maxCombo': maxCombo,
  };

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    if (value != null) {
      try {
        final dt = (value as dynamic).toDate();
        if (dt is DateTime) return dt;
      } catch (_) {}
    }
    return DateTime.now();
  }

  factory TestResultModel.fromMap(Map<String, dynamic> map, String id) => TestResultModel(
    id: id, userId: map['userId'] ?? '', testName: map['testName'] ?? '',
    topic: map['topic'] ?? '',
    questionResults: (map['questionResults'] as List? ?? [])
        .map((q) => QuestionResult.fromMap(Map<String, dynamic>.from(q as Map)))
        .toList(),
    totalQuestions: map['totalQuestions'] ?? 0, correctAnswers: map['correctAnswers'] ?? 0,
    totalPoints: map['totalPoints'] ?? 0, timeTakenSeconds: map['timeTakenSeconds'] ?? 0,
    completedAt: _parseDate(map['completedAt']),
    difficulty: map['difficulty'] ?? 'Easy',
    gameMode: map['gameMode'] ?? 'practice',
    maxCombo: map['maxCombo'] ?? 0,
  );
}

class QuestionResult {
  final String questionId;
  final String questionText;
  final int selectedAnswer;
  final int correctAnswer;
  final bool isCorrect;
  final int timeTakenSeconds;
  final int pointsEarned;

  QuestionResult({
    required this.questionId,
    required this.questionText,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.timeTakenSeconds,
    required this.pointsEarned,
  });

  Map<String, dynamic> toMap() => {
    'questionId': questionId, 'questionText': questionText,
    'selectedAnswer': selectedAnswer, 'correctAnswer': correctAnswer,
    'isCorrect': isCorrect, 'timeTakenSeconds': timeTakenSeconds,
    'pointsEarned': pointsEarned,
  };

  factory QuestionResult.fromMap(Map<String, dynamic> map) => QuestionResult(
    questionId: map['questionId'] ?? '', questionText: map['questionText'] ?? '',
    selectedAnswer: map['selectedAnswer'] ?? -1, correctAnswer: map['correctAnswer'] ?? 0,
    isCorrect: map['isCorrect'] ?? false, timeTakenSeconds: map['timeTakenSeconds'] ?? 0,
    pointsEarned: map['pointsEarned'] ?? 0,
  );
}
