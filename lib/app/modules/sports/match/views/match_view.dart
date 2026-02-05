// ignore_for_file: avoid_print, deprecated_member_use
import 'package:bikelog_strive_app/app/modules/sports/match/widgets/completed_match_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../controllers/match_controller.dart';
import '../widgets/custom_header_appbar1.dart';
import '../widgets/custom_match_dialog.dart';
import '../widgets/custome_stat_card.dart';
import '../widgets/tab_view_matches.dart';
import '../widgets/upcoming_match_content.dart';

class MatchView extends GetView<MatchController> {
  const MatchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          CustomHeaderAppBar(
            title: 'Matches',
            subtitle: "Manage your team's match schedule and track performance",
            buttonText: 'Create',
            onBackPressed: () => Get.back(),
            onButtonPressed: () => showCreateMatchDialog(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Obx(
                      () => Skeletonizer(
                    enabled: controller.isLoading.value,
                    justifyMultiLineText: true,
                    effect: const ShimmerEffect(
                      baseColor: Color(0xFFEEEEEE),
                      highlightColor: Color(0xFFFAFAFA),
                      duration: Duration(seconds: 1),
                    ),
                    ignorePointers: true,
                    child: Column(
                      children: [
                        16.verticalSpace,
                        const StatsGrid(),
                        const SizedBox(height: 16),
                        // Match view screen: show all matches, no "View all" button
                        const TabViewMatches(showViewAll: false),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}



// ──────────────────────────────────────────────
// New separate widget: Stats Grid
// ──────────────────────────────────────────────
class StatsGrid extends GetView<MatchController> {
  const StatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GridView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.w,
          mainAxisSpacing: 16.h,
          childAspectRatio: 1.4,
        ),
        itemCount: controller.matchStats.length,
        itemBuilder: (context, index) {
          final stat = controller.matchStats[index];
          return CustomStatCard(
            title: stat['title'] as String,
            value: stat['value'] as String,
            icon: stat['icon'] as IconData,
            gradient: stat['gradient'] as LinearGradient,
            iconColor: stat['iconColor'] as Color,
            textColor: stat['textColor'] as Color,
          );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────
// New separate widget: Tab Content -
// ──────────────────────────────────────────────
class TabContent extends GetView<MatchController> {

  final bool showViewAll;
  const TabContent({super.key, required this.showViewAll});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      switch (controller.selectedTab.value) {
        case MatchTab.upcoming:
          return  Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Column(
              children: [
                const SizedBox(height: 5),
                UpcomingMatchContent(
                  showViewAll: showViewAll
                ),
              ],
            ),
          );

        case MatchTab.completed:
          return  Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Column(
              children: [
                const SizedBox(height: 5),
                CompletedMatchContent(
                  showViewAll:showViewAll,
                ),
              ],
            ),
          );

      }
    });
  }
}

void showCreateMatchDialog(BuildContext context) {
  final matchController = Get.find<MatchController>();

  final opponentController = TextEditingController();
  final venueController = TextEditingController();
  final notesController = TextEditingController();
  final dateController = TextEditingController();

  String? selectedMatchType;
  DateTime? selectedDateTime;

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) {
        return CustomMatchDialog(
          opponentController: opponentController,
          venueController: venueController,
          notesController: notesController,
          dateController: dateController,
          selectedMatchType: selectedMatchType,
          onMatchTypeChanged: (value) => setState(() => selectedMatchType = value),
          selectedDate: selectedDateTime,
          onDatePick: () => _pickDateAndTime(
            context: context,
            setState: setState,
            dateController: dateController,
            selectedDateTime: selectedDateTime,
            onDateTimeSelected: (dateTime) {
              selectedDateTime = dateTime;
              dateController.text =
              "${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}";
            },
          ),
          onCancel: () => Navigator.pop(context),
          onCreate: () async {
            if (!_validateInputs(
              context,
              opponentController.text,
              venueController.text,
              notesController.text,
              selectedDateTime,
              selectedMatchType,
            )) {
              return;
            }

            await matchController.createMatch(
              opponentTeamName: opponentController.text.trim(),
              competition: selectedMatchType!,
              locationName: venueController.text.trim(),
              note: notesController.text.trim(),
              dateTime: selectedDateTime!,
            );

            if (context.mounted) Navigator.pop(context);
          },
        );
      },
    ),
  );
}

Future<void> _pickDateAndTime({
  required BuildContext context,
  required StateSetter setState,
  required TextEditingController dateController,
  required DateTime? selectedDateTime,
  required void Function(DateTime) onDateTimeSelected,
}) async {
  final pickedDate = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
  );

  if (pickedDate == null || !context.mounted) return;

  final pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
  );

  if (pickedTime == null || !context.mounted) return;

  final combinedDateTime = DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    pickedTime.hour,
    pickedTime.minute,
  );

  setState(() {
    onDateTimeSelected(combinedDateTime);
  });
}

bool _validateInputs(
    BuildContext context,
    String opponent,
    String venue,
    String notes,
    DateTime? dateTime,
    String? matchType,
    ) {
  if (opponent.trim().isEmpty) {
    _showSnackBar(context, 'Please enter opponent team name');
    return false;
  }
  if (venue.trim().isEmpty) {
    _showSnackBar(context, 'Please enter venue location');
    return false;
  }
  if (notes.trim().isEmpty) {
    _showSnackBar(context, 'Please enter match notes');
    return false;
  }
  if (dateTime == null) {
    _showSnackBar(context, 'Please select match date and time');
    return false;
  }
  if (matchType == null) {
    _showSnackBar(context, 'Please select match type');
    return false;
  }
  return true;
}

void _showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
