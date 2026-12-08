import 'package:flutter_test/flutter_test.dart';
import 'package:aptiquest/data/question_bank.dart';

void main() {
  test('QuestionBank has valid, uniquely identified questions', () {
    final all = QuestionBank.getAllQuestions();
    expect(all, isNotEmpty);

    final ids = <String>{};
    for (final q in all) {
      expect(ids.add(q.id), isTrue, reason: 'Duplicate question id: ${q.id}');
      expect(q.questionText.trim(), isNotEmpty, reason: 'Empty text on ${q.id}');
      expect(q.explanation.trim(), isNotEmpty, reason: 'Empty explanation on ${q.id}');
      expect(q.topic.trim(), isNotEmpty, reason: 'Empty topic on ${q.id}');
      expect(q.options.length, greaterThanOrEqualTo(4), reason: 'Too few options on ${q.id}');
      expect(q.correctAnswerIndex, inInclusiveRange(0, q.options.length - 1),
          reason: 'Out-of-range answer index on ${q.id}');
      expect(['Easy', 'Medium', 'Hard'], contains(q.difficulty),
          reason: 'Invalid difficulty on ${q.id}');
      expect(q.points, greaterThan(0), reason: 'Non-positive points on ${q.id}');
      expect(q.timeLimitSeconds, greaterThan(0), reason: 'Non-positive timer on ${q.id}');
    }
  });
}
