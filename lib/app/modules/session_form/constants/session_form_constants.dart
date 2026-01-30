/// Constants for Session Form module
class SessionFormConstants {
  /// Session Types
  static const List<String> sessionTypes = [
    'Training',
    'Match',
    'Recovery',
    'GYM',
  ];

  /// Gym Categories
  static const List<String> gymCategories = [
    'Select Type',
    'Gym – Upper Body',
    'Gym – Lower Body',
    'Gym – Full Body',
    'Yoga',
    'Stretching',
    'Running',
    'Cardio',
    'Hydrox',
    'Crossfit',
    'Others',
  ];

  /// Intensity Levels
  static const List<String> intensityLevels = [
    'Selected Intensity (optional)',
    'Light',
    'Medium',
    'Hard',
  ];

  /// Team Members
  static const List<String> teamMembers = [
    'Admin',
    'Coach',
    'Strength & Conditioning coach',
  ];

  /// Competitions
  static const List<String> competitions = [
    'League',
    'Challenge game',
    'Championship',
    'Cup',
  ];

  /// Exercises
  static const List<String> exercises = [
    'Squat',
    'Bench Press',
    'Deadlift',
    'Sumo Squat',
    'Push-ups',
  ];

  /// Competition Mapping
  static const Map<String, String> competitionMap = {
    'League': 'league',
    'Challenge game': 'challengeGame',
    'Championship': 'championship',
    'Cup': 'cup',
  };

  /// Validation
  static const int minNoteLength = 10;
  static const int minLocationLength = 6;

  /// Location Defaults
  static const double defaultLat = 20.0;
  static const double defaultLng = 11.0;

  /// Default Intensity
  static const String defaultIntensity = 'light';

  /// Default Sport
  static const String defaultSport = 'soccer';
}
