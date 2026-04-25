class AppConstants {
  // 10.0.2.2 = host machine from Android emulator
  // With adb reverse tcp:8000 tcp:8000, localhost:8000 also works
  static const String baseUrl = 'http://10.0.2.2:8000';

  static const String appName = 'RCLOS';
  static const String appTagline = 'Reality-Centric Learning OS';

  // Impact badge thresholds
  static const Map<String, int> badgeThresholds = {
    'Champion': 200,
    'Innovator': 100,
    'Contributor': 40,
    'Beginner': 0,
  };

  // Domains for problems
  static const List<String> domains = [
    'health',
    'agriculture',
    'education',
    'energy',
    'water',
    'other',
  ];

  // User roles
  static const List<String> roles = ['student', 'rural_user', 'hybrid'];
}
