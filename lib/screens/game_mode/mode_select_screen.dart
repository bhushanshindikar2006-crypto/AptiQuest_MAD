import 'package:flutter/material.dart';
import '../../controllers/game_controller.dart';
import '../game_config_screen.dart';

class ModeSelectScreen extends StatelessWidget {
  final String topic;
  const ModeSelectScreen({super.key, required this.topic});

  static const modes = [
    {
      'mode': GameMode.practice,
      'title': 'Practice Mode',
      'subtitle': 'No time limit • Learn at your pace',
      'icon': '📚',
      'color': 0xFF10B981,
      'badge': 'Beginner Friendly',
    },
    {
      'mode': GameMode.timed,
      'title': 'Timed Mode',
      'subtitle': 'Timer per question • Race the clock',
      'icon': '⏱',
      'color': 0xFF3B82F6,
      'badge': 'Popular',
    },
    {
      'mode': GameMode.challenge,
      'title': 'Challenge Mode',
      'subtitle': 'Harder questions • Penalty for wrong answers',
      'icon': '⚔️',
      'color': 0xFFEF4444,
      'badge': 'Hard',
    },
    {
      'mode': GameMode.survival,
      'title': 'Survival Mode',
      'subtitle': 'One wrong answer ends the game!',
      'icon': '💀',
      'color': 0xFF8B5CF6,
      'badge': 'Extreme',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(topic, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Game Mode', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Choose how you want to play', style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 14)),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: modes.map((m) => _ModeCard(
                  mode: m['mode'] as GameMode,
                  title: m['title'] as String,
                  subtitle: m['subtitle'] as String,
                  icon: m['icon'] as String,
                  color: Color(m['color'] as int),
                  badge: m['badge'] as String,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => GameConfigScreen(topic: topic, mode: m['mode'] as GameMode),
                  )),
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final GameMode mode;
  final String title, subtitle, icon, badge;
  final Color color;
  final VoidCallback onTap;
  const _ModeCard({
    required this.mode, required this.title, required this.subtitle,
    required this.icon, required this.badge, required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.35)),
          boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            width: 58, height: 58,
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 28))),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: Text(badge, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 12)),
          ])),
          Icon(Icons.chevron_right_rounded, color: color),
        ]),
      ),
    );
  }
}
