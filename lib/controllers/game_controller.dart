import 'dart:async';
import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../models/test_model.dart';

enum GameMode { practice, timed, challenge, survival }
enum GameState { idle, loading, playing, paused, answered, finished }

class PowerUp {
  final String id;
  final String emoji;
  final String label;
  int remaining;
  PowerUp({required this.id, required this.emoji, required this.label, this.remaining = 2});
}

class GameController extends ChangeNotifier {
  // ─── Game Config ────────────────────────────────────────────────────────
  GameMode _mode = GameMode.practice;
  String _topic = '';
  String _difficulty = 'All';
  int _questionCount = 10;
  bool _isDailyChallenge = false;

  // ─── Game State ──────────────────────────────────────────────────────────
  GameState _state = GameState.idle;
  List<QuestionModel> _questions = [];
  int _currentIndex = 0;
  int _selectedAnswer = -1;
  bool _showExplanation = false;
  List<int?> _answers = [];
  List<QuestionResult> _results = [];

  // ─── Scoring ─────────────────────────────────────────────────────────────
  int _score = 0;
  int _comboCount = 0;
  int _maxCombo = 0;
  double _comboMultiplier = 1.0;
  int _speedBonus = 0;

  // ─── Timer ────────────────────────────────────────────────────────────────
  int _timerSeconds = 30;
  int _questionTimeUsed = 0;
  Timer? _timer;
  Timer? _survivalFinishTimer;

  // ─── Power-ups ────────────────────────────────────────────────────────────
  List<PowerUp> _powerUps = [];
  List<int> _eliminatedOptions = [];

  GameController() {
    _resetPowerUps();
  }

  // ─── Getters ──────────────────────────────────────────────────────────────
  GameMode get mode => _mode;
  GameState get state => _state;
  List<QuestionModel> get questions => _questions;
  int get currentIndex => _currentIndex;
  QuestionModel? get currentQuestion => _questions.isNotEmpty && _currentIndex < _questions.length ? _questions[_currentIndex] : null;
  int get selectedAnswer => _selectedAnswer;
  bool get answered => _selectedAnswer != -1 || (_state == GameState.answered);
  bool get showExplanation => _showExplanation;
  List<int?> get answers => _answers;
  int get score => _score;
  int get comboCount => _comboCount;
  int get maxCombo => _maxCombo;
  double get comboMultiplier => _comboMultiplier;
  int get timerSeconds => _timerSeconds;
  int get totalQuestions => _questions.length;
  double get progress => _questions.isEmpty ? 0 : (_currentIndex + 1) / _questions.length;
  List<PowerUp> get powerUps => _powerUps;
  List<int> get eliminatedOptions => _eliminatedOptions;
  List<QuestionResult> get results => _results;
  String get topic => _topic;
  String get difficulty => _difficulty;
  bool get timerEnabled => _mode != GameMode.practice;
  int get questionCount => _questionCount;
  bool get isDailyChallenge => _isDailyChallenge;

  // ─── Setup ────────────────────────────────────────────────────────────────
  void configure({
    required GameMode mode,
    required String topic,
    required String difficulty,
    required int questionCount,
    bool isDailyChallenge = false,
  }) {
    _mode = mode;
    _topic = topic;
    _difficulty = difficulty;
    _questionCount = questionCount;
    _isDailyChallenge = isDailyChallenge;
    _resetPowerUps();
    notifyListeners();
  }

  void _resetPowerUps() {
    _powerUps = [
      PowerUp(id: 'skip', emoji: '⏭', label: 'Skip', remaining: 2),
      PowerUp(id: 'fifty', emoji: '50/50', label: '50/50', remaining: 2),
      PowerUp(id: 'time', emoji: '⏱+', label: '+10s', remaining: 2),
    ];
  }

  // ─── Start Game ───────────────────────────────────────────────────────────
  void startGame(List<QuestionModel> questions) {
    _timer?.cancel();
    _survivalFinishTimer?.cancel();
    _questions = questions;
    _currentIndex = 0;
    _selectedAnswer = -1;
    _showExplanation = false;
    _answers = List.filled(questions.length, null);
    _results = [];
    _score = 0;
    _comboCount = 0;
    _maxCombo = 0;
    _comboMultiplier = 1.0;
    _speedBonus = 0;
    _eliminatedOptions = [];
    _state = GameState.playing;
    _resetPowerUps();
    if (timerEnabled && questions.isNotEmpty) _startTimer();
    notifyListeners();
  }

  void resetGame() {
    _timer?.cancel();
    _survivalFinishTimer?.cancel();
    _state = GameState.idle;
    _questions = [];
    _currentIndex = 0;
    _selectedAnswer = -1;
    _showExplanation = false;
    _answers = [];
    _results = [];
    _score = 0;
    _comboCount = 0;
    _maxCombo = 0;
    _comboMultiplier = 1.0;
    _speedBonus = 0;
    _eliminatedOptions = [];
    _resetPowerUps();
    notifyListeners();
  }

  // ─── Timer ────────────────────────────────────────────────────────────────
  void _startTimer() {
    _timer?.cancel();
    _timerSeconds = _getTimeLimitForQuestion();
    _questionTimeUsed = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      _timerSeconds--;
      _questionTimeUsed++;
      if (_timerSeconds <= 0) {
        t.cancel();
        _autoSubmit();
      }
      notifyListeners();
    });
  }

  int _getTimeLimitForQuestion() {
    final q = currentQuestion;
    if (q == null) return 30;
    if (_mode == GameMode.challenge) {
      if (q.difficulty == 'Easy') return 20;
      if (q.difficulty == 'Medium') return 15;
      return 10;
    }
    if (_mode == GameMode.timed) {
      if (q.difficulty == 'Easy') return 30;
      if (q.difficulty == 'Medium') return 20;
      return 15;
    }
    return q.timeLimitSeconds;
  }

  void _autoSubmit() {
    if (!answered) submitAnswer(-1);
  }

  // ─── Submit Answer ────────────────────────────────────────────────────────
  void submitAnswer(int index) {
    if (answered || currentQuestion == null) return;
    _timer?.cancel();
    final q = currentQuestion!;
    final isCorrect = index != -1 && index == q.correctAnswerIndex;

    // Survival mode: end game on any wrong answer or timeout
    if (_mode == GameMode.survival && !isCorrect) {
      _selectedAnswer = index;
      _answers[_currentIndex] = index;
      _results.add(QuestionResult(
        questionId: q.id,
        questionText: q.questionText,
        selectedAnswer: index,
        correctAnswer: q.correctAnswerIndex,
        isCorrect: false,
        timeTakenSeconds: _questionTimeUsed,
        pointsEarned: 0,
      ));
      _state = GameState.answered;
      notifyListeners();
      _survivalFinishTimer?.cancel();
      _survivalFinishTimer = Timer(const Duration(milliseconds: 1500), () {
        if (_state == GameState.answered) {
          finishGame();
        }
      });
      return;
    }

    // Calculate points
    int points = 0;
    if (isCorrect) {
      _comboCount++;
      if (_comboCount > _maxCombo) _maxCombo = _comboCount;
      _comboMultiplier = 1.0 + (_comboCount * 0.1).clamp(0, 1.0);
      _speedBonus = _calculateSpeedBonus();
      points = ((q.points * _comboMultiplier) + _speedBonus).round();
      _score += points;
    } else {
      _comboCount = 0;
      _comboMultiplier = 1.0;
      if (_mode == GameMode.challenge && index != -1) {
        _score = (_score - (q.points ~/ 2)).clamp(0, 999999);
      }
    }

    _selectedAnswer = index;
    _answers[_currentIndex] = index;
    _state = GameState.answered;
    _results.add(QuestionResult(
      questionId: q.id,
      questionText: q.questionText,
      selectedAnswer: index,
      correctAnswer: q.correctAnswerIndex,
      isCorrect: isCorrect,
      timeTakenSeconds: _questionTimeUsed,
      pointsEarned: points,
    ));
    notifyListeners();
  }

  int _calculateSpeedBonus() {
    if (!timerEnabled) return 0;
    final limit = _getTimeLimitForQuestion();
    final remaining = _timerSeconds;
    if (limit == 0) return 0;
    final ratio = remaining / limit;
    if (ratio > 0.7) return 10;
    if (ratio > 0.4) return 5;
    return 0;
  }

  // ─── Next Question ────────────────────────────────────────────────────────
  void nextQuestion() {
    if (_currentIndex >= _questions.length - 1) {
      finishGame();
      return;
    }
    _currentIndex++;
    _selectedAnswer = _answers[_currentIndex] ?? -1;
    _showExplanation = false;
    _eliminatedOptions = [];
    _state = GameState.playing;
    if (timerEnabled && _answers[_currentIndex] == null) _startTimer();
    notifyListeners();
  }

  // ─── Toggle Explanation ────────────────────────────────────────────────────
  void toggleExplanation() {
    _showExplanation = !_showExplanation;
    notifyListeners();
  }

  // ─── Power-ups ────────────────────────────────────────────────────────────
  void usePowerUp(String id) {
    if (currentQuestion == null) return;
    if (id == 'time' && !timerEnabled) return;

    final pu = _powerUps.firstWhere(
      (p) => p.id == id,
      orElse: () => PowerUp(id: '', emoji: '', label: '', remaining: 0),
    );
    if (pu.remaining <= 0 || answered) return;

    if (id == 'skip') {
      _timer?.cancel();
      pu.remaining--;
      _results.add(QuestionResult(
        questionId: currentQuestion!.id,
        questionText: currentQuestion!.questionText,
        selectedAnswer: -2,
        correctAnswer: currentQuestion!.correctAnswerIndex,
        isCorrect: false,
        timeTakenSeconds: _questionTimeUsed,
        pointsEarned: 0,
      ));
      _answers[_currentIndex] = -2; // marker for skipped
      nextQuestion();
      return;
    } else if (id == 'fifty') {
      pu.remaining--;
      final q = currentQuestion!;
      final wrong = List.generate(q.options.length, (i) => i)
        ..remove(q.correctAnswerIndex)
        ..shuffle();
      _eliminatedOptions = wrong.take(2).toList();
    } else if (id == 'time') {
      pu.remaining--;
      _timerSeconds += 10;
    }
    notifyListeners();
  }

  // ─── Finish Game ──────────────────────────────────────────────────────────
  void finishGame() {
    _timer?.cancel();
    _survivalFinishTimer?.cancel();
    _state = GameState.finished;
    notifyListeners();
  }

  TestResultModel buildResult({required String userId, required String testName}) {
    final correct = _results.where((r) => r.isCorrect).length;
    final timeUsed = _results.fold(0, (sum, r) => sum + r.timeTakenSeconds);
    final totalCount = (_mode == GameMode.survival && _results.isNotEmpty)
        ? _results.length
        : _questions.length;
    return TestResultModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      testName: testName,
      topic: _topic,
      questionResults: _results,
      totalQuestions: totalCount,
      correctAnswers: correct,
      totalPoints: _score,
      timeTakenSeconds: timeUsed,
      completedAt: DateTime.now(),
      difficulty: _difficulty,
      gameMode: _mode.name,
      maxCombo: _maxCombo,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _survivalFinishTimer?.cancel();
    super.dispose();
  }
}
