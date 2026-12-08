import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/test_model.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../services/database_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  List<TestResultModel> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final up = Provider.of<UserProvider>(context, listen: false);
    await up.fetchUser();
    final user = up.user;
    if (user == null) return;
    setState(() => _loading = true);
    _history = await DatabaseService().getUserResults(user.uid, limit: 20);
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    if (user == null) return const SizedBox();

    final topicStats = _getTopicStats(user);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E), elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('📊 My Stats', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded, color: Colors.white54), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6)))
          : RefreshIndicator(
              onRefresh: _load,
              color: const Color(0xFF3B82F6),
              backgroundColor: const Color(0xFF111827),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Overview
                  _OverviewCard(user: user),
                  const SizedBox(height: 16),
                  // Topic breakdown
                  if (topicStats.isNotEmpty) ...[
                    const Text('Topic Performance', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 12),
                    ...topicStats.entries.map((e) => _TopicStatBar(topic: e.key, data: e.value)),
                    const SizedBox(height: 16),
                  ],
                  // Recent history
                  const Text('Recent Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 12),
                  if (_history.isEmpty)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No tests yet!\nStart playing to see your stats here 🚀',
                          style: TextStyle(color: Colors.white38, fontSize: 14), textAlign: TextAlign.center),
                    ))
                  else
                    ..._history.map((r) => _HistoryCard(result: r)),
                ],
              ),
            ),
    );
  }

  Map<String, Map<String, dynamic>> _getTopicStats(UserModel user) {
    if (user.topicWisePerformance.isNotEmpty) {
      final map = <String, Map<String, dynamic>>{};
      user.topicWisePerformance.forEach((topic, raw) {
        if (raw is Map) {
          map[topic] = {
            'correct': (raw['correct'] as num?)?.toInt() ?? 0,
            'total': (raw['total'] as num?)?.toInt() ?? 0,
            'tests': (raw['tests'] as num?)?.toInt() ?? 0,
            'points': (raw['points'] as num?)?.toInt() ?? 0,
          };
        }
      });
      if (map.isNotEmpty) return map;
    }

    final map = <String, Map<String, dynamic>>{};
    for (final r in _history) {
      if (r.topic.isEmpty || r.topic == 'Mixed') continue;
      map.putIfAbsent(r.topic, () => {'correct': 0, 'total': 0, 'tests': 0, 'points': 0});
      map[r.topic]!['correct'] = (map[r.topic]!['correct'] as int) + r.correctAnswers;
      map[r.topic]!['total'] = (map[r.topic]!['total'] as int) + r.totalQuestions;
      map[r.topic]!['tests'] = (map[r.topic]!['tests'] as int) + 1;
      map[r.topic]!['points'] = (map[r.topic]!['points'] as int) + r.totalPoints;
    }
    return map;
  }
}

class _OverviewCard extends StatelessWidget {
  final UserModel user;
  const _OverviewCard({required this.user});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)]),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _stat('${user.totalTestsTaken}', 'Tests', '📋'),
        _stat('${user.accuracy.toStringAsFixed(1)}%', 'Accuracy', '🎯'),
        _stat('${user.totalPoints}', 'Total XP', '⚡'),
        _stat('${user.currentStreak}🔥', 'Streak', '📅'),
      ]),
    ]),
  );

  Widget _stat(String val, String label, String icon) => Column(children: [
    Text(icon, style: const TextStyle(fontSize: 20)),
    const SizedBox(height: 4),
    Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
    Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11)),
  ]);
}

class _TopicStatBar extends StatelessWidget {
  final String topic;
  final Map<String, dynamic> data;
  const _TopicStatBar({required this.topic, required this.data});

  static const colors = {
    'Quantitative Aptitude': Color(0xFFEF4444),
    'Logical Reasoning': Color(0xFF3B82F6),
    'Verbal Ability': Color(0xFF10B981),
    'Data Interpretation': Color(0xFFF59E0B),
  };

  @override
  Widget build(BuildContext context) {
    final color = colors[topic] ?? const Color(0xFF8B5CF6);
    final total = data['total'] as int;
    final correct = data['correct'] as int;
    final pct = total > 0 ? correct / total : 0.0;
    final shortName = topic.split(' ').first;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(shortName, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
          Text('${(pct * 100).toStringAsFixed(0)}%', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct.clamp(0.0, 1.0),
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('$correct/$total correct', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
          Text('${data["tests"]} tests • ${data["points"]} XP', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
        ]),
      ]),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final TestResultModel result;
  const _HistoryCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = result.percentage >= 70 ? const Color(0xFF10B981)
        : result.percentage >= 50 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444);
    final modeIcons = {'practice': '📚', 'timed': '⏱', 'challenge': '⚔️', 'survival': '💀'};

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Center(child: Text('${result.percentage.toStringAsFixed(0)}%',
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(result.testName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(
            '${modeIcons[result.gameMode] ?? '📚'} ${result.correctAnswers}/${result.totalQuestions} • ${result.timeTakenSeconds}s',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
          ),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('+${result.totalPoints} XP', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w700, fontSize: 13)),
          if (result.maxCombo > 1)
            Text('🔥${result.maxCombo}x', style: const TextStyle(color: Color(0xFFEF4444), fontSize: 11)),
        ]),
      ]),
    );
  }
}
