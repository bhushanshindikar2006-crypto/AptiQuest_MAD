import 'package:flutter_test/flutter_test.dart';
import 'package:aptiquest/controllers/game_controller.dart';
import 'package:aptiquest/models/question_model.dart';

List<QuestionModel> _sampleQuestions({int count = 3}) {
  return List.generate(
    count,
    (i) => QuestionModel(
      id: 'test_$i',
      topic: 'Quantitative Aptitude',
      subtopic: 'Percentages',
      questionText: 'Question $i?',
      options: ['A', 'B', 'C', 'D'],
      correctAnswerIndex: 1,
      explanation: 'Explanation $i',
      difficulty: 'Easy',
      points: 10,
      timeLimitSeconds: 45,
    ),
  );
}

void main() {
  group('GameController', () {
    test('tracks maxCombo even after a later wrong answer', () {
      final gc = GameController();
      gc.configure(
        mode: GameMode.practice,
        topic: 'Quantitative Aptitude',
        difficulty: 'Easy',
        questionCount: 3,
      );
      gc.startGame(_sampleQuestions(count: 3));

      gc.submitAnswer(1); // correct -> combo 1
      gc.nextQuestion();
      gc.submitAnswer(1); // correct -> combo 2 (maxCombo = 2)
      gc.nextQuestion();
      gc.submitAnswer(0); // wrong -> combo resets to 0
      gc.finishGame();

      final result = gc.buildResult(userId: 'u1', testName: 'Test');
      expect(result.correctAnswers, 2);
      expect(result.maxCombo, 2);
      gc.dispose();
    });

    test('blocks +10s powerup in practice mode and applies 50/50', () {
      final gc = GameController();
      gc.configure(
        mode: GameMode.practice,
        topic: 'Quantitative Aptitude',
        difficulty: 'Easy',
        questionCount: 2,
      );
      gc.startGame(_sampleQuestions(count: 2));

      final initialTime = gc.timerSeconds;
      gc.usePowerUp('time');
      expect(gc.timerSeconds, initialTime);
      expect(gc.powerUps.firstWhere((p) => p.id == 'time').remaining, 2);

      gc.usePowerUp('fifty');
      expect(gc.eliminatedOptions.length, 2);
      expect(gc.eliminatedOptions.contains(1), isFalse);
      gc.dispose();
    });

    test('challenge mode deducts half points on wrong answer', () {
      final gc = GameController();
      gc.configure(
        mode: GameMode.challenge,
        topic: 'Quantitative Aptitude',
        difficulty: 'Easy',
        questionCount: 2,
      );
      gc.startGame(_sampleQuestions(count: 2));

      gc.submitAnswer(1); // +10 * 1.1 + speed bonus (>= 11)
      final afterCorrect = gc.score;
      expect(afterCorrect, greaterThan(10));

      gc.nextQuestion();
      gc.submitAnswer(0); // wrong -> -5
      expect(gc.score, afterCorrect - 5);
      gc.dispose();
    });

    test('survival mode ends on timeout (-1) as well as wrong answer', () {
      final gc = GameController();
      gc.configure(
        mode: GameMode.survival,
        topic: 'Quantitative Aptitude',
        difficulty: 'Easy',
        questionCount: 3,
      );
      gc.startGame(_sampleQuestions(count: 3));

      gc.submitAnswer(-1); // timeout
      expect(gc.state, GameState.answered);
      gc.finishGame();
      final result = gc.buildResult(userId: 'u1', testName: 'Survival');
      expect(result.totalQuestions, 1);
      expect(result.correctAnswers, 0);
      gc.dispose();
    });

    test('resetGame clears state back to idle', () {
      final gc = GameController();
      gc.configure(
        mode: GameMode.timed,
        topic: 'Mixed',
        difficulty: 'All',
        questionCount: 2,
      );
      gc.startGame(_sampleQuestions(count: 2));
      gc.submitAnswer(1);
      gc.resetGame();

      expect(gc.state, GameState.idle);
      expect(gc.questions, isEmpty);
      expect(gc.score, 0);
      expect(gc.maxCombo, 0);
      gc.dispose();
    });
  });
}
