class Urls {
  // static const String baseUrl = 'https://secludedly-centralistic-sina.ngrok-free.dev/api/v1';
  static const String baseUrl = 'http://76.13.22.47:5000/api/v1';

  // Auth Endpoints
  static const String userLogin = '$baseUrl/auth/login';
  static const String sendOtp = '$baseUrl/auth/send-otp';
  static const String verifyOtp = '$baseUrl/auth/verify-otp';
  static const String resetPassword = '$baseUrl/auth/reset-password';
  static const String signUp = '$baseUrl/auth/signin';

  // User Endpoints
  static const String createAccount = '$baseUrl/user';
  static String getUserById(String? userId) => '$baseUrl/user/$userId';
  static String editProfile(String? userId) => '$baseUrl/user/$userId';

  // Match Session Endpoints
  static String getMatchById(String? matchId) =>
      '$baseUrl/matchSession/$matchId';
  static String updateMatchByID(String? matchId) =>
      '/matchSession/$matchId'; // publish instructions
  static String setupLineUp(String? matchId) => 'matchSession/$matchId/line-up';

  // Session Endpoints
  static const String trainingSession = '$baseUrl/trainingSession';
  static const String gymSession = '$baseUrl/gymSession';
  static const String recoverySession = '$baseUrl/recoverySession';
  static const String matchSession = '$baseUrl/matchSession';

  // Calendar API
  static const String calendarSessions = '$baseUrl/calender/sessions';

  // Analytics Endpoints
  static const String analytics = '$baseUrl/analytics';

  // Team Endpoints
  static const String team = '$baseUrl/team';

  // Notifications API
  static const String notifications = '$baseUrl/notifications';
  static const String markNotificationsRead =
      '$baseUrl/notifications/marked-as-read';
}
