import 'package:bikelog_strive_app/app/modules/team/match_log_details/modules/views/widgets/custom_card.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../../match_log_details/modules/views/match_log_details_modules_view.dart';
import '../../../trainig_log/modules/views/widgets/card.dart';
import '../controllers/match_log_modules_controller.dart';

class MatchLogModulesView extends GetView<MatchLogModulesController> {
  const MatchLogModulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Match Log',
            textColor: AppColors.primaryColor,
            backgroundColor: AppColors.secondaryColor,
            // iconPath: AppIcons.profileHeaderIcon,
            elevation: 0,
            showBackButton: false,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    FitnessTestCard(
                      iconWidget: Image.asset(
                        'assets/icons/sprinta.png',
                        width: 32,
                        height: 32,
                      ),
                      title: 'Match vs Stapleton',
                      date: 'January 15, 2026',
                      time: '7:00 PM. Riverside Stadium',
                      statusLabel: 'Completed',
                      statusColor: const Color(0xFF4CAF50),
                      iconBackground: const Color(0xFFFFDECC),
                      onTap: () {
                        Get.to(() => MatchLogDetailsModulesView());
                      },
                    ),
                    MatchCardWidget(
                      // iconWidget: Image.asset(
                      //   'assets/icons/sprinta.png',
                      //   width: 32,
                      //   height: 32,
                      // ),
                      // title: 'Match vs Stapleton',
                      // date: 'January 15, 2026',
                      // time: '7:00 PM. Riverside Stadium',
                      // statusLabel: 'Completed',
                      // statusColor: const Color(0xFF4CAF50),
                      // iconBackground: const Color(0xFFFFDECC),
                      // onTap: () {
                      //   Get.to(() => MatchLogDetailsModulesView());
                      // },
                    ),

                    // FitnessTestCarda(
                    //   iconWidget: Image.asset(
                    //     'assets/icons/sprinta.png',
                    //     width: 32,
                    //     height: 32,
                    //   ),
                    //   title: 'Match vs Stapleton',
                    //   date: 'January 15, 2026',
                    //   time: '7:00 PM. Riverside Stadium',
                    //   statusLabel: 'Missed',
                    //   statusColor: const Color(0xFFFF0000),
                    //   onTap: () {
                    //     Get.to(() => MatchLogDetailsModulesView());
                    //   },
                    // ),
                    // FitnessTestCarda(
                    //   iconWidget: Image.asset(
                    //     'assets/icons/sprinta.png',
                    //     width: 32,
                    //     height: 32,
                    //   ),
                    //   title: 'Match vs Stapleton',
                    //   date: 'January 15, 2026',
                    //   time: '7:00 PM. Riverside Stadium',
                    //   statusLabel: 'Completed',
                    //   statusColor: const Color(0xFF4CAF50),
                    //   onTap: () {
                    //     Get.to(() => MatchLogDetailsModulesView());
                    //   },
                    // ),
                    // FitnessTestCarda(
                    //   iconWidget: Image.asset(
                    //     'assets/icons/sprinta.png',
                    //     width: 32,
                    //     height: 32,
                    //   ),
                    //   title: 'Match vs Stapleton',
                    //   date: 'January 15, 2026',
                    //   time: '7:00 PM. Riverside Stadium',
                    //   statusLabel: 'Missed',
                    //   statusColor: const Color(0xFFFF0000),
                    //   onTap: () {
                    //     Get.to(() => MatchLogDetailsModulesView());
                    //   },
                    // ),
                    // FitnessTestCarda(
                    //   iconWidget: Image.asset(
                    //     'assets/icons/sprinta.png',
                    //     width: 32,
                    //     height: 32,
                    //   ),
                    //   title: 'Match vs Stapleton',
                    //   date: 'January 15, 2026',
                    //   time: '7:00 PM. Riverside Stadium',
                    //   statusLabel: 'Completed',
                    //   statusColor: const Color(0xFF4CAF50),
                    //   onTap: () {
                    //     print('Beep Test');
                    //   },
                    // ),
                    // FitnessTestCarda(
                    //   iconWidget: Image.asset(
                    //     'assets/icons/sprinta.png',
                    //     width: 32,
                    //     height: 32,
                    //   ),
                    //   title: 'Match vs Stapleton',
                    //   date: 'January 15, 2026',
                    //   time: '7:00 PM. Riverside Stadium',
                    //   statusLabel: 'Missed',
                    //   statusColor: const Color(0xFFFF0000),
                    //   onTap: () {
                    //     print('Beep Test');
                    //   },
                    // ),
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
