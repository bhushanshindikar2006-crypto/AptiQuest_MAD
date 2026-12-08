import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../services/database_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  List<UserModel> _global = [], _weekly = [], _monthly = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = DatabaseService();
    final res = await Future.wait([
      db.getLeaderboard(type: 'global', limit: 20),
      db.getLeaderboard(type: 'weekly', limit: 20),
      db.getLeaderboard(type: 'monthly', limit: 20),
    ]);
    if (mounted) setState(() { _global = res[0]; _weekly = res[1]; _monthly = res[2]; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final me = Provider.of<UserProvider>(context).user;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E), elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('🏆 Leaderboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded, color: Colors.white54), onPressed: _load),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: const Color(0xFF60A5FA),
          unselectedLabelColor: Colors.white38,
          indicatorColor: const Color(0xFF3B82F6),
          tabs: const [Tab(text: 'All Time'), Tab(text: 'Weekly'), Tab(text: 'Monthly')],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6)))
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _LeaderboardList(users: _global, currentUserId: me?.uid),
                _LeaderboardList(users: _weekly, currentUserId: me?.uid, field: 'Weekly XP'),
                _LeaderboardList(users: _monthly, currentUserId: me?.uid, field: 'Monthly XP'),
              ],
            ),
    );
  }
}

class _LeaderboardList extends StatelessWidget {
  final List<UserModel> users;
  final String? currentUserId;
  final String field;
  const _LeaderboardList({required this.users, this.currentUserId, this.field = 'Total XP'});

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return const Center(child: Text('No data yet 🚀\nBe the first to compete!',
          style: TextStyle(color: Colors.white38, fontSize: 16), textAlign: TextAlign.center));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (_, i) => _LeaderboardTile(user: users[i], rank: i + 1, currentUserId: currentUserId, field: field),
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final UserModel user;
  final int rank;
  final String? currentUserId;
  final String field;
  const _LeaderboardTile({required this.user, required this.rank, this.currentUserId, required this.field});

  @override
  Widget build(BuildContext context) {
    final isMe = user.uid == currentUserId;
    final medals = {1: '🥇', 2: '🥈', 3: '🥉'};
    final points = field == 'Weekly XP' ? user.weeklyPoints : field == 'Monthly XP' ? user.monthlyPoints : user.totalPoints;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFF1E3A8A).withOpacity(0.3) : const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isMe ? const Color(0xFF3B82F6).withOpacity(0.5) : Colors.white.withOpacity(0.06),
          width: isMe ? 1.5 : 1,
        ),
      ),
      child: Row(children: [
        SizedBox(
          width: 36,
          child: rank <= 3
              ? Text(medals[rank]!, style: const TextStyle(fontSize: 22))
              : Text('$rank', style: TextStyle(color: Colors.white.withOpacity(0.4), fontWeight: FontWeight.w700, fontSize: 15)),
        ),
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: isMe
                  ? [const Color(0xFF3B82F6), const Color(0xFF8B5CF6)]
                  : [Colors.grey.shade700, Colors.grey.shade600],
            ),
          ),
          child: Center(child: Text(
            (user.displayName?.isNotEmpty == true ? user.displayName![0] : 'U').toUpperCase(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
          )),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            isMe ? '${user.displayName ?? 'You'} (You)' : user.displayName ?? 'User',
            style: TextStyle(color: isMe ? const Color(0xFF60A5FA) : Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
          ),
          Text('Level ${user.level} • ${user.accuracy.toStringAsFixed(0)}% accuracy',
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('$points', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w900, fontSize: 16)),
          Text(field, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10)),
        ]),
      ]),
    );
  }
}
