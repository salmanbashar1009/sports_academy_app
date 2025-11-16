import 'package:bikelog_strive_app/app/modules/team/trainig_log/modules/views/widgets/card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';
import '../../../team_player_&_profile/modules/views/fitness_test_history.dart';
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
                      iconWidget: Image.asset(
                        'assets/icons/beepTest.png',
                        width: 32,
                        height: 32,
                      ),
                      iconBackground: const Color(0xFFFFDECC),
                      title: 'Beep Test',
                      date: 'May 2026',
                      time: 'Score: 12.8 (+2.3%)',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      onTap: () {
                        // Handle tap
                      },
                    ),
                    SizedBox(height: 16),
                    FitnessTestCarda(
                      iconWidget: Image.asset(
                        'assets/icons/sprinta.png',
                        width: 32,
                        height: 32,
                      ),
                      iconBackground: const Color(0xFFFFDECC),
                      title: 'Sprint',
                      date: 'April 2026',
                      time: 'Time: 5.1s (-1.2%)',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      onTap: () {
                        // Handle tap
                      },
                    ),
                    SizedBox(height: 16),
                    FitnessTestCarda(
                      iconWidget: Image.asset(
                        'assets/icons/run_icon.png',
                        width: 32,
                        height: 32,
                      ),
                      iconBackground: const Color(0xFFFFDECC),
                      title: 'Endurance',
                      date: 'March 2026',
                      time: 'Score: 48 (+6.5%)',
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