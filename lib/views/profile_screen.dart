import 'package:flutter/material.dart';
import '../screens/leaderboard_screen.dart';
import '../screens/stats_screen.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/database_service.dart';
import '../models/test_model.dart';
import '../utils/colors.dart';
import '../main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<TestResultModel> _history = [];
  bool _loadingHistory = false;

  static const badges = [
    {'id': 'first_step', 'emoji': '🚀', 'label': 'First Step', 'desc': 'Complete first test'},
    {'id': 'streak_7', 'emoji': '🔥', 'label': '7-Day Streak', 'desc': '7 consecutive days'},
    {'id': 'streak_30', 'emoji': '💎', 'label': 'Streak Warrior', 'desc': '30-day streak'},
    {'id': 'century', 'emoji': '💯', 'label': 'Century', 'desc': '100 questions done'},
    {'id': 'perfect_score', 'emoji': '🎯', 'label': 'Perfectionist', 'desc': '100% on a test'},
    {'id': 'speed_demon', 'emoji': '⚡', 'label': 'Speed Demon', 'desc': 'Fast & accurate'},
    {'id': 'math_wizard', 'emoji': '🧮', 'label': 'Math Wizard', 'desc': '90%+ in Quant'},
    {'id': 'logic_master', 'emoji': '🧩', 'label': 'Logic Master', 'desc': '90%+ in Reasoning'},
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _loadingHistory = true);
    final up = Provider.of<UserProvider>(context, listen: false);
    await up.fetchUser();
    final user = up.user;
    if (user != null) {
      _history = await DatabaseService().getUserResults(user.uid);
    }
    if (mounted) setState(() => _loadingHistory = false);
  }

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out', style: TextStyle(color: Colors.white)),
        content: const Text('Sure you want to leave?', style: TextStyle(color: Colors.white60)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay', style: TextStyle(color: Color(0xFF60A5FA)))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), style: TextButton.styleFrom(foregroundColor: AppColors.errorRed), child: const Text('Leave')),
        ],
      ),
    );
    if (confirm == true) {
      await Provider.of<UserProvider>(context, listen: false).signOut();
      navigatorKey.currentState?.pushNamedAndRemoveUntil('/auth', (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    if (user == null) return const SizedBox();
    final initials = user.displayName?.isNotEmpty == true ? user.displayName![0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        color: const Color(0xFF3B82F6),
        backgroundColor: const Color(0xFF111827),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: const Color(0xFF0A0F1E), floating: true, elevation: 0,
              title: const Text('Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              actions: [
                IconButton(icon: const Icon(Icons.logout_rounded, color: Colors.white54), onPressed: _signOut),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(delegate: SliverChildListDelegate([
                // Avatar + name
                Center(child: Column(children: [
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]),
                      boxShadow: [BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.4), blurRadius: 20)],
                    ),
                    child: Center(child: Text(initials, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white))),
                  ),
                  const SizedBox(height: 12),
                  Text(user.displayName ?? 'Hero', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22)),
                  const SizedBox(height: 4),
                  Text(user.email, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Level ${user.level} ${user.levelTitle} • ${user.totalPoints} XP',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ])),
                const SizedBox(height: 24),

                // XP Progress
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withOpacity(0.06))),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Level ${user.level}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                      Text('${user.pointsToNextLevel} XP to Level ${user.level + 1}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ]),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: user.levelProgress.clamp(0.0, 1.0),
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFBBF24)),
                        minHeight: 10,
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),

                // Stats grid
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
                  children: [
                    _statCard('Tests Taken', '${user.totalTestsTaken}', '📋', const Color(0xFF3B82F6)),
                    _statCard('Accuracy', '${user.accuracy.toStringAsFixed(1)}%', '🎯', const Color(0xFF10B981)),
                    _statCard('Current Streak', '${user.currentStreak} 🔥', '📅', const Color(0xFFF59E0B)),
                    _statCard('Best Streak', '${user.longestStreak} days', '⚡', const Color(0xFF8B5CF6)),
                  ],
                ),
                const SizedBox(height: 20),

                // Badges
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Achievements', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('${user.badges.length}/${badges.length}', style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 13)),
                ]),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.9,
                  children: badges.map((b) {
                    final unlocked = user.badges.contains(b['id']);
                    return GestureDetector(
                      onTap: () => _showBadgeDetail(b, unlocked),
                      child: Container(
                        decoration: BoxDecoration(
                          color: unlocked ? const Color(0xFF1E293B) : const Color(0xFF0D1117),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: unlocked ? const Color(0xFFFBBF24).withOpacity(0.4) : Colors.white.withOpacity(0.05)),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(b['emoji']!, style: TextStyle(fontSize: 24, color: unlocked ? null : const Color(0xFF1F2937))),
                          const SizedBox(height: 4),
                          Text(b['label']!, textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 9, color: unlocked ? Colors.white70 : Colors.white24, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Nav buttons
                Row(children: [
                  Expanded(child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen())),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: const Color(0xFF3B82F6).withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3))),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.bar_chart_rounded, color: Color(0xFF60A5FA), size: 18),
                        SizedBox(width: 8),
                        Text('My Stats', style: TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3))),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.emoji_events_rounded, color: Color(0xFFF59E0B), size: 18),
                        SizedBox(width: 8),
                        Text('Leaderboard', style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  )),
                ]),
                const SizedBox(height: 16),

                // Recent history
                const Text('Recent Tests', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 12),
                if (_loadingHistory)
                  const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6)))
                else if (_history.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.06))),
                    child: const Center(child: Text('No tests taken yet. Start practising! 🚀', style: TextStyle(color: Colors.white54))),
                  )
                else
                  ..._history.map((r) => _HistoryTile(result: r)),

                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _signOut,
                  child: Container(
                    height: 52, width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.errorRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.errorRed.withOpacity(0.4)),
                    ),
                    child: const Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.logout_rounded, color: AppColors.errorRed, size: 18),
                      SizedBox(width: 8),
                      Text('Sign Out', style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.w700, fontSize: 15)),
                    ])),
                  ),
                ),
                const SizedBox(height: 24),
              ])),
            ),
          ],
        ),
      ),
    );
  }

  void _showBadgeDetail(Map<String, String> badge, bool unlocked) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Center(child: Text(badge['emoji']!, style: const TextStyle(fontSize: 44))),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(badge['label']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(badge['desc']!, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: unlocked ? const Color(0xFF10B981).withOpacity(0.15) : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(unlocked ? '✅ Unlocked!' : '🔒 Locked', style: TextStyle(color: unlocked ? const Color(0xFF10B981) : Colors.white38, fontWeight: FontWeight.w700)),
        ),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK', style: TextStyle(color: Color(0xFF60A5FA))))],
    ));
  }

  Widget _statCard(String label, String value, String emoji, Color color) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.25))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 20)),
      const Spacer(),
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18)),
      Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
    ]),
  );
}

class _HistoryTile extends StatelessWidget {
  final TestResultModel result;
  const _HistoryTile({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = result.percentage >= 70 ? const Color(0xFF10B981) : result.percentage >= 50 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.06))),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Center(child: Text('${result.percentage.toStringAsFixed(0)}%', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(result.testName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13), overflow: TextOverflow.ellipsis),
          Text('${result.correctAnswers}/${result.totalQuestions} • ${result.timeTakenSeconds}s', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Text('+${result.totalPoints} XP', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      ]),
    );
  }
}
