class Urls {
  /// Base URL for API requests
  /// Supports environment variable override via --dart-define=API_BASE_URL=<url>
  /// For development: http://76.13.22.47:5000/api/v1
  /// For production: Set via environment variable
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://76.13.22.47:5100/api/v1',
  );

  /// user urls
  static const String createAccount = '$baseUrl/user';
  static const String userLogin = '/auth/login';
  static String deleteAccount(String? userId) => '/user/$userId';

  /// auth urls
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';

  /// team and sessions urls
  static String getUserById(String? userId) => '/user/$userId';
  static String getMatchById(String? matchId) =>
      '$baseUrl/matchSession/$matchId';
  static String editProfile(String? userId) => '$baseUrl/user/$userId';
  static String setupLineUp(String? matchId) =>
      '/matchSession/$matchId/line-up';
  static String clearLineUp(String? matchId) =>
      '/matchSession/$matchId/line-up';

  static String updateMatchByID(String? matchId) =>
      '/matchSession/$matchId'; // publish instructions
  static String getTeamMembers(String? teamId) => '/team/$teamId';
  static String updateTeam(String? teamId) => '/team/$teamId';
  static String inviteMember(String? teamId) => '/team/$teamId/invite';
  static String getTeamMatchAnalysis(String teamId) =>
      '/matchSession/team/$teamId/teamMatchAnalysis';

  // Calendar API
  static String getTeamCalendar(String? teamId) =>
      '$baseUrl/calender/team/$teamId';
  static const String calendarSessions = '$baseUrl/calendar/sessions';

  // Notifications API
  static const String notifications = '$baseUrl/notifications';
  static const String markNotificationsRead =
      '$baseUrl/notifications/marked-as-read';

  // Sessions API
  static String getTeamSessions(String? teamId) => '/sessions/team/$teamId';
  static String getAllSessions(String? teamId) => '/allSessions/$teamId';
  static String getTeamMatchSessions(String? teamId) =>
      '/matchSession/team/$teamId';
  static String deleteSession(String? sessionId) => '/sessions/$sessionId';
  static String submitPlayerResponse(String? sessionId) =>
      '/sessions/$sessionId/playerResponse';
  static String submitMatchPlayerResponse(String? matchId) =>
      '/matchSession/$matchId/playerResponse';
  static String deleteMatchSession(String? matchId) => '/matchSession/$matchId';
  static String updateAttendance(String? sessionId, String? attendanceId) =>
      '/sessions/attendance/$sessionId/$attendanceId';

  static String getUpcommingCompletedSessions(
    String? teamId,
    String? payerId,
  ) => '/sessions/team/$teamId/player/$payerId';

  static String getChildren() => '/user/my-children';
  static String createChild() => '/user/add-child';
  static String updateChild(String? childId) => '/user/child/$childId';
  static String deleteChild(String? childId) => '/user/child/$childId';

  //get parent upcomming matches
  static String getUpcomingMatches(String? parentId) =>
      '/matchSession/children/$parentId';
  static String getUpcomingCompletedSessions(String? parentId) =>
      '/sessions/children/$parentId';
}
