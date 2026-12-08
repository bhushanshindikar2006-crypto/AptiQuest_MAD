import 'package:flutter_test/flutter_test.dart';
import 'package:aptiquest/services/csv_service.dart';

void main() {
  group('CsvService.parseCsv', () {
    test('parses valid CRLF CSV with UTF-8 symbols', () {
      final csv = [
        'Question,Option A,Option B,Option C,Option D,Correct,Topic,Subtopic,Difficulty,Points',
        '"What is 10% of ₹200?",₹10,₹20,₹30,₹40,1,Quantitative Aptitude,Percentages,Easy,15',
      ].join('\r\n');

      final (questions, errors) = CsvService().parseCsv(csv);
      expect(errors, isEmpty);
      expect(questions.length, 1);
      expect(questions.first.questionText, 'What is 10% of ₹200?');
      expect(questions.first.options, ['₹10', '₹20', '₹30', '₹40']);
      expect(questions.first.correctAnswerIndex, 1);
      expect(questions.first.points, 15);
      expect(questions.first.timeLimitSeconds, 60);
    });

    test('collects row errors for invalid rows while keeping valid ones', () {
      final csv = [
        'Question,A,B,C,D,Idx,Topic,Subtopic,Diff,Pts',
        'Valid Q?,1,2,3,4,0,Logical Reasoning,Series,Medium,20',
        'Bad Index?,1,2,3,4,9,Logical Reasoning,Series,Easy,10',
        'Bad Diff?,1,2,3,4,1,Logical Reasoning,Series,Extreme,10',
        'Too Few,1,2',
      ].join('\n');

      final (questions, errors) = CsvService().parseCsv(csv);
      expect(questions.length, 1);
      expect(errors.length, 3);
    });
  });
}
