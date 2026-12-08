import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../providers/user_provider.dart';
import '../services/database_service.dart';
import '../screens/result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String testName;
  const QuizScreen({super.key, required this.testName});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  late AnimationController _slideCtrl;
  late AnimationController _feedbackCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _feedbackAnim;
  // BUGFIX: Guard prevents _navigateToResult from being called more than once.
  // Without this, addPostFrameCallback fires on every rebuild while state == finished.
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _feedbackCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _slideAnim = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _feedbackAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _feedbackCtrl, curve: Curves.elasticOut));
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  void _animateToNext() async {
    await _slideCtrl.reverse();
    if (!mounted) return;
    Provider.of<GameController>(context, listen: false).nextQuestion();
    _slideCtrl.forward();
  }

  void _handleAnswer(int index, GameController gc) {
    gc.submitAnswer(index);
    _feedbackCtrl.reset();
    _feedbackCtrl.forward();
  }

  // MODIFIED: _isNavigating guard — ensures this runs exactly once.
  void _navigateToResult(GameController gc) async {
    if (_isNavigating) return;
    _isNavigating = true;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    final result = gc.buildResult(
      userId: user?.uid ?? '',
      testName: widget.testName,
    );

    if (user != null) {
      try {
        // Save result to Firestore first
        await DatabaseService().saveTestResult(result, user);
        // BUGFIX: await the refresh so UserProvider._user is updated BEFORE
        // we navigate — this ensures every screen sees the correct XP immediately.
        if (mounted) {
          await userProvider.fetchUser();
        }
      } catch (e) {
        debugPrint('Error saving result: $e');
        // Still navigate even if save/refresh fails — don't leave user stuck.
      }
    }

    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => ResultScreen(result: result, questions: gc.questions),
      ));
    }
  }

  Future<bool> _onWillPop(GameController gc) async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Quit Game?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: const Text('Your progress will be lost.', style: TextStyle(color: Colors.white60)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Continue', style: TextStyle(color: Color(0xFF60A5FA)))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)), child: const Text('Quit')),
        ],
      ),
    );
    return quit ?? false;
  }

  Future<void> _confirmQuit(GameController gc) async {
    final quit = await _onWillPop(gc);
    if (quit && mounted) {
      gc.resetGame();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(builder: (context, gc, _) {
      if (gc.state == GameState.finished) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _navigateToResult(gc));
        return const Scaffold(
          backgroundColor: Color(0xFF0A0F1E),
          body: Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6))),
        );
      }

      final q = gc.currentQuestion;
      if (q == null) return const SizedBox();

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          await _confirmQuit(gc);
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF0A0F1E),
          body: SafeArea(
            child: Column(children: [
              // ── Header ──
              _QuizHeader(gc: gc, onQuit: () => _confirmQuit(gc)),

              // ── Survival banner ──
              if (gc.mode == GameMode.survival)
                _SurvivalBanner(count: gc.currentIndex),

              // ── Combo bar ──
              if (gc.comboCount >= 2)
                _ComboBar(combo: gc.comboCount, multiplier: gc.comboMultiplier),

              // ── Question ──
              Expanded(
                child: SlideTransition(
                  position: _slideAnim,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      // Badges row
                      Row(children: [
                        _badge(q.difficulty, _diffColor(q.difficulty)),
                        const SizedBox(width: 8),
                        _badge('+${q.points} XP', const Color(0xFFF59E0B)),
                        const SizedBox(width: 8),
                        _badge(q.subtopic, const Color(0xFF8B5CF6)),
                      ]),
                      const SizedBox(height: 14),
                      // Question text
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111827),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: Text(q.questionText,
                            style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.65, fontWeight: FontWeight.w500)),
                      ),
                      const SizedBox(height: 14),
                      // Options
                      ...List.generate(q.options.length, (i) {
                        final eliminated = gc.eliminatedOptions.contains(i);
                        if (eliminated) return const SizedBox.shrink();
                        return _OptionTile(
                          option: q.options[i], index: i,
                          selectedIndex: gc.selectedAnswer,
                          correctIndex: q.correctAnswerIndex,
                          answered: gc.answered,
                          feedbackAnim: _feedbackAnim,
                          onTap: gc.answered ? null : () => _handleAnswer(i, gc),
                        );
                      }),
                      // Explanation
                      if (gc.answered && gc.showExplanation)
                        _ExplanationCard(explanation: q.explanation),
                      const SizedBox(height: 12),
                    ]),
                  ),
                ),
              ),

              // ── Power-ups ──
              if (gc.mode != GameMode.survival && !gc.answered)
                _PowerUpBar(gc: gc),

              // ── Bottom buttons ──
              _BottomBar(
                gc: gc,
                onExplain: gc.toggleExplanation,
                onNext: () {
                  if (gc.currentIndex >= gc.totalQuestions - 1) {
                    gc.finishGame();
                  } else {
                    _animateToNext();
                  }
                },
              ),
            ]),
          ),
        ),
      );
    });
  }

  Color _diffColor(String d) {
    if (d == 'Easy') return const Color(0xFF10B981);
    if (d == 'Medium') return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 11)),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
class _QuizHeader extends StatelessWidget {
  final GameController gc;
  final VoidCallback onQuit;
  const _QuizHeader({required this.gc, required this.onQuit});

  @override
  Widget build(BuildContext context) {
    final timerColor = gc.timerSeconds > 20 ? const Color(0xFF10B981)
        : gc.timerSeconds > 10 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(children: [
        GestureDetector(onTap: onQuit, child: const Icon(Icons.close_rounded, color: Colors.white54, size: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${gc.currentIndex + 1} / ${gc.totalQuestions}', style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
            Text('${gc.score} XP', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w800, fontSize: 13)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: gc.progress,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                gc.mode == GameMode.survival ? const Color(0xFF8B5CF6) : const Color(0xFF3B82F6),
              ),
              minHeight: 7,
            ),
          ),
        ])),
        if (gc.timerEnabled) ...[
          const SizedBox(width: 12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: timerColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: timerColor.withOpacity(0.4)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.timer_outlined, color: timerColor, size: 14),
              const SizedBox(width: 4),
              Text('${gc.timerSeconds}s', style: TextStyle(color: timerColor, fontWeight: FontWeight.w800, fontSize: 13)),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _SurvivalBanner extends StatelessWidget {
  final int count;
  const _SurvivalBanner({required this.count});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('💀 SURVIVAL MODE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)),
      const SizedBox(width: 10),
      Text('Survived: $count', style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ]),
  );
}

class _ComboBar extends StatelessWidget {
  final int combo;
  final double multiplier;
  const _ComboBar({required this.combo, required this.multiplier});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFF59E0B).withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3)),
    ),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🔥', style: TextStyle(fontSize: 14)),
      const SizedBox(width: 6),
      Text('$combo COMBO!', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 1)),
      const SizedBox(width: 8),
      Text('×${multiplier.toStringAsFixed(1)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
    ]),
  );
}

class _PowerUpBar extends StatelessWidget {
  final GameController gc;
  const _PowerUpBar({required this.gc});

  @override
  Widget build(BuildContext context) {
    final visible = gc.powerUps.where((pu) => gc.timerEnabled || pu.id != 'time');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: visible.map((pu) => _PowerUpButton(
          powerUp: pu,
          onTap: pu.remaining > 0 ? () => gc.usePowerUp(pu.id) : null,
        )).toList(),
      ),
    );
  }
}

class _PowerUpButton extends StatelessWidget {
  final PowerUp powerUp;
  final VoidCallback? onTap;
  const _PowerUpButton({required this.powerUp, this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF3B82F6).withOpacity(0.15) : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? const Color(0xFF3B82F6).withOpacity(0.4) : Colors.white12),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(powerUp.emoji, style: TextStyle(fontSize: 14, color: active ? null : Colors.grey)),
          const SizedBox(width: 5),
          Text('×${powerUp.remaining}', style: TextStyle(
            color: active ? const Color(0xFF60A5FA) : Colors.white30,
            fontSize: 12, fontWeight: FontWeight.w700,
          )),
        ]),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final GameController gc;
  final VoidCallback onExplain;
  final VoidCallback onNext;
  const _BottomBar({required this.gc, required this.onExplain, required this.onNext});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
    child: Row(children: [
      if (gc.answered) ...[
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: onExplain,
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Center(child: Text(
                gc.showExplanation ? 'Hide 💡' : '💡 Explain',
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 13),
              )),
            ),
          ),
        ),
        const SizedBox(width: 12),
      ],
      Expanded(
        flex: 2,
        child: GestureDetector(
          onTap: gc.answered ? onNext : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 50,
            decoration: BoxDecoration(
              gradient: gc.answered ? const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]) : null,
              color: gc.answered ? null : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(child: Text(
              gc.answered
                  ? (gc.currentIndex >= gc.totalQuestions - 1 ? '🎯 See Results' : 'Next →')
                  : 'Select an answer',
              style: TextStyle(
                color: gc.answered ? Colors.white : Colors.white30,
                fontWeight: FontWeight.w700, fontSize: 14,
              ),
            )),
          ),
        ),
      ),
    ]),
  );
}

class _ExplanationCard extends StatelessWidget {
  final String explanation;
  const _ExplanationCard({required this.explanation});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF1E3A8A).withOpacity(0.25),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.lightbulb_outlined, color: Color(0xFFFBBF24), size: 16),
        SizedBox(width: 8),
        Text('Explanation', style: TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
      const SizedBox(height: 8),
      Text(
        explanation.isNotEmpty ? explanation : 'No explanation provided for this question.',
        style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.55),
      ),
    ]),
  );
}

class _OptionTile extends StatelessWidget {
  final String option;
  final int index, selectedIndex, correctIndex;
  final bool answered;
  final Animation<double> feedbackAnim;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.option, required this.index,
    required this.selectedIndex, required this.correctIndex,
    required this.answered, required this.feedbackAnim, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = Colors.white12;
    Color bgColor = const Color(0xFF111827);
    Color textColor = Colors.white70;
    Widget? trailingIcon;
    bool highlight = false;

    if (answered) {
      if (index == correctIndex) {
        borderColor = const Color(0xFF10B981);
        bgColor = const Color(0xFF10B981).withOpacity(0.1);
        textColor = const Color(0xFF10B981);
        trailingIcon = const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 22);
        highlight = true;
      } else if (index == selectedIndex && selectedIndex != correctIndex) {
        borderColor = const Color(0xFFEF4444);
        bgColor = const Color(0xFFEF4444).withOpacity(0.1);
        textColor = const Color(0xFFEF4444);
        trailingIcon = const Icon(Icons.cancel_rounded, color: Color(0xFFEF4444), size: 22);
        highlight = true;
      }
    } else if (index == selectedIndex) {
      borderColor = const Color(0xFF3B82F6);
      bgColor = const Color(0xFF3B82F6).withOpacity(0.08);
      textColor = Colors.white;
    }

    final tile = GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              color: borderColor.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: borderColor),
            ),
            child: Center(child: Text(
              index < 26 ? String.fromCharCode(65 + index) : '${index + 1}',
              style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 13),
            )),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(option, style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4))),
          if (trailingIcon != null) trailingIcon!,
        ]),
      ),
    );

    if (highlight) {
      return ScaleTransition(scale: Tween<double>(begin: 0.96, end: 1.0).animate(feedbackAnim), child: tile);
    }
    return tile;
  }
}
