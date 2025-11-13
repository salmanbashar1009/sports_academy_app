import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/calendar_grid_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/calendar_header_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/event_card_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/legend_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/toggle_button_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/user_card_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/weekday_labels_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/calender_controller.dart';


class CalenderView extends GetView<CalenderController> {
  CalenderView({super.key});
  final CalenderController controller = Get.put(CalenderController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "Team Calendar",
          iconPath: 'assets/icons/calendericon.png',
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Toggle Button
              ToggleButtonWidget(controller: controller),
              const SizedBox(height: 24),

              // Legend
              const LegendWidget(),
              const SizedBox(height: 24),

              // Calendar Header
              CalendarHeaderWidget(controller: controller),
              const SizedBox(height: 16),

              // Weekday Labels
              const WeekdayLabelsWidget(),
              const SizedBox(height: 8),

              // Calendar Grid
              CalendarGridWidget(controller: controller),
              const SizedBox(height: 24),

              // Event Cards
              EventCardWidget(
                icon: Icons.fitness_center,
                color: Color(0xFF4CAF50),
                title: 'Training:',
                time: '6:00 PM - 7:30 PM',
                location: 'Main Field', onTap: () {  },
              ),
              const SizedBox(height: 12),
               EventCardWidget(
                icon: Icons.sports_soccer,
                color: Color(0xFFFFC107),
                title: 'GYM:',
                time: '7:00 AM - 8:30 AM',
                location: 'GYM A', onTap: () {  },
              ),
              const SizedBox(height: 12),
               EventCardWidget(
                icon: Icons.emoji_events,
                color: Color(0xFF2196F3),
                title: 'Match:',
                time: '4:00 PM - 5:30 PM',
                location: 'Main Field', onTap: () {  },
              ),
              const SizedBox(height: 24),

              // User Card
              const UserCardWidget(),
              const SizedBox(height: 130),
            ],
          ),
        ),
      ),
    );
  }
}