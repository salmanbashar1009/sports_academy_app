import 'package:get/get.dart';
import '../../../../data/models/archive_season/match_model.dart';
import '../../../../data/models/archive_season/player_profile_model.dart';
import '../../../../data/models/archive_season/training_session_model.dart';
import '../../../../data/models/archive_season/season_stats_model.dart';

class ArchiveSeasonController extends GetxController {
  // Observable variables
  var selectedSeason = '2025 (Archived)'.obs;
  var isLoading = false.obs;

  // Season overview data
  var trainingsCompleted = 68.obs;
  var matchesCompleted = 22.obs;
  var totalPlayers = 32.obs;
  var averageAttendance = 84.obs;
  var seasonDuration = 'Jan – Sept 2025'.obs;

  // Lists for different data types
  var matches = <Match>[].obs;
  var playerProfiles = <PlayerProfile>[].obs;
  var trainingSessions = <TrainingSession>[].obs;
  var seasonStats = Rx<SeasonStats?>(null);

  final count = 0.obs;


  @override
  void onInit() {
    super.onInit();
    loadArchiveData();
  }

  // Load all archive data
  void loadArchiveData() {
    isLoading.value = true;

    loadMatches();
    loadPlayerProfiles();
    loadTrainingSessions();
    loadSeasonStats();

    isLoading.value = false;
  }

  // Load matches data
  void loadMatches() {
    matches.value = [
      Match(
        homeTeam: 'Strive FC',
        awayTeam: 'Red Lions',
        date: 'May 14',
        location: 'Central Stadium',
        result: 'Win',
        isWin: true,
        score: '(3-1)',
      ),
      Match(
        homeTeam: 'Strive FC',
        awayTeam: 'Blue Hawks',
        date: 'May 8',
        location: 'City Arena',
        result: 'Loss',
        isWin: false,
        score: '(0-2)',
      ),
      Match(
        homeTeam: 'Strive FC',
        awayTeam: 'Thunder United',
        date: 'May 21',
        location: 'Central Stadium',
        result: 'Win',
        isWin: true,
        score: '(2-1)',
      ),
      Match(
        homeTeam: 'Strive FC',
        awayTeam: 'Green Eagles',
        date: 'June 5',
        location: 'City Arena',
        result: 'Loss',
        isWin: false,
        score: '(1-3)',
      ),
    ];
  }

  // Load player profiles data
  void loadPlayerProfiles() {
    playerProfiles.value = [
      PlayerProfile(
        name: 'James Carter',
        position: 'Forward',
        attendance: '92%',
        stats: 'Goals: 14',
      ),
      PlayerProfile(
        name: 'Michael Lee',
        position: 'Goalkeeper',
        attendance: '88%',
        stats: 'Saves: 42',
      ),
      PlayerProfile(
        name: 'David Wilson',
        position: 'Midfielder',
        attendance: '90%',
        stats: 'Assists: 18',
      ),
      PlayerProfile(
        name: 'Robert Brown',
        position: 'Defender',
        attendance: '85%',
        stats: 'Tackles: 56',
      ),
      PlayerProfile(
        name: 'Thomas Anderson',
        position: 'Forward',
        attendance: '87%',
        stats: 'Goals: 12',
      ),
    ];
  }

  // Load training sessions data
  void loadTrainingSessions() {
    trainingSessions.value = [
      TrainingSession(
        title: 'Training Session #1',
        date: 'April 8',
        time: '6:00 PM',
        players: 21,
        location: 'Greenfield Park',
        completed: true,
      ),
      TrainingSession(
        title: 'Training Session #2',
        date: 'April 15',
        time: '6:00 PM',
        players: 18,
        location: 'Riverside Stadium',
        completed: true,
      ),
      TrainingSession(
        title: 'Training Session #3',
        date: 'April 22',
        time: '6:00 PM',
        players: 22,
        location: 'Greenfield Park',
        completed: true,
      ),
      TrainingSession(
        title: 'Training Session #4',
        date: 'April 29',
        time: '6:00 PM',
        players: 18,
        location: 'Riverside Stadium',
        completed: true,
      ),
    ];
  }

  // Load season statistics
  void loadSeasonStats() {
    seasonStats.value = SeasonStats(
      avgTrainingAttendance: 89,
      avgMatchAttendance: 84,
      topPerformer: 'James Carter',
      totalMatches: 22,
      totalTrainings: 68,
      performanceTrend: 'Team improved by 17% since previous season.',
    );
  }

  // Change selected season
  void changeSeason(String season) {
    selectedSeason.value = season;
    // Reload data based on selected season
    loadArchiveData();
  }

  // Archive season action
  Future<void> archiveSeason() async {
    isLoading.value = true;

    // Simulate API call
    await Future.delayed(Duration(seconds: 1));

    // Archive logic here

    isLoading.value = false;
  }

  // Restore season action
  Future<void> restoreSeason() async {
    isLoading.value = true;

    // Simulate API call
    await Future.delayed(Duration(seconds: 1));

    // Restore logic here

    isLoading.value = false;
  }

  // Get season overview summary
  Map<String, dynamic> getSeasonOverview() {
    return {
      'trainingsCompleted': trainingsCompleted.value,
      'matchesCompleted': matchesCompleted.value,
      'totalPlayers': totalPlayers.value,
      'averageAttendance': averageAttendance.value,
      'seasonDuration': seasonDuration.value,
    };
  }
}