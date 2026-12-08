import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../data/question_bank.dart';
import '../models/question_model.dart';
import '../models/test_model.dart';
import '../models/user_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Save test result and update user stats atomically where possible.
  Future<void> saveTestResult(TestResultModel result, UserModel currentUser) async {
    try {
      await _db.collection('results').doc(result.id).set(result.toMap());

      final today = DateTime.now();
      final lastActive = currentUser.lastActiveDate;
      int newStreak = currentUser.currentStreak;
      if (lastActive == null || _daysBetween(lastActive, today) > 1) {
        newStreak = 1;
      } else if (_daysBetween(lastActive, today) == 1) {
        newStreak = currentUser.currentStreak + 1;
      }
      final newLongest = newStreak > currentUser.longestStreak
          ? newStreak
          : currentUser.longestStreak;

      final newTotalTests = currentUser.totalTestsTaken + 1;
      final newAttempted = currentUser.totalQuestionsAttempted + result.totalQuestions;
      final earnedBadges = <String>[];
      if (!currentUser.badges.contains('first_step') && newTotalTests >= 1) {
        earnedBadges.add('first_step');
      }
      if (!currentUser.badges.contains('streak_7') && newStreak >= 7) {
        earnedBadges.add('streak_7');
      }
      if (!currentUser.badges.contains('streak_30') && newStreak >= 30) {
        earnedBadges.add('streak_30');
      }
      if (!currentUser.badges.contains('century') && newAttempted >= 100) {
        earnedBadges.add('century');
      }
      if (!currentUser.badges.contains('perfect_score') && result.accuracy == 100) {
        earnedBadges.add('perfect_score');
      }
      if (!currentUser.badges.contains('speed_demon') &&
          result.accuracy >= 80 &&
          result.timeTakenSeconds < result.totalQuestions * 15) {
        earnedBadges.add('speed_demon');
      }
      if (!currentUser.badges.contains('math_wizard') &&
          result.topic == 'Quantitative Aptitude' &&
          result.accuracy >= 90) {
        earnedBadges.add('math_wizard');
      }
      if (!currentUser.badges.contains('logic_master') &&
          result.topic == 'Logical Reasoning' &&
          result.accuracy >= 90) {
        earnedBadges.add('logic_master');
      }

      // Update topic-wise performance & weak/strong topic lists
      final topicPerf = Map<String, dynamic>.from(currentUser.topicWisePerformance);
      if (result.topic.isNotEmpty && result.topic != 'Mixed') {
        final prev = Map<String, dynamic>.from(
          (topicPerf[result.topic] as Map?) ?? {},
        );
        final prevCorrect = (prev['correct'] as num?)?.toInt() ?? 0;
        final prevTotal = (prev['total'] as num?)?.toInt() ?? 0;
        final prevTests = (prev['tests'] as num?)?.toInt() ?? 0;
        final prevPoints = (prev['points'] as num?)?.toInt() ?? 0;
        topicPerf[result.topic] = {
          'correct': prevCorrect + result.correctAnswers,
          'total': prevTotal + result.totalQuestions,
          'tests': prevTests + 1,
          'points': prevPoints + result.totalPoints,
        };
      }

      final weakTopics = <String>[];
      final strongTopics = <String>[];
      topicPerf.forEach((topic, raw) {
        if (raw is Map) {
          final total = (raw['total'] as num?)?.toInt() ?? 0;
          final correct = (raw['correct'] as num?)?.toInt() ?? 0;
          if (total > 0) {
            final pct = (correct / total) * 100;
            if (pct >= 80) {
              strongTopics.add(topic);
            } else if (pct < 60) {
              weakTopics.add(topic);
            }
          }
        }
      });

      final updatePayload = <String, dynamic>{
        'totalPoints': FieldValue.increment(result.totalPoints),
        'weeklyPoints': FieldValue.increment(result.totalPoints),
        'monthlyPoints': FieldValue.increment(result.totalPoints),
        'totalTestsTaken': FieldValue.increment(1),
        'totalQuestionsAttempted': FieldValue.increment(result.totalQuestions),
        'totalCorrectAnswers': FieldValue.increment(result.correctAnswers),
        'currentStreak': newStreak,
        'longestStreak': newLongest,
        'lastActiveDate': today.toIso8601String(),
        'topicWisePerformance': topicPerf,
        'weakTopics': weakTopics,
        'strongTopics': strongTopics,
      };
      if (earnedBadges.isNotEmpty) {
        updatePayload['badges'] = FieldValue.arrayUnion(earnedBadges);
      }

      await _db.collection('users').doc(currentUser.uid).update(updatePayload);
    } catch (e) {
      throw Exception('Failed to save result: $e');
    }
  }

  // Get user test history
  Future<List<TestResultModel>> getUserResults(String userId, {int limit = 10}) async {
    try {
      final snap = await _db
          .collection('results')
          .where('userId', isEqualTo: userId)
          .orderBy('completedAt', descending: true)
          .limit(limit)
          .get();
      return snap.docs.map((d) => TestResultModel.fromMap(d.data(), d.id)).toList();
    } catch (e) {
      debugPrint('getUserResults error: $e');
      return [];
    }
  }

  // Get leaderboard
  Future<List<UserModel>> getLeaderboard({String type = 'global', int limit = 20}) async {
    try {
      final orderField = type == 'weekly'
          ? 'weeklyPoints'
          : type == 'monthly'
              ? 'monthlyPoints'
              : 'totalPoints';
      final snap = await _db
          .collection('users')
          .orderBy(orderField, descending: true)
          .limit(limit)
          .get();
      return snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList();
    } catch (e) {
      debugPrint('getLeaderboard error: $e');
      return [];
    }
  }

  // Fetch faculty-uploaded questions from Firestore and merge with local QuestionBank.
  Future<List<QuestionModel>> getMergedQuestions({String? topic}) async {
    final local = (topic == null || topic == 'Mixed')
        ? QuestionBank.getAllQuestions()
        : QuestionBank.getByTopic(topic);

    try {
      Query<Map<String, dynamic>> query = _db.collection('questions');
      if (topic != null && topic != 'Mixed') {
        query = query.where('topic', isEqualTo: topic);
      }
      final snap = await query.get().timeout(const Duration(seconds: 5));
      final byId = <String, QuestionModel>{
        for (final q in local) q.id: q,
      };
      for (final doc in snap.docs) {
        final q = QuestionModel.fromMap(doc.data(), doc.id);
        if (q.questionText.isNotEmpty && q.options.length >= 2) {
          byId[q.id] = q;
        }
      }
      return byId.values.toList();
    } catch (e) {
      debugPrint('getMergedQuestions fallback to local bank: $e');
      return local;
    }
  }

  // Daily challenge pulling from merged local + Firestore question pool.
  Future<List<QuestionModel>> getDailyChallengeQuestions({int count = 10}) async {
    final all = await getMergedQuestions();
    all.shuffle();
    return all.take(count).toList();
  }

  // Update daily login streak safely
  Future<void> updateDailyLogin(UserModel user) async {
    final today = DateTime.now();
    final last = user.lastActiveDate;
    if (last != null && _daysBetween(last, today) == 0) return;

    int newStreak = user.currentStreak;
    if (last == null || _daysBetween(last, today) > 1) {
      newStreak = 1;
    } else {
      newStreak = user.currentStreak + 1;
    }

    try {
      final docRef = _db.collection('users').doc(user.uid);
      final existing = await docRef.get();
      if (!existing.exists) return;

      await docRef.update({
        'currentStreak': newStreak,
        'longestStreak': newStreak > user.longestStreak ? newStreak : user.longestStreak,
        'lastActiveDate': today.toIso8601String(),
        'totalPoints': FieldValue.increment(5),
      });
    } catch (e) {
      debugPrint('updateDailyLogin error: $e');
    }
  }

  int _daysBetween(DateTime a, DateTime b) {
    final aDate = DateTime(a.year, a.month, a.day);
    final bDate = DateTime(b.year, b.month, b.day);
    return bDate.difference(aDate).inDays;
  }
}
