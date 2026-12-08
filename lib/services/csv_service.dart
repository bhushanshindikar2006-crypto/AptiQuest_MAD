// CSV Service for Faculty Question Upload
// Expected CSV format (with header row):
// Question,Option A,Option B,Option C,Option D,Correct Answer Index,Topic,Subtopic,Difficulty,Points
// Correct Answer Index is 0-based (0=A, 1=B, 2=C, 3=D)

import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/question_model.dart';

class CsvParseError {
  final int row;
  final String message;
  CsvParseError({required this.row, required this.message});
}

class CsvUploadResult {
  final int uploaded;
  final int failed;
  final List<CsvParseError> errors;
  CsvUploadResult({required this.uploaded, required this.failed, required this.errors});
}

class CsvService {
  FirebaseFirestore? _db;
  CsvService({FirebaseFirestore? firestore}) : _db = firestore;
  FirebaseFirestore get _firestore => _db ??= FirebaseFirestore.instance;

  /// Picks a CSV file and returns its raw content as a UTF-8 String.
  /// Returns null if user cancelled or an error occurred.
  Future<String?> pickCsvFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return null;

      final file = result.files.first;
      if (file.bytes != null) {
        return utf8.decode(file.bytes!, allowMalformed: true);
      } else if (file.path != null) {
        return await File(file.path!).readAsString(encoding: utf8);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick file: $e');
    }
  }

  /// Parses CSV content into a list of [QuestionModel] objects.
  /// Row 0 is treated as the header and skipped.
  /// Returns a tuple of (valid questions, parse errors).
  (List<QuestionModel>, List<CsvParseError>) parseCsv(String csvContent) {
    final normalized = csvContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rows = const CsvToListConverter().convert(normalized, eol: '\n');
    final questions = <QuestionModel>[];
    final errors = <CsvParseError>[];

    if (rows.isEmpty) {
      errors.add(CsvParseError(row: 0, message: 'CSV file is empty.'));
      return (questions, errors);
    }

    final batchTimestamp = DateTime.now().microsecondsSinceEpoch;

    // Skip header row (row index 0)
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((cell) => cell.toString().trim().isEmpty)) continue;

      if (row.length < 10) {
        errors.add(CsvParseError(
          row: i + 1,
          message: 'Row ${i + 1}: Expected 10 columns, found ${row.length}. '
              'Format: Question, A, B, C, D, Correct Index (0-3), Topic, Subtopic, Difficulty, Points',
        ));
        continue;
      }

      try {
        final questionText = row[0].toString().trim();
        final optA = row[1].toString().trim();
        final optB = row[2].toString().trim();
        final optC = row[3].toString().trim();
        final optD = row[4].toString().trim();
        final correctIndex = int.tryParse(row[5].toString().trim());
        final topic = row[6].toString().trim();
        final subtopic = row[7].toString().trim();
        final difficulty = row[8].toString().trim();
        final parsedPoints = int.tryParse(row[9].toString().trim());
        final points = (parsedPoints != null && parsedPoints > 0) ? parsedPoints : 10;

        if (questionText.isEmpty) {
          errors.add(CsvParseError(row: i + 1, message: 'Row ${i + 1}: Question text is empty.'));
          continue;
        }
        if ([optA, optB, optC, optD].any((o) => o.isEmpty)) {
          errors.add(CsvParseError(row: i + 1, message: 'Row ${i + 1}: One or more options are empty.'));
          continue;
        }
        if (correctIndex == null || correctIndex < 0 || correctIndex > 3) {
          errors.add(CsvParseError(row: i + 1, message: 'Row ${i + 1}: Correct Answer Index must be 0, 1, 2, or 3.'));
          continue;
        }
        if (topic.isEmpty) {
          errors.add(CsvParseError(row: i + 1, message: 'Row ${i + 1}: Topic is empty.'));
          continue;
        }
        if (!['Easy', 'Medium', 'Hard'].contains(difficulty)) {
          errors.add(CsvParseError(row: i + 1, message: 'Row ${i + 1}: Difficulty must be Easy, Medium, or Hard (got "$difficulty").'));
          continue;
        }

        questions.add(QuestionModel(
          id: 'csv_${batchTimestamp}_$i',
          questionText: questionText,
          options: [optA, optB, optC, optD],
          correctAnswerIndex: correctIndex,
          topic: topic,
          subtopic: subtopic,
          difficulty: difficulty,
          points: points,
          explanation: '',
          timeLimitSeconds: difficulty == 'Hard' ? 30 : difficulty == 'Medium' ? 45 : 60,
        ));
      } catch (e) {
        errors.add(CsvParseError(row: i + 1, message: 'Row ${i + 1}: Unexpected parse error: $e'));
      }
    }

    return (questions, errors);
  }

  /// Uploads a list of [QuestionModel] to Firestore in batches of 400.
  /// Returns a [CsvUploadResult] summarizing success and failure counts.
  Future<CsvUploadResult> uploadQuestions(
    List<QuestionModel> questions,
    List<CsvParseError> parseErrors,
  ) async {
    int uploaded = 0;
    int failedBatchRows = 0;
    final uploadErrors = <CsvParseError>[...parseErrors];

    // Firestore batch write supports up to 500 ops per batch
    const batchSize = 400;
    for (int start = 0; start < questions.length; start += batchSize) {
      final batch = _firestore.batch();
      final chunk = questions.sublist(
        start,
        (start + batchSize).clamp(0, questions.length),
      );
      try {
        for (final q in chunk) {
          final docRef = _firestore.collection('questions').doc(q.id);
          batch.set(docRef, q.toMap());
        }
        await batch.commit();
        uploaded += chunk.length;
      } catch (e) {
        failedBatchRows += chunk.length;
        uploadErrors.add(CsvParseError(
          row: start + 1,
          message: 'Batch upload failed (rows ${start + 1}–${start + chunk.length}): $e',
        ));
      }
    }

    return CsvUploadResult(
      uploaded: uploaded,
      failed: parseErrors.length + failedBatchRows,
      errors: uploadErrors,
    );
  }

  /// Convenience: pick → parse → upload in one call.
  /// Returns null if user cancelled file picking.
  Future<CsvUploadResult?> pickParseAndUpload() async {
    final content = await pickCsvFile();
    if (content == null) return null;
    final (questions, errors) = parseCsv(content);
    return await uploadQuestions(questions, errors);
  }
}
