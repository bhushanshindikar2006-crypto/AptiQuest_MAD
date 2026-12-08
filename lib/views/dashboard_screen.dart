import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/database_service.dart';
import '../models/user_model.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import "../screens/game_mode/mode_select_screen.dart";
import "../screens/quiz_screen.dart";
import "../controllers/game_controller.dart";
import '../views/learn_screen.dart';
import '../views/battle_screen.dart';
import '../views/profile_screen.dart';
import '../main.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeTab(),
      const PracticeTopicScreen(),
      const LearnScreen(),
      const BattleScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    final items = [
      {'icon': Icons.home_rounded, 'label': 'Home'},
      {'icon': Icons.quiz_rounded, 'label': 'Practice'},
      {'icon': Icons.school_rounded, 'label': 'Learn'},
      {'icon': Icons.sports_esports_rounded, 'label': 'Battle'},
      {'icon': Icons.person_rounded, 'label': 'Profile'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20)],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final active = i == _selectedIndex;
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: EdgeInsets.symmetric(horizontal: active ? 16 : 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFF3B82F6).withOpacity(0.15) : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: active ? Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)) : null,
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(items[i]['icon'] as IconData, color: active ? const Color(0xFF60A5FA) : Colors.white38, size: 22),
                    if (active) ...[
                      const SizedBox(width: 6),
                      Text(items[i]['label'] as String, style: const TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.w600, fontSize: 12)),
                    ],
                  ]),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─── HOME TAB ──────────────────────────────────────────────────────────────
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late AnimationController _streakCtrl;
  late Animation<double> _fade;
  late Animation<double> _streakPulse;
  List<UserModel> _leaderboard = [];
  bool _loadingLB = false;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _streakCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut));
    _streakPulse = Tween<double>(begin: 1.0, end: 1.1).animate(CurvedAnimation(parent: _streakCtrl, curve: Curves.easeInOut));
    _fadeCtrl.forward();
    _loadLeaderboard();
    // FIXED: refresh user data on mount so XP is always current when returning from a quiz
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchUser();
    });
  }

  @override
  void dispose() { _fadeCtrl.dispose(); _streakCtrl.dispose(); super.dispose(); }

  Future<void> _loadLeaderboard() async {
    setState(() => _loadingLB = true);
    _leaderboard = await DatabaseService().getLeaderboard(limit: 5);
    if (mounted) setState(() => _loadingLB = false);
  }

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Sign Out', style: TextStyle(color: Colors.white)),
      content: const Text('Sure you want to leave the arena?', style: TextStyle(color: Colors.white60)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay', style: TextStyle(color: Color(0xFF60A5FA)))),
        TextButton(onPressed: () => Navigator.pop(ctx, true), style: TextButton.styleFrom(foregroundColor: AppColors.errorRed), child: const Text('Leave')),
      ],
    ));
    if (confirm == true) {
      await Provider.of<UserProvider>(context, listen: false).signOut();
      navigatorKey.currentState?.pushNamedAndRemoveUntil('/auth', (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final level = user?.level ?? 1;
    final points = user?.totalPoints ?? 0;
    final streak = user?.currentStreak ?? 0;
    final accuracy = user?.accuracy.toStringAsFixed(0) ?? '0';
    final tests = user?.totalTestsTaken ?? 0;
    final progress = user?.levelProgress ?? 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: RefreshIndicator(
        onRefresh: () async {
          await Provider.of<UserProvider>(context, listen: false).fetchUser();
          await _loadLeaderboard();
        },
        color: const Color(0xFF3B82F6),
        backgroundColor: const Color(0xFF111827),
        child: CustomScrollView(slivers: [
          // App Bar
          SliverAppBar(
            backgroundColor: const Color(0xFF0A0F1E), floating: true, elevation: 0, pinned: false,
            title: Row(children: [
              Container(width: 32, height: 32,
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)])),
                child: const Center(child: Text('AQ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white))),
              ),
              const SizedBox(width: 10),
              const Text('AptiQuest', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
            ]),
            actions: [
              AnimatedBuilder(
                animation: _streakPulse,
                builder: (_, child) => Transform.scale(scale: _streakPulse.value, child: child),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.orange.shade700, Colors.deepOrange]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Text('🔥', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 3),
                    Text('$streak', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                  ]),
                ),
              ),
              IconButton(icon: const Icon(Icons.logout_rounded, color: Colors.white38, size: 20), onPressed: _signOut),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList(delegate: SliverChildListDelegate([

              // Hero Card
              FadeTransition(
                opacity: _fade,
                child: _HeroCard(user: user, level: level, points: points, progress: progress),
              ),
              const SizedBox(height: 16),

              // Stats
              Row(children: [
                Expanded(child: _StatCard('🎯', 'Accuracy', '$accuracy%', const Color(0xFF10B981))),
                const SizedBox(width: 10),
                Expanded(child: _StatCard('📋', 'Tests', '$tests', const Color(0xFF3B82F6))),
                const SizedBox(width: 10),
                Expanded(child: _StatCard('⚡', 'Points', '$points', const Color(0xFFF59E0B))),
              ]),
              const SizedBox(height: 20),

              // Daily Challenge
              _DailyChallengeWidget(),
              const SizedBox(height: 20),

              // Quick Practice
              const Text('Quick Practice', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.1, crossAxisSpacing: 12, mainAxisSpacing: 12),
                itemCount: 4,
                itemBuilder: (context, i) {
                  final t = AppConstants.topics[i];
                  return _QuickPracticeCard(
                    name: t['name']!, icon: t['icon']!,
                    color: Color(int.parse(t['color']!.replaceFirst('#', '0xFF'))),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ModeSelectScreen(topic: t["name"]!))),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Leaderboard
              _LeaderboardWidget(leaderboard: _leaderboard, loading: _loadingLB, currentUserId: user?.uid),
              const SizedBox(height: 20),

              // Achievements preview
              _AchievementsWidget(badges: user?.badges ?? []),
              const SizedBox(height: 20),
            ])),
          ),
        ]),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final UserModel? user;
  final int level, points;
  final double progress;
  const _HeroCard({required this.user, required this.level, required this.points, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFF2563EB)]),
        boxShadow: [BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 10))],
      ),
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _CirclePatternPainter())),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Welcome back,', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7))),
              const SizedBox(height: 2),
              Text(user?.displayName ?? 'Hero', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            ]),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.3))),
              child: Column(children: [
                Text('LVL', style: TextStyle(fontSize: 9, color: Colors.white.withOpacity(0.7), letterSpacing: 1.5, fontWeight: FontWeight.w600)),
                Text('$level', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
              ]),
            ),
          ]),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('$points XP', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            Text('${user?.pointsToNextLevel ?? 500} to L${level + 1}', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
          ]),
          const SizedBox(height: 6),
          Stack(children: [
            Container(height: 10, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10))),
            FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(height: 10, decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)]),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: const Color(0xFFFBBF24).withOpacity(0.6), blurRadius: 8)],
              )),
            ),
          ]),
        ]),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji, label, value;
  final Color color;
  const _StatCard(this.emoji, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.25))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 20)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.white54)),
    ]),
  );
}

class _DailyChallengeWidget extends StatefulWidget {
  @override
  State<_DailyChallengeWidget> createState() => _DailyChallengeWidgetState();
}

class _DailyChallengeWidgetState extends State<_DailyChallengeWidget> {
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
      Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen(testName: '⚡ Daily Challenge')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _startDaily,
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF111827), borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.orange.withOpacity(0.35)),
      ),
      child: Row(children: [
        Container(width: 50, height: 50,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.orange.shade700, Colors.deepOrange.shade700]), borderRadius: BorderRadius.circular(14)),
            child: const Center(child: Text('⚡', style: TextStyle(fontSize: 26)))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Daily Challenge', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          Text('10 questions • +50 bonus XP', style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.orange.shade700, Colors.deepOrange.shade700]), borderRadius: BorderRadius.circular(10)),
          child: _loading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Start', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
      ]),
    ),
  );
}

class _QuickPracticeCard extends StatelessWidget {
  final String name, icon;
  final Color color;
  final VoidCallback onTap;
  const _QuickPracticeCard({required this.name, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Container(width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 24)))),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text('Tap to practice', style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 10)),
        ]),
      ]),
    ),
  );
}

class _LeaderboardWidget extends StatelessWidget {
  final List<UserModel> leaderboard;
  final bool loading;
  final String? currentUserId;
  const _LeaderboardWidget({required this.leaderboard, required this.loading, this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final medals = ['🥇', '🥈', '🥉'];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withOpacity(0.06))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('🏆 Leaderboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 14),
        if (loading)
          const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6)))
        else if (leaderboard.isEmpty)
          const Center(child: Text('No data yet. Be the first! 🚀', style: TextStyle(color: Colors.white38)))
        else
          ...leaderboard.take(5).toList().asMap().entries.map((e) {
            final i = e.key; final u = e.value;
            final isMe = u.uid == currentUserId;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFF3B82F6).withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: isMe ? Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)) : null,
              ),
              child: Row(children: [
                Text(i < 3 ? medals[i] : '${i + 1}.', style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(child: Text(
                  isMe ? '${u.displayName ?? 'You'} (You)' : u.displayName ?? 'User',
                  style: TextStyle(color: isMe ? const Color(0xFF60A5FA) : Colors.white70, fontWeight: isMe ? FontWeight.w700 : FontWeight.w500, fontSize: 13),
                )),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text('${u.totalPoints} XP', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ]),
            );
          }),
      ]),
    );
  }
}

class _AchievementsWidget extends StatelessWidget {
  final List<String> badges;
  static const allBadges = [
    {'emoji': '🚀', 'label': 'First Step', 'id': 'first_step'},
    {'emoji': '🔥', 'label': '7-Day Streak', 'id': 'streak_7'},
    {'emoji': '💯', 'label': 'Century', 'id': 'century'},
    {'emoji': '🎯', 'label': 'Perfectionist', 'id': 'perfect_score'},
    {'emoji': '⚡', 'label': 'Speed Demon', 'id': 'speed_demon'},
    {'emoji': '🧮', 'label': 'Math Wizard', 'id': 'math_wizard'},
  ];
  const _AchievementsWidget({required this.badges});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text('Achievements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
      Text('${badges.length}/${allBadges.length}', style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 13)),
    ]),
    const SizedBox(height: 12),
    Row(children: allBadges.map((b) {
      final unlocked = badges.contains(b['id']);
      return Expanded(child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: unlocked ? const Color(0xFF1E293B) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: unlocked ? const Color(0xFFFBBF24).withOpacity(0.4) : Colors.white.withOpacity(0.05)),
        ),
        child: Column(children: [
          Text(b['emoji']!, style: TextStyle(fontSize: 22, color: unlocked ? null : const Color(0xFF111827))),
          const SizedBox(height: 4),
          Text(b['label']!, style: TextStyle(fontSize: 8, color: unlocked ? Colors.white60 : Colors.white24, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ]),
      ));
    }).toList()),
  ]);
}

class _CirclePatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.05)..style = PaintingStyle.stroke..strokeWidth = 1;
    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(size.width, 0), 40.0 + i * 30, paint);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}