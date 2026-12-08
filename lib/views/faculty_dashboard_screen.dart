// NEW: Faculty Dashboard Screen
// Role: 'faculty' users land here instead of the student DashboardScreen.
// Features:
//   1. Student list with scores / attempts / accuracy
//   2. CSV question upload via CsvService
//   3. Upload history / error report dialog

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/csv_service.dart';
import '../models/question_model.dart';
import '../models/user_model.dart';
import '../main.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FacultyDashboardScreen extends StatefulWidget {
  const FacultyDashboardScreen({super.key});

  @override
  State<FacultyDashboardScreen> createState() => _FacultyDashboardScreenState();
}

class _FacultyDashboardScreenState extends State<FacultyDashboardScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final CsvService _csvService = CsvService();

  bool _uploading = false;
  CsvUploadResult? _lastUploadResult;
  Future<AggregateQuerySnapshot>? _questionCountFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _refreshQuestionCount();
  }

  void _refreshQuestionCount() {
    _questionCountFuture = FirebaseFirestore.instance.collection('questions').count().get();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Sign Out ────────────────────────────────────────────────────────────────
  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    navigatorKey.currentState?.pushNamedAndRemoveUntil('/auth', (_) => false);
  }

  // ── CSV Upload ───────────────────────────────────────────────────────────────
  Future<void> _handleCsvUpload() async {
    setState(() {
      _uploading = true;
      _lastUploadResult = null;
    });
    try {
      final result = await _csvService.pickParseAndUpload();
      if (!mounted) return;
      if (result == null) {
        setState(() => _uploading = false);
        return;
      }
      setState(() {
        _lastUploadResult = result;
        _uploading = false;
        _refreshQuestionCount();
      });
      _showUploadResultDialog(result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploading = false);
      _showErrorSnack('Upload failed: $e');
    }
  }

  void _showUploadResultDialog(CsvUploadResult result) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Icon(
            result.uploaded > 0 ? Icons.check_circle_rounded : Icons.error_rounded,
            color: result.uploaded > 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          ),
          const SizedBox(width: 10),
          const Text('Upload Complete', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        ]),
        content: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            _resultRow('✅ Uploaded', '${result.uploaded} questions', const Color(0xFF10B981)),
            const SizedBox(height: 6),
            _resultRow('❌ Failed rows', '${result.failed}', const Color(0xFFEF4444)),
            if (result.errors.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Errors:', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              ...result.errors.take(10).map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• ${e.message}',
                    style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12, height: 1.4)),
              )),
              if (result.errors.length > 10)
                Text('... and ${result.errors.length - 10} more errors.',
                    style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value, Color color) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 13)),
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
    ],
  );

  void _showErrorSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            backgroundColor: const Color(0xFF0A0F1E),
            floating: true,
            pinned: true,
            elevation: 0,
            title: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
                ),
                child: const Center(child: Text('F', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18))),
              ),
              const SizedBox(width: 10),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Faculty Dashboard', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                Text('AptiQuest', style: TextStyle(color: Colors.white38, fontSize: 11)),
              ]),
            ]),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white38, size: 20),
                onPressed: _signOut,
                tooltip: 'Sign Out',
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF8B5CF6),
              indicatorWeight: 3,
              labelColor: const Color(0xFFA78BFA),
              unselectedLabelColor: Colors.white38,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(icon: Icon(Icons.people_rounded, size: 18), text: 'Students'),
                Tab(icon: Icon(Icons.upload_file_rounded, size: 18), text: 'Upload Q&A'),
                Tab(icon: Icon(Icons.library_books_rounded, size: 18), text: 'Questions'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _StudentsTab(),
            _UploadTab(
              uploading: _uploading,
              lastResult: _lastUploadResult,
              questionCountFuture: _questionCountFuture,
              onUpload: _handleCsvUpload,
            ),
            _QuestionsTab(onDeleted: () => setState(_refreshQuestionCount)),
          ],
        ),
      ),
    );
  }
}

// ─── Students Tab ──────────────────────────────────────────────────────────────
class _StudentsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'student')
          .orderBy('totalPoints', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)));
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.error_rounded, color: Color(0xFFEF4444), size: 48),
              const SizedBox(height: 12),
              Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white54)),
            ]),
          );
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('🎓', style: TextStyle(fontSize: 48)),
              SizedBox(height: 12),
              Text('No students enrolled yet.', style: TextStyle(color: Colors.white54, fontSize: 15)),
            ]),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final student = UserModel.fromMap(data, docs[i].id);
            return _StudentCard(student: student, rank: i + 1);
          },
        );
      },
    );
  }
}

class _StudentCard extends StatelessWidget {
  final UserModel student;
  final int rank;
  const _StudentCard({required this.student, required this.rank});

  @override
  Widget build(BuildContext context) {
    final medals = {1: '🥇', 2: '🥈', 3: '🥉'};
    final accuracyStr = student.accuracy.toStringAsFixed(1);
    final accuracyColor = student.accuracy >= 80
        ? const Color(0xFF10B981)
        : student.accuracy >= 50
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF4444);

    return GestureDetector(
      onTap: () => _showStudentDetails(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          // Rank / Avatar
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: rank <= 3
                    ? [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)]
                    : [const Color(0xFF374151), const Color(0xFF1F2937)],
              ),
            ),
            child: Center(
              child: Text(
                medals[rank] ?? '$rank',
                style: TextStyle(
                  fontSize: rank <= 3 ? 22 : 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              student.displayName ?? student.email,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(student.email, style: const TextStyle(color: Colors.white38, fontSize: 11), overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(children: [
              _MiniStat('Tests', '${student.totalTestsTaken}', const Color(0xFF3B82F6)),
              const SizedBox(width: 10),
              _MiniStat('Accuracy', '$accuracyStr%', accuracyColor),
              const SizedBox(width: 10),
              _MiniStat('Streak', '🔥${student.currentStreak}', const Color(0xFFF59E0B)),
            ]),
          ])),
          const SizedBox(width: 10),

          // Points badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${student.totalPoints}', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w900, fontSize: 15)),
              const Text('XP', style: TextStyle(color: Color(0xFFF59E0B), fontSize: 9, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
      ),
    );
  }

  void _showStudentDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111827),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(student.displayName ?? student.email,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
          const SizedBox(height: 4),
          Text('${student.email} • Level ${student.level} (${student.levelTitle})',
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _MiniStat('Questions', '${student.totalQuestionsAttempted}', const Color(0xFF3B82F6)),
            _MiniStat('Correct', '${student.totalCorrectAnswers}', const Color(0xFF10B981)),
            _MiniStat('Best Streak', '${student.longestStreak}d', const Color(0xFFF59E0B)),
          ]),
          if (student.strongTopics.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Strong: ${student.strongTopics.join(', ')}',
                style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.w600)),
          ],
          if (student.weakTopics.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Needs Focus: ${student.weakTopics.join(', ')}',
                style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MiniStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11)),
    const SizedBox(width: 3),
    Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
  ]);
}

// ─── Upload Tab ────────────────────────────────────────────────────────────────
class _UploadTab extends StatelessWidget {
  final bool uploading;
  final CsvUploadResult? lastResult;
  final Future<AggregateQuerySnapshot>? questionCountFuture;
  final VoidCallback onUpload;
  const _UploadTab({
    required this.uploading,
    required this.lastResult,
    required this.questionCountFuture,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 80),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Header
        const Text('Upload Questions via CSV', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Pick a CSV file to bulk-upload questions into Firestore.',
            style: TextStyle(color: Colors.white54, fontSize: 13, height: 1.5)),
        const SizedBox(height: 24),

        // CSV format card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.info_outline_rounded, color: Color(0xFFA78BFA), size: 18),
              SizedBox(width: 8),
              Text('Required CSV Format', style: TextStyle(color: Color(0xFFA78BFA), fontWeight: FontWeight.w700, fontSize: 14)),
            ]),
            const SizedBox(height: 12),
            _FormatRow('Column 1', 'Question text'),
            _FormatRow('Column 2', 'Option A'),
            _FormatRow('Column 3', 'Option B'),
            _FormatRow('Column 4', 'Option C'),
            _FormatRow('Column 5', 'Option D'),
            _FormatRow('Column 6', 'Correct Answer Index (0=A, 1=B, 2=C, 3=D)'),
            _FormatRow('Column 7', 'Topic'),
            _FormatRow('Column 8', 'Subtopic'),
            _FormatRow('Column 9', 'Difficulty (Easy / Medium / Hard)'),
            _FormatRow('Column 10', 'Points (e.g. 10)'),
            const SizedBox(height: 10),
            const Text('⚠️ First row must be the header row (any text).',
                style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.5)),
          ]),
        ),
        const SizedBox(height: 24),

        // Upload button
        GestureDetector(
          onTap: uploading ? null : onUpload,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            height: 58,
            decoration: BoxDecoration(
              gradient: uploading
                  ? null
                  : const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
              color: uploading ? const Color(0xFF1E293B) : null,
              borderRadius: BorderRadius.circular(16),
              boxShadow: uploading
                  ? []
                  : [BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 6))],
            ),
            child: Center(
              child: uploading
                  ? const Row(mainAxisSize: MainAxisSize.min, children: [
                      SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Color(0xFFA78BFA), strokeWidth: 2.5)),
                      SizedBox(width: 12),
                      Text('Uploading...', style: TextStyle(color: Color(0xFFA78BFA), fontWeight: FontWeight.w700, fontSize: 15)),
                    ])
                  : const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.upload_file_rounded, color: Colors.white, size: 22),
                      SizedBox(width: 10),
                      Text('Pick CSV & Upload', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                    ]),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Last result summary
        if (lastResult != null) ...[
          const Text('Last Upload Result', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.07)),
            ),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _ResultStat('Uploaded', '${lastResult!.uploaded}', const Color(0xFF10B981)),
                _ResultStat('Parse Errors', '${lastResult!.errors.where((e) => e.row > 0).length}', const Color(0xFFEF4444)),
                _ResultStat('Total Rows', '${lastResult!.uploaded + lastResult!.failed}', const Color(0xFF60A5FA)),
              ]),
            ]),
          ),
        ],

        const SizedBox(height: 30),

        // Question count in Firestore
        FutureBuilder<AggregateQuerySnapshot>(
          future: questionCountFuture,
          builder: (context, snap) {
            final count = snap.data?.count ?? 0;
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Row(children: [
                const Icon(Icons.quiz_rounded, color: Color(0xFF8B5CF6), size: 28),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$count', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                  const Text('Total Questions in Database', style: TextStyle(color: Colors.white54, fontSize: 12)),
                ]),
              ]),
            );
          },
        ),
      ]),
    );
  }
}

class _FormatRow extends StatelessWidget {
  final String col, desc;
  const _FormatRow(this.col, this.desc);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 90, child: Text(col, style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 11, fontWeight: FontWeight.w600))),
      Expanded(child: Text(desc, style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.4))),
    ]),
  );
}

class _ResultStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _ResultStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
  ]);
}

// ─── Questions Tab ─────────────────────────────────────────────────────────────
class _QuestionsTab extends StatelessWidget {
  final VoidCallback onDeleted;
  const _QuestionsTab({required this.onDeleted});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('questions').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(
            child: Text('No uploaded questions in Firestore yet.\nUse the Upload Q&A tab to import a CSV.',
                style: TextStyle(color: Colors.white54), textAlign: TextAlign.center),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final q = QuestionModel.fromMap(docs[i].data() as Map<String, dynamic>, docs[i].id);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(q.questionText,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${q.topic} • ${q.difficulty} • +${q.points} XP',
                        style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 11)),
                  ]),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
                  onPressed: () async {
                    await FirebaseFirestore.instance.collection('questions').doc(docs[i].id).delete();
                    onDeleted();
                  },
                ),
              ]),
            );
          },
        );
      },
    );
  }
}
