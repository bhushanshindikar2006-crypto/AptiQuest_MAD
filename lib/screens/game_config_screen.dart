import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../models/question_model.dart';
import '../screens/quiz_screen.dart';
import '../services/database_service.dart';
import '../utils/colors.dart';

class GameConfigScreen extends StatefulWidget {
  final String topic;
  final GameMode mode;
  const GameConfigScreen({super.key, required this.topic, required this.mode});

  @override
  State<GameConfigScreen> createState() => _GameConfigScreenState();
}

class _GameConfigScreenState extends State<GameConfigScreen> {
  String _difficulty = 'All';
  int _questionCount = 10;
  bool _starting = false;

  Color get _modeColor {
    switch (widget.mode) {
      case GameMode.practice: return const Color(0xFF10B981);
      case GameMode.timed: return const Color(0xFF3B82F6);
      case GameMode.challenge: return const Color(0xFFEF4444);
      case GameMode.survival: return const Color(0xFF8B5CF6);
    }
  }

  String get _modeLabel {
    switch (widget.mode) {
      case GameMode.practice: return 'Practice';
      case GameMode.timed: return 'Timed';
      case GameMode.challenge: return 'Challenge';
      case GameMode.survival: return 'Survival';
    }
  }

  String get _modeIcon {
    switch (widget.mode) {
      case GameMode.practice: return '📚';
      case GameMode.timed: return '⏱';
      case GameMode.challenge: return '⚔️';
      case GameMode.survival: return '💀';
    }
  }

  Future<void> _startGame() async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      List<QuestionModel> questions = await DatabaseService().getMergedQuestions(topic: widget.topic);
      if (!mounted) return;

      if (_difficulty != 'All') {
        questions = questions.where((q) => q.difficulty == _difficulty).toList();
      }
      questions.shuffle();
      questions = questions.take(_questionCount).toList();

      if (questions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No questions for this selection. Try different filters.'),
          backgroundColor: AppColors.errorRed,
        ));
        return;
      }

      final controller = Provider.of<GameController>(context, listen: false);
      controller.configure(
        mode: widget.mode,
        topic: widget.topic,
        difficulty: _difficulty,
        questionCount: _questionCount,
      );
      controller.startGame(questions);

      Navigator.push(context, MaterialPageRoute(
        builder: (_) => QuizScreen(testName: '${widget.topic} • $_modeLabel'),
      ));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E), elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('$_modeIcon $_modeLabel Mode', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Mode info card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _modeColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _modeColor.withOpacity(0.3)),
            ),
            child: Row(children: [
              Text(_modeIcon, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_modeLabel, style: TextStyle(color: _modeColor, fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text(_getModeDescription(), style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, height: 1.4)),
              ])),
            ]),
          ),
          const SizedBox(height: 28),

          _sectionLabel('Difficulty Level'),
          const SizedBox(height: 12),
          Row(children: ['All', 'Easy', 'Medium', 'Hard'].map((d) => _chip(
            label: d,
            selected: _difficulty == d,
            color: d == 'Easy' ? const Color(0xFF10B981) : d == 'Medium' ? const Color(0xFFF59E0B) : d == 'Hard' ? const Color(0xFFEF4444) : _modeColor,
            onTap: () => setState(() => _difficulty = d),
          )).toList()),
          const SizedBox(height: 28),

          _sectionLabel('Number of Questions'),
          const SizedBox(height: 12),
          Row(children: [5, 10, 15, 20].map((n) => _chip(
            label: '$n',
            selected: _questionCount == n,
            color: _modeColor,
            onTap: () => setState(() => _questionCount = n),
          )).toList()),
          const SizedBox(height: 28),

          // Power-ups preview
          if (widget.mode != GameMode.survival) ...[
            _sectionLabel('Power-ups Available'),
            const SizedBox(height: 12),
            Row(children: [
              _powerUpChip('⏭', 'Skip', '×2'),
              const SizedBox(width: 8),
              _powerUpChip('50/50', '50/50', '×2'),
              if (widget.mode != GameMode.practice) ...[
                const SizedBox(width: 8),
                _powerUpChip('⏱+', '+10 Sec', '×2'),
              ],
            ]),
          ],

          const Spacer(),

          // Start button
          GestureDetector(
            onTap: _starting ? null : _startGame,
            child: Container(
              height: 58, width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [_modeColor, _modeColor.withOpacity(0.7)]),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: _modeColor.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Center(
                child: _starting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('Start $_modeLabel', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                        const SizedBox(width: 8),
                        const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                      ]),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  String _getModeDescription() {
    switch (widget.mode) {
      case GameMode.practice: return 'No timer. Study, read explanations, learn at your own pace. Ideal for preparation.';
      case GameMode.timed: return 'Timer varies by difficulty. Easy=30s • Medium=20s • Hard=15s. Earn speed bonuses!';
      case GameMode.challenge: return 'Stricter timer. Wrong answers deduct points. Combo multipliers for streaks. For the brave!';
      case GameMode.survival: return 'One wrong answer and it\'s over! How far can you go? Your score = questions survived.';
    }
  }

  Widget _sectionLabel(String t) => Text(t, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.8));

  Widget _chip({required String label, required bool selected, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : Colors.white12),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.white54, fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
      ),
    );
  }

  Widget _powerUpChip(String icon, String label, String count) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
      child: Column(children: [
        Text(icon, style: const TextStyle(fontSize: 18, color: Colors.white)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        Text(count, style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    ),
  );
}
