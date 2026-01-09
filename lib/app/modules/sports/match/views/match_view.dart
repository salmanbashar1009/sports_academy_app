// ignore_for_file: avoid_print, deprecated_member_use
import 'package:bikelog_strive_app/app/modules/sports/match/widgets/completed_match_content.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/match_controller.dart';
import '../widgets/custom_header_appbar1.dart';
import '../widgets/custom_match_dialog.dart';
import '../widgets/custome_stat_card.dart';
import '../widgets/match_tab_slider.dart';
import '../widgets/upcoming_match_content.dart';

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
                    height: 270,
                    child: Obx(
                      () => GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.4,
                            ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.matchStats.length,
                        itemBuilder: (context, index) {
                          final stat = controller.matchStats[index];
                          return CustomeStatCard(
                            title: stat['title'] as String,
                            value: stat['value'] as String,
                            icon: stat['icon'] as IconData,
                            gradient: stat['gradient'] as LinearGradient,
                            iconColor: stat['iconColor'] as Color,
                            textColor: stat['textColor'] as Color,
                          );
                        },
                      ),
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
                          SizedBox(height: 5),

                          CompletedMatchContent(),

                          SizedBox(height: 15),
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
  final matchController = Get.find<MatchController>();
  final opponentController = TextEditingController();
  final venueController = TextEditingController();
  final notesController = TextEditingController();
  final dateController = TextEditingController();
  final timeController = TextEditingController();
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

              // Show time picker after date is selected
              if (context.mounted) {
                final pickedTime = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (pickedTime != null) {
                  setState(() {
                    dateTime = DateTime(
                      dateTime!.year,
                      dateTime!.month,
                      dateTime!.day,
                      pickedTime.hour,
                      pickedTime.minute,
                    );
                    timeController.text =
                        "${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}";
                  });
                }
              }
            }
          },
          onCancel: () => Navigator.pop(context),
          onCreate: () async {
            // Validate inputs
            if (opponentController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please enter opponent team name'),
                ),
              );
              return;
            }

            if (venueController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter venue location')),
              );
              return;
            }

            if (notesController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter match notes')),
              );
              return;
            }

            if (dateTime == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please select match date and time'),
                ),
              );
              return;
            }

            if (matchType == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please select match type')),
              );
              return;
            }

            // Call API to create match
            await matchController.createMatch(
              opponentTeamName: opponentController.text.trim(),
              competition: matchType!,
              locationName: venueController.text.trim(),
              note: notesController.text.trim(),
              dateTime: dateTime!,
            );

            // Close dialog after successful creation
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
        );
      },
    ),
  );
}
