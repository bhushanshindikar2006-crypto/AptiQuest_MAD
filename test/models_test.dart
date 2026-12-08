import 'package:flutter_test/flutter_test.dart';
import 'package:aptiquest/models/test_model.dart';
import 'package:aptiquest/models/user_model.dart';

void main() {
  group('UserModel', () {
    test('computes level, accuracy, and levelTitle correctly', () {
      final user = UserModel(
        uid: 'u1',
        email: 'a@b.com',
        createdAt: DateTime(2026, 1, 1),
        totalQuestionsAttempted: 20,
        totalCorrectAnswers: 15,
        totalPoints: 1250,
      );

      expect(user.accuracy, 75.0);
      expect(user.level, 3);
      expect(user.pointsToNextLevel, 250);
      expect(user.levelProgress, 0.5);
      expect(user.levelTitle, 'Beginner');
    });

    test('round-trips toMap and fromMap safely', () {
      final original = UserModel(
        uid: 'u2',
        email: 'faculty@college.edu',
        displayName: 'Prof. Rao',
        createdAt: DateTime(2026, 2, 10),
        role: 'faculty',
        badges: ['first_step'],
      );
      final parsed = UserModel.fromMap(original.toMap(), original.uid);

      expect(parsed.uid, 'u2');
      expect(parsed.role, 'faculty');
      expect(parsed.displayName, 'Prof. Rao');
      expect(parsed.badges, ['first_step']);
    });
  });

  group('TestResultModel', () {
    test('computes accuracy and handles map serialization', () {
      final res = TestResultModel(
        id: 'r1',
        userId: 'u1',
        testName: 'Quant Practice',
        topic: 'Quantitative Aptitude',
        questionResults: [
          QuestionResult(
            questionId: 'q001',
            questionText: 'Q1',
            selectedAnswer: 1,
            correctAnswer: 1,
            isCorrect: true,
            timeTakenSeconds: 12,
            pointsEarned: 10,
          ),
        ],
        totalQuestions: 2,
        correctAnswers: 1,
        totalPoints: 10,
        timeTakenSeconds: 20,
        completedAt: DateTime(2026, 3, 1),
        difficulty: 'Easy',
        gameMode: 'timed',
        maxCombo: 1,
      );

      expect(res.accuracy, 50.0);
      final parsed = TestResultModel.fromMap(res.toMap(), res.id);
      expect(parsed.gameMode, 'timed');
      expect(parsed.questionResults.length, 1);
      expect(parsed.questionResults.first.isCorrect, isTrue);
    });
  });
}
