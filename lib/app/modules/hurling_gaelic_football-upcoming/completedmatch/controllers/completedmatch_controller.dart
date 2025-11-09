import 'package:get/get.dart';

enum MatchTab { upcoming, completed }

class CompletedmatchController extends GetxController {
  final Rx<MatchTab> selectedTab = MatchTab.upcoming.obs;

  final RxList<Match> upcomingMatches = <Match>[].obs;
  final RxList<Match> completedMatches = <Match>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUpcomingMatches();
    fetchCompletedMatches();
  }

  void setSelectedTab(MatchTab tab) {
    selectedTab.value = tab;
  }

  void fetchUpcomingMatches() async {
    // Simulate fetching
    await Future.delayed(const Duration(seconds: 1));
    upcomingMatches.assignAll([]);
  }

  void fetchCompletedMatches() async {
    await Future.delayed(const Duration(seconds: 1));
    completedMatches.assignAll([]);
    isLoading.value = false;
  }
}
