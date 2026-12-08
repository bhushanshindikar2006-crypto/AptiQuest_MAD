// MODIFIED: Added role field for faculty/student differentiation
class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;
  final DateTime createdAt;
  final int totalTestsTaken;
  final int totalQuestionsAttempted;
  final int totalCorrectAnswers;
  final int totalPoints;
  final int currentStreak;
  final int longestStreak;
  final List<String> badges;
  final Map<String, dynamic> topicWisePerformance;
  final List<String> weakTopics;
  final List<String> strongTopics;
  final DateTime? lastActiveDate;
  final int weeklyPoints;
  final int monthlyPoints;
  // NEW: Role field — 'student' or 'faculty'
  final String role;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    required this.createdAt,
    this.totalTestsTaken = 0,
    this.totalQuestionsAttempted = 0,
    this.totalCorrectAnswers = 0,
    this.totalPoints = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.badges = const [],
    this.topicWisePerformance = const {},
    this.weakTopics = const [],
    this.strongTopics = const [],
    this.lastActiveDate,
    this.weeklyPoints = 0,
    this.monthlyPoints = 0,
    this.role = 'student', // NEW
  });

  Map<String, dynamic> toMap() => {
    'uid': uid, 'email': email, 'displayName': displayName, 'photoURL': photoURL,
    'createdAt': createdAt.toIso8601String(),
    'totalTestsTaken': totalTestsTaken,
    'totalQuestionsAttempted': totalQuestionsAttempted,
    'totalCorrectAnswers': totalCorrectAnswers,
    'totalPoints': totalPoints, 'currentStreak': currentStreak,
    'longestStreak': longestStreak, 'badges': badges,
    'topicWisePerformance': topicWisePerformance,
    'weakTopics': weakTopics, 'strongTopics': strongTopics,
    'lastActiveDate': lastActiveDate?.toIso8601String(),
    'weeklyPoints': weeklyPoints, 'monthlyPoints': monthlyPoints,
    'role': role, // NEW
  };

  static DateTime _parseDate(dynamic value, {DateTime? fallback}) {
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? fallback ?? DateTime.now();
    }
    if (value != null) {
      try {
        // Supports Firestore Timestamp without adding a direct cloud_firestore dependency to models.
        final dt = (value as dynamic).toDate();
        if (dt is DateTime) return dt;
      } catch (_) {}
    }
    return fallback ?? DateTime.now();
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) => UserModel(
    uid: uid,
    email: map['email'] ?? '',
    displayName: map['displayName'],
    photoURL: map['photoURL'],
    createdAt: _parseDate(map['createdAt']),
    totalTestsTaken: map['totalTestsTaken'] ?? 0,
    totalQuestionsAttempted: map['totalQuestionsAttempted'] ?? 0,
    totalCorrectAnswers: map['totalCorrectAnswers'] ?? 0,
    totalPoints: map['totalPoints'] ?? 0,
    currentStreak: map['currentStreak'] ?? 0,
    longestStreak: map['longestStreak'] ?? 0,
    badges: List<String>.from(map['badges'] ?? []),
    topicWisePerformance: Map<String, dynamic>.from(map['topicWisePerformance'] ?? {}),
    weakTopics: List<String>.from(map['weakTopics'] ?? []),
    strongTopics: List<String>.from(map['strongTopics'] ?? []),
    lastActiveDate: map['lastActiveDate'] != null ? _parseDate(map['lastActiveDate']) : null,
    weeklyPoints: map['weeklyPoints'] ?? 0,
    monthlyPoints: map['monthlyPoints'] ?? 0,
    role: map['role'] ?? 'student',
  );

  double get accuracy => totalQuestionsAttempted == 0 ? 0 : (totalCorrectAnswers / totalQuestionsAttempted) * 100;
  int get level => (totalPoints / 500).floor() + 1;
  int get pointsToNextLevel => (level * 500) - totalPoints;
  double get levelProgress => (totalPoints % 500) / 500.0;

  String get levelTitle {
    if (level <= 10) return 'Beginner';
    if (level <= 20) return 'Apprentice';
    if (level <= 30) return 'Proficient';
    if (level <= 40) return 'Expert';
    if (level <= 50) return 'Master';
    return 'Grandmaster';
  }

  UserModel copyWith({
    int? totalPoints, int? totalTestsTaken, int? totalQuestionsAttempted,
    int? totalCorrectAnswers, int? currentStreak, int? longestStreak,
    List<String>? badges, Map<String, dynamic>? topicWisePerformance,
    List<String>? weakTopics, List<String>? strongTopics,
    DateTime? lastActiveDate, int? weeklyPoints, int? monthlyPoints,
    String? role, // NEW
  }) => UserModel(
    uid: uid, email: email, displayName: displayName, photoURL: photoURL,
    createdAt: createdAt,
    totalPoints: totalPoints ?? this.totalPoints,
    totalTestsTaken: totalTestsTaken ?? this.totalTestsTaken,
    totalQuestionsAttempted: totalQuestionsAttempted ?? this.totalQuestionsAttempted,
    totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    badges: badges ?? this.badges,
    topicWisePerformance: topicWisePerformance ?? this.topicWisePerformance,
    weakTopics: weakTopics ?? this.weakTopics,
    strongTopics: strongTopics ?? this.strongTopics,
    lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    weeklyPoints: weeklyPoints ?? this.weeklyPoints,
    monthlyPoints: monthlyPoints ?? this.monthlyPoints,
    role: role ?? this.role, // NEW
  );
}
