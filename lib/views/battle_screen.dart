import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/question_model.dart';
import '../models/test_model.dart';
import '../providers/user_provider.dart';
import '../services/database_service.dart';

class BattleScreen extends StatelessWidget {
  const BattleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E),
        elevation: 0,
        title: const Text('Battle Mode', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.red.shade900, Colors.deepOrange.shade800]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(children: [
              Text('⚔️', style: TextStyle(fontSize: 44)),
              SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Battle Arena', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                  Text('Challenge AI, race the clock, or compete with players!', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          _BattleModeCard(
            icon: '🤖',
            title: 'Solo Battle vs AI',
            subtitle: '5 questions • 30 sec each • Beat AI score',
            color: const Color(0xFF3B82F6),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SoloBattleScreen())),
          ),
          const SizedBox(height: 12),
          _BattleModeCard(
            icon: '⏱',
            title: 'Speed Challenge',
            subtitle: '10 questions • Answer as fast as possible',
            color: const Color(0xFF10B981),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpeedChallengeScreen())),
          ),
          const SizedBox(height: 12),
          _BattleModeCard(
            icon: '👥',
            title: '1v1 Multiplayer',
            subtitle: 'Create or join a room code • Live score sync',
            color: const Color(0xFF8B5CF6),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MultiplayerLobbyScreen())),
          ),
          const SizedBox(height: 12),
          _BattleModeCard(
            icon: '🏆',
            title: 'Weekly Tournament',
            subtitle: '15 questions • Climb weekly arena rankings',
            color: const Color(0xFFF59E0B),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TournamentScreen())),
          ),
        ],
      ),
    );
  }
}

class _BattleModeCard extends StatelessWidget {
  final String icon, title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _BattleModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
              Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 12)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: color),
        ]),
      ),
    );
  }
}

// ─── SOLO BATTLE VS AI ────────────────────────────────────────────────────────
class SoloBattleScreen extends StatefulWidget {
  const SoloBattleScreen({super.key});
  @override
  State<SoloBattleScreen> createState() => _SoloBattleScreenState();
}

class _SoloBattleScreenState extends State<SoloBattleScreen> {
  List<QuestionModel> _questions = [];
  bool _loading = true;
  int _currentQ = 0;
  int _userScore = 0;
  int _aiScore = 0;
  int _correctCount = 0;
  int _totalTimeUsed = 0;
  int _timer = 30;
  Timer? _countDown;
  Timer? _advanceTimer;
  bool _answered = false;
  int _selected = -1;
  final List<QuestionResult> _results = [];

  @override
  void initState() {
    super.initState();
    _initQuestions();
  }

  Future<void> _initQuestions() async {
    final all = await DatabaseService().getMergedQuestions();
    if (!mounted) return;
    all.shuffle();
    setState(() {
      _questions = all.take(5).toList();
      _loading = false;
    });
    if (_questions.isNotEmpty) _startTimer();
  }

  void _startTimer() {
    _countDown?.cancel();
    _timer = 30;
    _countDown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        _timer--;
        _totalTimeUsed++;
      });
      if (_timer <= 0) {
        t.cancel();
        _autoAnswer();
      }
    });
  }

  bool _aiGetsQuestionRight(int questionIndex) => ((questionIndex * 7 + 3) % 10) < 6;

  void _autoAnswer() {
    if (!_answered && _questions.isNotEmpty) {
      final q = _questions[_currentQ];
      final aiCorrect = _aiGetsQuestionRight(_currentQ);
      setState(() {
        _answered = true;
        _selected = -1;
        if (aiCorrect) _aiScore += q.points;
      });
      _results.add(QuestionResult(
        questionId: q.id,
        questionText: q.questionText,
        selectedAnswer: -1,
        correctAnswer: q.correctAnswerIndex,
        isCorrect: false,
        timeTakenSeconds: 30,
        pointsEarned: 0,
      ));
      _advanceTimer?.cancel();
      _advanceTimer = Timer(const Duration(milliseconds: 900), _nextQ);
    }
  }

  void _answer(int i) {
    if (_answered) return;
    _countDown?.cancel();
    final q = _questions[_currentQ];
    final isCorrect = i == q.correctAnswerIndex;
    final earned = isCorrect ? q.points : 0;
    final aiCorrect = _aiGetsQuestionRight(_currentQ);

    setState(() {
      _selected = i;
      _answered = true;
      if (isCorrect) {
        _userScore += earned;
        _correctCount++;
      }
      if (aiCorrect) {
        _aiScore += q.points;
      }
    });

    _results.add(QuestionResult(
      questionId: q.id,
      questionText: q.questionText,
      selectedAnswer: i,
      correctAnswer: q.correctAnswerIndex,
      isCorrect: isCorrect,
      timeTakenSeconds: (30 - _timer).clamp(0, 30),
      pointsEarned: earned,
    ));

    _advanceTimer?.cancel();
    _advanceTimer = Timer(const Duration(milliseconds: 1200), _nextQ);
  }

  Future<void> _nextQ() async {
    if (!mounted) return;
    if (_currentQ >= _questions.length - 1) {
      await _finishAndSave();
      return;
    }
    setState(() { _currentQ++; _answered = false; _selected = -1; });
    _startTimer();
  }

  Future<void> _finishAndSave() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user != null) {
      final result = TestResultModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: user.uid,
        testName: '🤖 Solo Battle vs AI',
        topic: 'Mixed',
        questionResults: _results,
        totalQuestions: _questions.length,
        correctAnswers: _correctCount,
        totalPoints: _userScore,
        timeTakenSeconds: _totalTimeUsed,
        completedAt: DateTime.now(),
        difficulty: 'All',
        gameMode: 'battle',
      );
      try {
        await DatabaseService().saveTestResult(result, user);
        if (mounted) await userProvider.fetchUser();
      } catch (e) {
        debugPrint('Failed to save solo battle: $e');
      }
    }
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => BattleResultScreen(userScore: _userScore, aiScore: _aiScore, questions: _questions),
    ));
  }

  @override
  void dispose() {
    _countDown?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _questions.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1E),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6))),
      );
    }

    final q = _questions[_currentQ];
    final user = Provider.of<UserProvider>(context).user;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Expanded(child: _playerBar(user?.displayName ?? 'You', _userScore, const Color(0xFF3B82F6))),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: const Text('VS', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900, fontSize: 14)),
              ),
              Expanded(child: _playerBar('AI Bot', _aiScore, const Color(0xFFEF4444))),
            ]),
          ),
          Text('$_timer', style: TextStyle(
            fontSize: 40, fontWeight: FontWeight.w900,
            color: _timer > 15 ? const Color(0xFF10B981) : _timer > 8 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444),
          )),
          Text('Q${_currentQ + 1}/${_questions.length}', style: const TextStyle(color: Colors.white38, fontSize: 14)),
          const SizedBox(height: 10),
          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [
              Container(
                width: double.infinity, padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12)),
                child: Text(q.questionText, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5)),
              ),
              const SizedBox(height: 12),
              ...List.generate(q.options.length, (i) {
                Color color = Colors.white12;
                Color bg = const Color(0xFF111827);
                if (_answered) {
                  if (i == q.correctAnswerIndex) { color = const Color(0xFF10B981); bg = const Color(0xFF10B981).withOpacity(0.1); }
                  else if (i == _selected) { color = const Color(0xFFEF4444); bg = const Color(0xFFEF4444).withOpacity(0.1); }
                }
                return GestureDetector(
                  onTap: _answered ? null : () => _answer(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: color, width: 1.5)),
                    child: Text(q.options[i], style: TextStyle(color: _answered ? (i == q.correctAnswerIndex ? const Color(0xFF10B981) : Colors.white54) : Colors.white70)),
                  ),
                );
              }),
            ]),
          )),
        ]),
      ),
    );
  }

  Widget _playerBar(String name, int score, Color color) => Column(
    children: [
      Text(name, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13), overflow: TextOverflow.ellipsis),
      const SizedBox(height: 4),
      Text('$score pts', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 20)),
    ],
  );
}

// ─── SPEED CHALLENGE ──────────────────────────────────────────────────────────
class SpeedChallengeScreen extends StatefulWidget {
  const SpeedChallengeScreen({super.key});
  @override
  State<SpeedChallengeScreen> createState() => _SpeedChallengeScreenState();
}

class _SpeedChallengeScreenState extends State<SpeedChallengeScreen> {
  List<QuestionModel> _questions = [];
  bool _loading = true;
  int _current = 0, _score = 0, _totalTime = 0, _correctCount = 0;
  int _timer = 15;
  Timer? _t;
  Timer? _advanceTimer;
  bool _answered = false;
  final List<QuestionResult> _results = [];

  @override
  void initState() {
    super.initState();
    _initQuestions();
  }

  Future<void> _initQuestions() async {
    final all = await DatabaseService().getMergedQuestions();
    if (!mounted) return;
    all.shuffle();
    setState(() {
      _questions = all.take(10).toList();
      _loading = false;
    });
    if (_questions.isNotEmpty) _startTimer();
  }

  void _startTimer() {
    _t?.cancel();
    _timer = 15;
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() { _timer--; _totalTime++; });
      if (_timer <= 0) {
        t.cancel();
        _recordTimeout();
      }
    });
  }

  void _recordTimeout() {
    if (_answered || _questions.isEmpty) return;
    final q = _questions[_current];
    _results.add(QuestionResult(
      questionId: q.id,
      questionText: q.questionText,
      selectedAnswer: -1,
      correctAnswer: q.correctAnswerIndex,
      isCorrect: false,
      timeTakenSeconds: 15,
      pointsEarned: 0,
    ));
    _next();
  }

  void _answer(int i) {
    if (_answered) return;
    _t?.cancel();
    final q = _questions[_current];
    final isCorrect = i == q.correctAnswerIndex;
    final earned = isCorrect ? (q.points + (_timer * 2)) : 0;
    if (isCorrect) {
      _score += earned;
      _correctCount++;
    }
    _results.add(QuestionResult(
      questionId: q.id,
      questionText: q.questionText,
      selectedAnswer: i,
      correctAnswer: q.correctAnswerIndex,
      isCorrect: isCorrect,
      timeTakenSeconds: (15 - _timer).clamp(0, 15),
      pointsEarned: earned,
    ));
    setState(() { _answered = true; });
    _advanceTimer?.cancel();
    _advanceTimer = Timer(const Duration(milliseconds: 600), _next);
  }

  Future<void> _next() async {
    if (!mounted) return;
    if (_current >= _questions.length - 1) {
      await _finishAndSave();
      return;
    }
    setState(() { _current++; _answered = false; });
    _startTimer();
  }

  Future<void> _finishAndSave() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user != null) {
      final result = TestResultModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: user.uid,
        testName: '⏱ Speed Challenge',
        topic: 'Mixed',
        questionResults: _results,
        totalQuestions: _questions.length,
        correctAnswers: _correctCount,
        totalPoints: _score,
        timeTakenSeconds: _totalTime,
        completedAt: DateTime.now(),
        difficulty: 'All',
        gameMode: 'speed',
      );
      try {
        await DatabaseService().saveTestResult(result, user);
        if (mounted) await userProvider.fetchUser();
      } catch (e) {
        debugPrint('Failed to save speed challenge: $e');
      }
    }
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => SpeedResultScreen(score: _score, totalTime: _totalTime, total: _questions.length),
    ));
  }

  @override
  void dispose() {
    _t?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _questions.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1E),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF10B981))),
      );
    }

    final q = _questions[_current];
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: Colors.white38)),
              Text('Q${_current + 1}/${_questions.length}', style: const TextStyle(color: Colors.white70)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                child: Text('$_score pts', style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_current + 1) / _questions.length,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 20),
          Text('$_timer', style: TextStyle(
            fontSize: 56, fontWeight: FontWeight.w900,
            color: _timer > 8 ? const Color(0xFF10B981) : _timer > 4 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444),
          )),
          Text('seconds', style: TextStyle(color: Colors.white.withOpacity(0.4))),
          const SizedBox(height: 16),
          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [
              Container(
                width: double.infinity, padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
                child: Text(q.questionText, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5), textAlign: TextAlign.center),
              ),
              const SizedBox(height: 12),
              ...List.generate(q.options.length, (i) => GestureDetector(
                onTap: _answered ? null : () => _answer(i),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _answered && i == q.correctAnswerIndex ? const Color(0xFF10B981).withOpacity(0.2) : const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _answered && i == q.correctAnswerIndex ? const Color(0xFF10B981) : Colors.white12),
                  ),
                  child: Text(q.options[i], style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                ),
              )),
            ]),
          )),
        ]),
      ),
    );
  }
}

// ─── 1V1 MULTIPLAYER LOBBY & LIVE BATTLE ─────────────────────────────────────
class MultiplayerLobbyScreen extends StatefulWidget {
  const MultiplayerLobbyScreen({super.key});
  @override
  State<MultiplayerLobbyScreen> createState() => _MultiplayerLobbyScreenState();
}

class _MultiplayerLobbyScreenState extends State<MultiplayerLobbyScreen> {
  final TextEditingController _codeCtrl = TextEditingController();
  bool _busy = false;
  String? _createdRoomCode;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  Future<void> _createRoom() async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) {
      _showSnack('Please sign in to host a battle.', const Color(0xFFEF4444));
      return;
    }
    setState(() => _busy = true);
    try {
      final all = await DatabaseService().getMergedQuestions();
      all.shuffle();
      final selected = all.take(5).toList();
      final code = _generateCode();
      await FirebaseFirestore.instance.collection('battles').doc(code).set({
        'roomCode': code,
        'hostUid': user.uid,
        'hostName': user.displayName ?? user.email,
        'hostScore': 0,
        'hostDone': false,
        'guestUid': null,
        'guestName': null,
        'guestScore': 0,
        'guestDone': false,
        'status': 'waiting',
        'questions': selected.map((q) => q.toMap()).toList(),
        'createdAt': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      setState(() {
        _createdRoomCode = code;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showSnack('Could not create room: $e', const Color(0xFFEF4444));
    }
  }

  Future<void> _joinRoom() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (code.length < 4) {
      _showSnack('Enter a valid room code.', const Color(0xFFF59E0B));
      return;
    }
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) {
      _showSnack('Please sign in to join a battle.', const Color(0xFFEF4444));
      return;
    }
    setState(() => _busy = true);
    try {
      final docRef = FirebaseFirestore.instance.collection('battles').doc(code);
      final snap = await docRef.get();
      if (!snap.exists) {
        if (mounted) _showSnack('Room "$code" not found.', const Color(0xFFEF4444));
        return;
      }
      final data = snap.data()!;
      if (data['hostUid'] == user.uid) {
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => MultiplayerBattleScreen(roomCode: code, isHost: true),
        ));
        return;
      }
      if (data['guestUid'] != null && data['guestUid'] != user.uid) {
        if (mounted) _showSnack('Room "$code" is already full.', const Color(0xFFEF4444));
        return;
      }
      await docRef.update({
        'guestUid': user.uid,
        'guestName': user.displayName ?? user.email,
        'status': 'playing',
      });
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => MultiplayerBattleScreen(roomCode: code, isHost: false),
      ));
    } catch (e) {
      if (mounted) _showSnack('Failed to join room: $e', const Color(0xFFEF4444));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('👥 1v1 Multiplayer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.35)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Host a Battle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 6),
              Text('Create a private 5-question room and share the code with a friend.',
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
              const SizedBox(height: 16),
              if (_createdRoomCode == null)
                GestureDetector(
                  onTap: _busy ? null : _createRoom,
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: _busy
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Create Room', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                )
              else
                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance.collection('battles').doc(_createdRoomCode).snapshots(),
                  builder: (context, snap) {
                    final data = snap.data?.data() as Map<String, dynamic>?;
                    final guestName = data?['guestName'] as String?;
                    final ready = guestName != null;
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF8B5CF6).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF8B5CF6)),
                            ),
                            child: Text(_createdRoomCode!,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: 4),
                                textAlign: TextAlign.center),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.copy_rounded, color: Color(0xFFA78BFA)),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: _createdRoomCode!));
                            _showSnack('Room code copied!', const Color(0xFF10B981));
                          },
                        ),
                      ]),
                      const SizedBox(height: 12),
                      Text(
                        ready ? '✅ $guestName joined! Ready to start.' : '⏳ Waiting for opponent to join...',
                        style: TextStyle(color: ready ? const Color(0xFF10B981) : Colors.white60, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => MultiplayerBattleScreen(roomCode: _createdRoomCode!, isHost: true)),
                        ),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: ready ? const Color(0xFF10B981) : const Color(0xFF3B82F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(ready ? 'Start Match Now' : 'Enter Arena (Opponent can join mid-lobby)',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                          ),
                        ),
                      ),
                    ]);
                  },
                ),
            ]),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.35)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Join a Battle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 12),
              TextField(
                controller: _codeCtrl,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(color: Colors.white, letterSpacing: 3, fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  hintText: 'ENTER 6-CHAR CODE',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), letterSpacing: 1),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: _busy ? null : _joinRoom,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF2563EB)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(child: Text('Join Room', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class MultiplayerBattleScreen extends StatefulWidget {
  final String roomCode;
  final bool isHost;
  const MultiplayerBattleScreen({super.key, required this.roomCode, required this.isHost});

  @override
  State<MultiplayerBattleScreen> createState() => _MultiplayerBattleScreenState();
}

class _MultiplayerBattleScreenState extends State<MultiplayerBattleScreen> {
  List<QuestionModel> _questions = [];
  bool _loading = true;
  int _currentQ = 0;
  int _myScore = 0;
  int _correctCount = 0;
  int _totalTimeUsed = 0;
  int _timer = 30;
  Timer? _countDown;
  Timer? _advanceTimer;
  bool _answered = false;
  int _selected = -1;
  final List<QuestionResult> _results = [];

  @override
  void initState() {
    super.initState();
    _loadRoom();
  }

  Future<void> _loadRoom() async {
    final snap = await FirebaseFirestore.instance.collection('battles').doc(widget.roomCode).get();
    if (!mounted) return;
    final raw = (snap.data()?['questions'] as List? ?? []);
    final qs = raw.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return QuestionModel.fromMap(map, map['id']?.toString() ?? '');
    }).toList();
    setState(() {
      _questions = qs;
      _loading = false;
    });
    if (_questions.isNotEmpty) _startTimer();
  }

  void _startTimer() {
    _countDown?.cancel();
    _timer = 30;
    _countDown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() { _timer--; _totalTimeUsed++; });
      if (_timer <= 0) {
        t.cancel();
        _answer(-1);
      }
    });
  }

  Future<void> _answer(int i) async {
    if (_answered || _questions.isEmpty) return;
    _countDown?.cancel();
    final q = _questions[_currentQ];
    final isCorrect = i != -1 && i == q.correctAnswerIndex;
    final earned = isCorrect ? (q.points + _timer) : 0;
    if (isCorrect) _correctCount++;

    setState(() {
      _selected = i;
      _answered = true;
      _myScore += earned;
    });

    _results.add(QuestionResult(
      questionId: q.id,
      questionText: q.questionText,
      selectedAnswer: i,
      correctAnswer: q.correctAnswerIndex,
      isCorrect: isCorrect,
      timeTakenSeconds: i == -1 ? 30 : (30 - _timer).clamp(0, 30),
      pointsEarned: earned,
    ));

    try {
      await FirebaseFirestore.instance.collection('battles').doc(widget.roomCode).update({
        widget.isHost ? 'hostScore' : 'guestScore': _myScore,
      });
    } catch (e) {
      debugPrint('Failed to sync multiplayer score: $e');
    }

    _advanceTimer?.cancel();
    _advanceTimer = Timer(const Duration(milliseconds: 1000), _nextQ);
  }

  Future<void> _nextQ() async {
    if (!mounted) return;
    if (_currentQ >= _questions.length - 1) {
      await _finish();
      return;
    }
    setState(() { _currentQ++; _answered = false; _selected = -1; });
    _startTimer();
  }

  Future<void> _finish() async {
    try {
      await FirebaseFirestore.instance.collection('battles').doc(widget.roomCode).update({
        widget.isHost ? 'hostDone' : 'guestDone': true,
      });
    } catch (e) {
      debugPrint('Failed to mark multiplayer done: $e');
    }

    if (!mounted) return;
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user != null) {
      final result = TestResultModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: user.uid,
        testName: '👥 1v1 Battle (${widget.roomCode})',
        topic: 'Mixed',
        questionResults: _results,
        totalQuestions: _questions.length,
        correctAnswers: _correctCount,
        totalPoints: _myScore,
        timeTakenSeconds: _totalTimeUsed,
        completedAt: DateTime.now(),
        difficulty: 'All',
        gameMode: 'multiplayer',
      );
      try {
        await DatabaseService().saveTestResult(result, user);
        if (mounted) await userProvider.fetchUser();
      } catch (e) {
        debugPrint('Failed to save multiplayer result: $e');
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => MultiplayerResultScreen(roomCode: widget.roomCode, isHost: widget.isHost),
    ));
  }

  @override
  void dispose() {
    _countDown?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _questions.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1E),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
      );
    }
    final q = _questions[_currentQ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: SafeArea(
        child: Column(children: [
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('battles').doc(widget.roomCode).snapshots(),
            builder: (context, snap) {
              final data = snap.data?.data() as Map<String, dynamic>? ?? {};
              final hostScore = data['hostScore'] ?? 0;
              final guestScore = data['guestScore'] ?? 0;
              final hostName = data['hostName'] ?? 'Host';
              final guestName = data['guestName'] ?? 'Opponent';
              final oppName = widget.isHost ? guestName : hostName;
              final oppScore = widget.isHost ? guestScore : hostScore;

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Expanded(child: _scoreBox('You', _myScore, const Color(0xFF3B82F6))),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF8B5CF6).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                    child: Text('VS', style: const TextStyle(color: Color(0xFFA78BFA), fontWeight: FontWeight.w900)),
                  ),
                  Expanded(child: _scoreBox('$oppName', oppScore as int, const Color(0xFFEF4444))),
                ]),
              );
            },
          ),
          Text('$_timer', style: TextStyle(
            fontSize: 38, fontWeight: FontWeight.w900,
            color: _timer > 15 ? const Color(0xFF10B981) : _timer > 8 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444),
          )),
          Text('Q${_currentQ + 1}/${_questions.length}', style: const TextStyle(color: Colors.white38, fontSize: 13)),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white12)),
                  child: Text(q.questionText, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5)),
                ),
                const SizedBox(height: 12),
                ...List.generate(q.options.length, (i) {
                  Color color = Colors.white12;
                  Color bg = const Color(0xFF111827);
                  if (_answered) {
                    if (i == q.correctAnswerIndex) { color = const Color(0xFF10B981); bg = const Color(0xFF10B981).withOpacity(0.1); }
                    else if (i == _selected) { color = const Color(0xFFEF4444); bg = const Color(0xFFEF4444).withOpacity(0.1); }
                  }
                  return GestureDetector(
                    onTap: _answered ? null : () => _answer(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: color, width: 1.5)),
                      child: Text(q.options[i], style: const TextStyle(color: Colors.white70)),
                    ),
                  );
                }),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _scoreBox(String name, int score, Color color) => Column(children: [
    Text(name, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13), overflow: TextOverflow.ellipsis),
    Text('$score pts', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 20)),
  ]);
}

class MultiplayerResultScreen extends StatelessWidget {
  final String roomCode;
  final bool isHost;
  const MultiplayerResultScreen({super.key, required this.roomCode, required this.isHost});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('battles').doc(roomCode).snapshots(),
        builder: (context, snap) {
          final data = snap.data?.data() as Map<String, dynamic>? ?? {};
          final myScore = (data[isHost ? 'hostScore' : 'guestScore'] as num?)?.toInt() ?? 0;
          final oppScore = (data[isHost ? 'guestScore' : 'hostScore'] as num?)?.toInt() ?? 0;
          final oppDone = data[isHost ? 'guestDone' : 'hostDone'] == true;
          final oppName = (data[isHost ? 'guestName' : 'hostName'] as String?) ?? 'Opponent';
          final won = myScore > oppScore;
          final tie = myScore == oppScore;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(!oppDone ? '⏳' : won ? '🏆' : tie ? '🤝' : '😤', style: const TextStyle(fontSize: 72)),
                const SizedBox(height: 12),
                Text(
                  !oppDone
                      ? 'Waiting for $oppName...'
                      : won
                          ? 'Victory!'
                          : tie
                              ? 'It\'s a Tie!'
                              : '$oppName Won!',
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Column(children: [
                    const Text('You', style: TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.w700)),
                    Text('$myScore', style: const TextStyle(color: Color(0xFF3B82F6), fontSize: 38, fontWeight: FontWeight.w900)),
                  ]),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text('VS', style: TextStyle(color: Colors.white38, fontWeight: FontWeight.w700)),
                  ),
                  Column(children: [
                    Text(oppName, style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w700)),
                    Text('$oppScore', style: const TextStyle(color: Color(0xFFEF4444), fontSize: 38, fontWeight: FontWeight.w900)),
                  ]),
                ]),
                const SizedBox(height: 36),
                GestureDetector(
                  onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text('Back to Home', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

// ─── WEEKLY TOURNAMENT ────────────────────────────────────────────────────────
class TournamentScreen extends StatelessWidget {
  const TournamentScreen({super.key});

  String _currentTournamentId() {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
    final week = ((dayOfYear - now.weekday + 10) / 7).floor();
    return 'week_${now.year}_$week';
  }

  @override
  Widget build(BuildContext context) {
    final tournamentId = _currentTournamentId();
    final me = Provider.of<UserProvider>(context).user;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('🏆 Weekly Tournament', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFB45309), Color(0xFFF59E0B)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Arena Gauntlet • 15 Questions', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
              const SizedBox(height: 6),
              const Text('20s per question • Highest score counts for this week\'s standings.',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => TournamentPlayScreen(tournamentId: tournamentId),
                )),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.25), borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: Text('Enter Tournament 🚀', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Live Standings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tournaments')
                  .doc(tournamentId)
                  .collection('entries')
                  .orderBy('score', descending: true)
                  .limit(50)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B)));
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No entries yet this week.\nBe the first to set a high score! 🏆',
                        style: TextStyle(color: Colors.white38), textAlign: TextAlign.center),
                  );
                }
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final d = docs[i].data() as Map<String, dynamic>;
                    final isMe = docs[i].id == me?.uid;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isMe ? const Color(0xFFF59E0B).withOpacity(0.15) : const Color(0xFF111827),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isMe ? const Color(0xFFF59E0B).withOpacity(0.5) : Colors.white.withOpacity(0.06)),
                      ),
                      child: Row(children: [
                        SizedBox(width: 30, child: Text('#${i + 1}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800))),
                        Expanded(
                          child: Text(
                            isMe ? '${d['displayName'] ?? 'You'} (You)' : (d['displayName'] ?? 'Player'),
                            style: TextStyle(color: isMe ? const Color(0xFFFBBF24) : Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text('${d['score'] ?? 0} pts', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w900)),
                      ]),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class TournamentPlayScreen extends StatefulWidget {
  final String tournamentId;
  const TournamentPlayScreen({super.key, required this.tournamentId});

  @override
  State<TournamentPlayScreen> createState() => _TournamentPlayScreenState();
}

class _TournamentPlayScreenState extends State<TournamentPlayScreen> {
  List<QuestionModel> _questions = [];
  bool _loading = true;
  int _current = 0, _score = 0, _totalTime = 0, _correctCount = 0;
  int _timer = 20;
  Timer? _t;
  Timer? _advanceTimer;
  bool _answered = false;
  int _selected = -1;
  final List<QuestionResult> _results = [];

  @override
  void initState() {
    super.initState();
    _initQuestions();
  }

  Future<void> _initQuestions() async {
    final all = await DatabaseService().getMergedQuestions();
    if (!mounted) return;
    all.shuffle();
    setState(() {
      _questions = all.take(15).toList();
      _loading = false;
    });
    if (_questions.isNotEmpty) _startTimer();
  }

  void _startTimer() {
    _t?.cancel();
    _timer = 20;
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() { _timer--; _totalTime++; });
      if (_timer <= 0) {
        t.cancel();
        _answer(-1);
      }
    });
  }

  void _answer(int i) {
    if (_answered || _questions.isEmpty) return;
    _t?.cancel();
    final q = _questions[_current];
    final isCorrect = i != -1 && i == q.correctAnswerIndex;
    final earned = isCorrect ? (q.points + _timer) : 0;
    if (isCorrect) {
      _score += earned;
      _correctCount++;
    }
    _results.add(QuestionResult(
      questionId: q.id,
      questionText: q.questionText,
      selectedAnswer: i,
      correctAnswer: q.correctAnswerIndex,
      isCorrect: isCorrect,
      timeTakenSeconds: i == -1 ? 20 : (20 - _timer).clamp(0, 20),
      pointsEarned: earned,
    ));
    setState(() { _answered = true; _selected = i; });
    _advanceTimer?.cancel();
    _advanceTimer = Timer(const Duration(milliseconds: 650), _next);
  }

  Future<void> _next() async {
    if (!mounted) return;
    if (_current >= _questions.length - 1) {
      await _finishAndSave();
      return;
    }
    setState(() { _current++; _answered = false; _selected = -1; });
    _startTimer();
  }

  Future<void> _finishAndSave() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user != null) {
      try {
        final entryRef = FirebaseFirestore.instance
            .collection('tournaments')
            .doc(widget.tournamentId)
            .collection('entries')
            .doc(user.uid);
        final prev = await entryRef.get();
        final prevScore = (prev.data()?['score'] as num?)?.toInt() ?? 0;
        if (_score >= prevScore) {
          await entryRef.set({
            'uid': user.uid,
            'displayName': user.displayName ?? user.email,
            'score': _score,
            'correctAnswers': _correctCount,
            'totalQuestions': _questions.length,
            'updatedAt': DateTime.now().toIso8601String(),
          });
        }
        final result = TestResultModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: user.uid,
          testName: '🏆 Weekly Tournament',
          topic: 'Mixed',
          questionResults: _results,
          totalQuestions: _questions.length,
          correctAnswers: _correctCount,
          totalPoints: _score,
          timeTakenSeconds: _totalTime,
          completedAt: DateTime.now(),
          difficulty: 'All',
          gameMode: 'tournament',
        );
        await DatabaseService().saveTestResult(result, user);
        if (mounted) await userProvider.fetchUser();
      } catch (e) {
        debugPrint('Failed to save tournament entry: $e');
      }
    }
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => SpeedResultScreen(score: _score, totalTime: _totalTime, total: _questions.length),
    ));
  }

  @override
  void dispose() {
    _t?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _questions.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1E),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B))),
      );
    }

    final q = _questions[_current];
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: Colors.white38)),
              Text('Q${_current + 1}/${_questions.length}', style: const TextStyle(color: Colors.white70)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                child: Text('$_score pts', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_current + 1) / _questions.length,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 18),
          Text('$_timer', style: TextStyle(
            fontSize: 48, fontWeight: FontWeight.w900,
            color: _timer > 10 ? const Color(0xFF10B981) : _timer > 5 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444),
          )),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
                  child: Text(q.questionText, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5)),
                ),
                const SizedBox(height: 12),
                ...List.generate(q.options.length, (i) {
                  Color color = Colors.white12;
                  Color bg = const Color(0xFF111827);
                  if (_answered) {
                    if (i == q.correctAnswerIndex) { color = const Color(0xFF10B981); bg = const Color(0xFF10B981).withOpacity(0.15); }
                    else if (i == _selected) { color = const Color(0xFFEF4444); bg = const Color(0xFFEF4444).withOpacity(0.15); }
                  }
                  return GestureDetector(
                    onTap: _answered ? null : () => _answer(i),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: color)),
                      child: Text(q.options[i], style: const TextStyle(color: Colors.white70)),
                    ),
                  );
                }),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class SpeedResultScreen extends StatelessWidget {
  final int score, totalTime, total;
  const SpeedResultScreen({super.key, required this.score, required this.totalTime, required this.total});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('⚡', style: TextStyle(fontSize: 64)),
        const Text('Challenge Complete!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 24),
        Text('$score', style: const TextStyle(color: Color(0xFF10B981), fontSize: 72, fontWeight: FontWeight.w900)),
        const Text('Total Score', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 12),
        Text('Completed $total Q in ${totalTime}s', style: const TextStyle(color: Colors.white38)),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]), borderRadius: BorderRadius.circular(14)),
            child: const Text('Back to Home', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ),
      ])),
    );
  }
}

class BattleResultScreen extends StatelessWidget {
  final int userScore, aiScore;
  final List<QuestionModel> questions;
  const BattleResultScreen({super.key, required this.userScore, required this.aiScore, required this.questions});

  @override
  Widget build(BuildContext context) {
    final won = userScore >= aiScore;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(won ? '🏆' : '😤', style: const TextStyle(fontSize: 80)),
        Text(won ? 'You Won!' : 'AI Wins!',
            style: TextStyle(color: won ? const Color(0xFF10B981) : const Color(0xFFEF4444), fontSize: 32, fontWeight: FontWeight.w900)),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _scoreChip('You', userScore, const Color(0xFF3B82F6)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('VS', style: TextStyle(color: Colors.white38, fontWeight: FontWeight.w700))),
          _scoreChip('AI', aiScore, const Color(0xFFEF4444)),
        ]),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]), borderRadius: BorderRadius.circular(14)),
            child: const Text('Back to Home', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ),
      ])),
    );
  }

  Widget _scoreChip(String name, int score, Color color) => Column(children: [
    Text(name, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    Text('$score', style: TextStyle(color: color, fontSize: 40, fontWeight: FontWeight.w900)),
    const Text('pts', style: TextStyle(color: Colors.white38, fontSize: 12)),
  ]);
}
