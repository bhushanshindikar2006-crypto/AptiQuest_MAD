import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../models/question_model.dart';
import '../models/test_model.dart';
import '../providers/user_provider.dart';
import '../screens/quiz_screen.dart';
import '../services/database_service.dart';

class ResultScreen extends StatefulWidget {
  final TestResultModel result;
  final List<QuestionModel> questions;
  const ResultScreen({super.key, required this.result, required this.questions});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with TickerProviderStateMixin {
  late AnimationController _scoreCtrl;
  late Animation<double> _scoreAnim;
  bool _restarting = false;

  @override
  void initState() {
    super.initState();
    _scoreCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _scoreAnim = Tween<double>(begin: 0, end: widget.result.percentage / 100)
        .animate(CurvedAnimation(parent: _scoreCtrl, curve: Curves.easeOutCubic));
    _scoreCtrl.forward();
  }

  @override
  void dispose() { _scoreCtrl.dispose(); super.dispose(); }

  Future<void> _playAgain() async {
    if (_restarting) return;
    setState(() => _restarting = true);
    try {
      final gc = Provider.of<GameController>(context, listen: false);
      final mode = gc.mode;
      final topic = gc.topic.isNotEmpty ? gc.topic : widget.result.topic;
      final difficulty = gc.difficulty;
      final count = gc.questionCount;
      final isDaily = gc.isDailyChallenge;

      List<QuestionModel> questions = isDaily
          ? await DatabaseService().getDailyChallengeQuestions(count: count)
          : await DatabaseService().getMergedQuestions(topic: topic);
      if (!mounted) return;

      if (!isDaily) {
        if (difficulty != 'All') {
          questions = questions.where((q) => q.difficulty == difficulty).toList();
        }
        questions.shuffle();
        questions = questions.take(count).toList();
      }

      if (questions.isEmpty) {
        gc.resetGame();
        Navigator.of(context).popUntil((r) => r.isFirst);
        return;
      }

      gc.resetGame();
      gc.configure(
        mode: mode,
        topic: topic,
        difficulty: difficulty,
        questionCount: count,
        isDailyChallenge: isDaily,
      );
      gc.startGame(questions);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => QuizScreen(testName: widget.result.testName)),
      );
    } finally {
      if (mounted) setState(() => _restarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final pct = r.percentage;
    final gradeEmoji = pct >= 90 ? '🏆' : pct >= 70 ? '🎯' : pct >= 50 ? '👍' : '💪';
    final gradeText = pct >= 90 ? 'Excellent!' : pct >= 70 ? 'Good Job!' : pct >= 50 ? 'Keep Going!' : 'Try Again!';
    final gradeColor = pct >= 90 ? const Color(0xFF10B981) : pct >= 70 ? const Color(0xFF3B82F6)
        : pct >= 50 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0F1E),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(children: [
              // ── Score Hero ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [gradeColor.withOpacity(0.25), gradeColor.withOpacity(0.05)],
                  ),
                ),
                child: Column(children: [
                  Text(gradeEmoji, style: const TextStyle(fontSize: 52)),
                  const SizedBox(height: 4),
                  Text(gradeText, style: TextStyle(color: gradeColor, fontWeight: FontWeight.w800, fontSize: 22)),
                  const SizedBox(height: 20),
                  // Animated score circle
                  AnimatedBuilder(
                    animation: _scoreAnim,
                    builder: (_, __) => Stack(alignment: Alignment.center, children: [
                      SizedBox(
                        width: 130, height: 130,
                        child: CircularProgressIndicator(
                          value: _scoreAnim.value,
                          strokeWidth: 10,
                          backgroundColor: Colors.white12,
                          valueColor: AlwaysStoppedAnimation<Color>(gradeColor),
                        ),
                      ),
                      Column(children: [
                        Text('${(_scoreAnim.value * 100).round()}%',
                            style: TextStyle(color: gradeColor, fontWeight: FontWeight.w900, fontSize: 34)),
                        Text('Score', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  Text('${r.correctAnswers} / ${r.totalQuestions} Correct',
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  // Stats row
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _chip('⚡ +${r.totalPoints} XP', const Color(0xFFF59E0B)),
                    const SizedBox(width: 10),
                    _chip('⏱ ${r.timeTakenSeconds}s', const Color(0xFF3B82F6)),
                    if (r.maxCombo > 1) ...[
                      const SizedBox(width: 10),
                      _chip('🔥 ${r.maxCombo}x combo', const Color(0xFFEF4444)),
                    ],
                  ]),
                  const SizedBox(height: 10),
                  // FIXED: Show live total XP from UserProvider (updated after save)
                  Consumer<UserProvider>(builder: (ctx, up, _) {
                    final totalXp = up.user?.totalPoints;
                    if (totalXp == null) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.15)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Text('🏆', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Text(
                          'Total XP: $totalXp',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ]),
                    );
                  }),
                ]),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // ── Stats Grid ──
                  Row(children: [
                    _statCard('✅ Correct', '${r.correctAnswers}', const Color(0xFF10B981)),
                    const SizedBox(width: 10),
                    _statCard('❌ Wrong', '${r.totalQuestions - r.correctAnswers}', const Color(0xFFEF4444)),
                    const SizedBox(width: 10),
                    _statCard('📊 Mode', _modeLabel(r.gameMode), const Color(0xFF8B5CF6)),
                  ]),
                  const SizedBox(height: 20),

                  // ── Performance Insight ──
                  _PerformanceInsight(result: r),
                  const SizedBox(height: 20),

                  // ── Question Review ──
                  const Text('Question Review', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 12),
                  ...List.generate(r.questionResults.length, (i) {
                    final qr = r.questionResults[i];
                    final q = widget.questions.length > i ? widget.questions[i] : null;
                    return _QuestionReviewTile(qr: qr, q: q, index: i);
                  }),

                  const SizedBox(height: 24),
                  // ── Action Buttons ──
                  Row(children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Provider.of<GameController>(context, listen: false).resetGame();
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        },
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: const Center(child: Text('🏠 Home', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600))),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _restarting ? null : _playAgain,
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: _restarting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text('Play Again 🔄', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  String _modeLabel(String mode) {
    switch (mode) {
      case 'practice': return 'Practice';
      case 'timed': return 'Timed';
      case 'challenge': return 'Challenge';
      case 'survival': return 'Survival';
      default: return mode;
    }
  }

  Widget _chip(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
  );

  Widget _statCard(String label, String value, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11), textAlign: TextAlign.center),
      ]),
    ),
  );
}

class _PerformanceInsight extends StatelessWidget {
  final TestResultModel result;
  const _PerformanceInsight({required this.result});

  @override
  Widget build(BuildContext context) {
    final pct = result.percentage;
    String insight;
    String tip;
    if (pct >= 90) {
      insight = '🌟 Outstanding performance!';
      tip = 'You\'re mastering this topic. Try Challenge Mode for more XP!';
    } else if (pct >= 70) {
      insight = '✅ Great understanding!';
      tip = 'Review the questions you missed and try again for a perfect score.';
    } else if (pct >= 50) {
      insight = '📈 Making progress!';
      tip = 'Focus on your weak areas. Use Practice Mode with explanations.';
    } else {
      insight = '💡 Keep practicing!';
      tip = 'Start with Practice Mode (no timer) and study the explanations.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(insight, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 6),
        Text(tip, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, height: 1.5)),
      ]),
    );
  }
}

class _QuestionReviewTile extends StatefulWidget {
  final QuestionResult qr;
  final QuestionModel? q;
  final int index;
  const _QuestionReviewTile({required this.qr, required this.q, required this.index});

  @override
  State<_QuestionReviewTile> createState() => _QuestionReviewTileState();
}

class _QuestionReviewTileState extends State<_QuestionReviewTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isCorrect = widget.qr.isCorrect;
    final isSkipped = widget.qr.selectedAnswer == -1 || widget.qr.selectedAnswer == -2;
    final color = isCorrect ? const Color(0xFF10B981) : isSkipped ? const Color(0xFFF59E0B) : const Color(0xFFEF4444);
    final q = widget.q;

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(
              isCorrect ? Icons.check_circle_rounded : isSkipped ? Icons.skip_next_rounded : Icons.cancel_rounded,
              color: color, size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(
              'Q${widget.index + 1}: ${widget.qr.questionText}',
              style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
              maxLines: _expanded ? null : 2,
              overflow: _expanded ? null : TextOverflow.ellipsis,
            )),
            const SizedBox(width: 6),
            if (widget.qr.pointsEarned > 0)
              Text('+${widget.qr.pointsEarned}', style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 11, fontWeight: FontWeight.w700)),
            const SizedBox(width: 4),
            Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: Colors.white38, size: 18),
          ]),
          if (_expanded && q != null) ...[
            const SizedBox(height: 10),
            if (!isSkipped && widget.qr.selectedAnswer >= 0 && widget.qr.selectedAnswer < q.options.length && widget.qr.selectedAnswer != widget.qr.correctAnswer)
              _answerRow('Your answer', q.options[widget.qr.selectedAnswer], const Color(0xFFEF4444)),
            if (widget.qr.correctAnswer < q.options.length)
              _answerRow('Correct answer', q.options[widget.qr.correctAnswer], const Color(0xFF10B981)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '💡 ${q.explanation.isNotEmpty ? q.explanation : 'No explanation provided.'}',
                style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.5),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _answerRow(String label, String answer, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$label: ', style: TextStyle(color: color.withOpacity(0.7), fontSize: 12)),
      Expanded(child: Text(answer, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600))),
    ]),
  );
}
