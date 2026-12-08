import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../data/question_bank.dart';
import '../screens/game_mode/mode_select_screen.dart';
import '../screens/quiz_screen.dart';
import '../services/database_service.dart';

class PracticeTopicScreen extends StatefulWidget {
  const PracticeTopicScreen({super.key});

  static const topics = [
    {'name': 'Quantitative Aptitude', 'icon': '📊', 'color': 0xFFEF4444, 'sub': 'Percentages, Profit & Loss, Time & Work...'},
    {'name': 'Logical Reasoning', 'icon': '🧩', 'color': 0xFF3B82F6, 'sub': 'Blood Relations, Syllogisms, Puzzles...'},
    {'name': 'Verbal Ability', 'icon': '📝', 'color': 0xFF10B981, 'sub': 'Synonyms, Grammar, Comprehension...'},
    {'name': 'Data Interpretation', 'icon': '📈', 'color': 0xFFF59E0B, 'sub': 'Tables, Bar Graphs, Pie Charts...'},
    {'name': 'Mixed', 'icon': '🎯', 'color': 0xFF8B5CF6, 'sub': 'All topics combined'},
  ];

  @override
  State<PracticeTopicScreen> createState() => _PracticeTopicScreenState();
}

class _PracticeTopicScreenState extends State<PracticeTopicScreen> {
  Map<String, int> _topicCounts = {};

  @override
  void initState() {
    super.initState();
    _loadTopicCounts();
  }

  Future<void> _loadTopicCounts() async {
    final all = await DatabaseService().getMergedQuestions();
    if (!mounted) return;
    final counts = <String, int>{'Mixed': all.length};
    for (final q in all) {
      counts[q.topic] = (counts[q.topic] ?? 0) + 1;
    }
    setState(() => _topicCounts = counts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E), elevation: 0,
        title: const Text('Practice', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        onRefresh: _loadTopicCounts,
        color: const Color(0xFF3B82F6),
        backgroundColor: const Color(0xFF111827),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _DailyChallengeTile(),
            const SizedBox(height: 20),
            const Text('CHOOSE TOPIC', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            ...PracticeTopicScreen.topics.map((t) {
              final name = t['name'] as String;
              final count = _topicCounts[name] ??
                  (name == 'Mixed'
                      ? QuestionBank.getAllQuestions().length
                      : QuestionBank.getByTopic(name).length);
              return _TopicCard(topic: t, questionCount: count);
            }),
          ],
        ),
      ),
    );
  }
}

class _DailyChallengeTile extends StatefulWidget {
  @override
  State<_DailyChallengeTile> createState() => _DailyChallengeTileState();
}

class _DailyChallengeTileState extends State<_DailyChallengeTile> {
  bool _loading = false;

  Future<void> _startDaily() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final questions = await DatabaseService().getDailyChallengeQuestions(count: 10);
      if (!mounted) return;
      final gc = Provider.of<GameController>(context, listen: false);
      gc.configure(
        mode: GameMode.timed,
        topic: 'Mixed',
        difficulty: 'All',
        questionCount: questions.length,
        isDailyChallenge: true,
      );
      gc.startGame(questions);
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => const QuizScreen(testName: '⚡ Daily Challenge'),
      ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _startDaily,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.orange.shade800, Colors.deepOrange.shade700]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          const Text('⚡', style: TextStyle(fontSize: 38)),
          const SizedBox(width: 16),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Daily Challenge', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
            Text('10 questions • Earn bonus XP', style: TextStyle(color: Colors.white70, fontSize: 13)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
            child: _loading
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Play', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final Map<String, dynamic> topic;
  final int questionCount;
  const _TopicCard({required this.topic, required this.questionCount});

  @override
  Widget build(BuildContext context) {
    final color = Color(topic['color'] as int);

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => ModeSelectScreen(topic: topic['name'] as String),
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(topic['icon'] as String, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(topic['name'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 3),
            Text(topic['sub'] as String, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Text('$questionCount Q', style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: Colors.white38),
        ]),
      ),
    );
  }
}
