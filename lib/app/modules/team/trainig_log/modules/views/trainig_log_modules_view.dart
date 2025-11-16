import 'package:bikelog_strive_app/app/modules/team/trainig_log/modules/views/widgets/card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';
import '../../../team_player_&_profile/modules/views/fitness_test_history.dart';
import '../../../training_details/modules/views/training_details_modules_view.dart';
import '../controllers/trainig_log_modules_controller.dart';

class TrainigLogModulesView extends GetView<TrainigLogModulesController> {
  const TrainigLogModulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Training Log',
            textColor: AppColors.secondaryColor,
            backgroundColor: AppColors.primaryColor,
            iconPath: AppIcons.profileHeaderIcon,
            elevation: 0,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    FitnessTestCarda(
                      profileImage: 'assets/icons/beepTest.png',
                      title: 'Training',
                      date: 'January 15, 2026',
                      time: '7:00 PM',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      onTap: () {
                        Get.to(() => TrainingDetailsModulesView());

                      },
                    ),
                    FitnessTestCarda(
                      profileImage: 'assets/icons/beepTest.png',
                      title: 'Training',
                      date: 'January 15, 2026',
                      time: '7:00 PM',
                      statusLabel: 'Missed',
                      statusColor: const Color(0xFFFF0000),
                      onTap: () {
                        print('Beep Test');
                      },
                    ),
                    FitnessTestCarda(
                      profileImage: 'assets/icons/beepTest.png',
                      title: 'Training',
                      date: 'January 15, 2026',
                      time: '7:00 PM',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      onTap: () {
                        print('Beep Test');
                      },
                    ),
                    FitnessTestCarda(
                      profileImage: 'assets/icons/beepTest.png',
                      title: 'Training',
                      date: 'January 15, 2026',
                      time: '7:00 PM',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      onTap: () {
                        print('Beep Test');
                      },
                    ),
                    FitnessTestCarda(
                      profileImage: 'assets/icons/beepTest.png',
                      title: 'Training',
                      date: 'January 15, 2026',
                      time: '7:00 PM',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      onTap: () {
                        print('Beep Test');
                      },
                    ),
                    FitnessTestCarda(
                      profileImage: 'assets/icons/sprinta.png',
                      title: 'Training',
                      date: 'January 15, 2026',
                      time: '7:00 PM',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      onTap: () {
                        // Handle tap
                      },
                    ),
                    FitnessTestCarda(
                      profileImage: 'assets/icons/run_icon.png',
                      title: 'Training',
                      date: 'January 15, 2026',
                      time: '7:00 PM',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      onTap: () {
                        // Handle tap
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}