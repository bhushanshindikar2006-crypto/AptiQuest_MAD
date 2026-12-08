class QuestionModel {
  final String id;
  final String topic;
  final String subtopic;
  final String questionText;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;
  final String difficulty;
  final List<String> tags;
  final int timeLimitSeconds;
  final int points;

  QuestionModel({
    required this.id,
    required this.topic,
    required this.subtopic,
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
    required this.difficulty,
    this.tags = const [],
    this.timeLimitSeconds = 60,
    this.points = 10,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'topic': topic, 'subtopic': subtopic,
    'questionText': questionText, 'options': options,
    'correctAnswerIndex': correctAnswerIndex, 'explanation': explanation,
    'difficulty': difficulty, 'tags': tags,
    'timeLimitSeconds': timeLimitSeconds, 'points': points,
  };

  factory QuestionModel.fromMap(Map<String, dynamic> map, String id) => QuestionModel(
    id: id, topic: map['topic'] ?? '', subtopic: map['subtopic'] ?? '',
    questionText: map['questionText'] ?? '', options: List<String>.from(map['options'] ?? []),
    correctAnswerIndex: map['correctAnswerIndex'] ?? 0, explanation: map['explanation'] ?? '',
    difficulty: map['difficulty'] ?? 'Easy', tags: List<String>.from(map['tags'] ?? []),
    timeLimitSeconds: map['timeLimitSeconds'] ?? 60, points: map['points'] ?? 10,
  );

  bool isCorrectAnswer(int i) => i == correctAnswerIndex;
}
