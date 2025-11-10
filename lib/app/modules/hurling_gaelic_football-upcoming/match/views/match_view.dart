// ignore_for_file: avoid_print, deprecated_member_use
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/match/controllers/match_controller.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/match/widgets/custom_header_appbar1.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/match/widgets/custom_match_dialog.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/match/widgets/custome_stat_card.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/match/widgets/match_tab_slider.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/match/widgets/upcoming_match_content.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class MatchView extends GetView<MatchController> {
  const MatchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomHeaderAppBar(
        title: 'Matches',
        subtitle: "Manage your team's match schedule and track performance",
        buttonText: 'Create Match',
        onBackPressed: () => Navigator.pop(context),
        onButtonPressed: () {
          showCreateMatchDialog(context);
        },
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: SizedBox(
                    height: 270, // height can be adjusted based on design
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.4, // width/height ratio of cards
                      children: [
                        CustomeStatCard(
                          title: 'Upcoming',
                          value: '3',
                          icon: Icons.calendar_today_outlined,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.statUpcomingBg,
                              AppColors.statUpcomingBg.withOpacity(0.5),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          iconColor: AppColors.statUpcomingIcon,
                          textColor: AppColors.statUpcomingText,
                        ),
                        CustomeStatCard(
                          title: 'Wins',
                          value: '1',
                          icon: Icons.emoji_events_outlined,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.statWinsBg,
                              AppColors.statWinsBg.withOpacity(0.5),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          iconColor: AppColors.statWinsIcon,
                          textColor: AppColors.statWinsText,
                        ),
                        CustomeStatCard(
                          title: 'Draws',
                          value: '0',
                          icon: Icons.show_chart_outlined,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.statDrawsBg,
                              AppColors.statDrawsBg.withOpacity(0.5),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          iconColor: AppColors.statDrawsIcon,
                          textColor: AppColors.statDrawsText,
                        ),
                        CustomeStatCard(
                          title: 'Win Rate',
                          value: '33%',
                          icon: Icons.bar_chart_rounded,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.statWinRateBg,
                              AppColors.statWinRateBg.withOpacity(0.5),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          iconColor: AppColors.statWinRateIcon,
                          textColor: AppColors.statWinRateText,
                        ),
                      ],
                    ),
                  ),
                ),

                // const SizedBox(height: 10),

                //MatchSliderTabBar,
                const MatchTabSlider(),

                const SizedBox(height: 10),

                Obx(() {
                  if (controller.selectedTab.value == MatchTab.upcoming) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      child: Column(
                        children: [
                          SizedBox(height: 5),

                          UpcomingMatchContent(),

                          SizedBox(height: 15),
                        ],
                      ),
                    );
                  } else if (controller.selectedTab.value ==
                      MatchTab.completed) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: [
                          Text(
                            'List of Completed Matches will be displayed here.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          // You can later replace this with your actual completed matches list
                        ],
                      ),
                    );
                  } else {
                    return const SizedBox.shrink(); // fallback (shouldn't happen)
                  }
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Function to show the Create Match Dialog
void showCreateMatchDialog(BuildContext context) {
  final opponentController = TextEditingController();
  final venueController = TextEditingController();
  final notesController = TextEditingController();
  final dateController = TextEditingController();
  String? matchType;
  DateTime? dateTime;

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) {
        return CustomMatchDialog(
          opponentController: opponentController,
          venueController: venueController,
          notesController: notesController,
          dateController: dateController,
          selectedMatchType: matchType,
          onMatchTypeChanged: (val) {
            setState(() {
              matchType = val;
            });
          },
          selectedDate: dateTime,
          onDatePick: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (picked != null) {
              setState(() {
                dateTime = picked;
                dateController.text =
                    "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
              });
            }
          },
          onCancel: () => Navigator.pop(context),
          onCreate: () {
            print('Opponent: ${opponentController.text}');
            print('Match Type: $matchType');
            print('Date: ${dateController.text}');
            print('Venue: ${venueController.text}');
            print('Notes: ${notesController.text}');
            Navigator.pop(context);
          },
        );
      },
    ),
  );
}
