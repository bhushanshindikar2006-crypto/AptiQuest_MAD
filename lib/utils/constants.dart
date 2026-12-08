class AppConstants {
  // App Info
  static const String appName = 'AptiQuest';
  static const String appVersion = '1.0.0';

  // Shared Preferences Keys
  static const String prefUserLoggedIn = 'isLoggedIn';
  static const String prefOnboardingCompleted = 'onboardingCompleted';
  static const String prefUserId = 'userId';
  static const String prefDarkMode = 'darkMode';

  // Firebase Collections
  static const String collectionUsers = 'users';
  static const String collectionQuestions = 'questions';
  static const String collectionTests = 'tests';
  static const String collectionResults = 'results';
  static const String collectionBadges = 'badges';
  static const String collectionLeaderboard = 'leaderboard';

  // Onboarding Screens Data
  static const List<Map<String, String>> onboardingData = [
    {
      'title': 'Master Aptitude Skills',
      'description': 'Comprehensive preparation for placements, campus drives, and competitive exams',
      'emoji': '🎯',
    },
    {
      'title': 'Practice & Compete',
      'description': 'Challenge AI in real-time battles and climb the leaderboard',
      'emoji': '⚔️',
    },
    {
      'title': 'Track Your Progress',
      'description': 'Personalized analytics to identify strengths and weaknesses',
      'emoji': '📊',
    },
  ];

  // Topics
  static const List<Map<String, String>> topics = [
    {'name': 'Quantitative Aptitude', 'icon': '📊', 'color': '#FF6B6B'},
    {'name': 'Logical Reasoning', 'icon': '🧩', 'color': '#4ECDC4'},
    {'name': 'Verbal Ability', 'icon': '📝', 'color': '#45B7D1'},
    {'name': 'Data Interpretation', 'icon': '📈', 'color': '#96CEB4'},
  ];

  // Difficulty Levels
  static const List<String> difficultyLevels = ['Easy', 'Medium', 'Hard'];
}