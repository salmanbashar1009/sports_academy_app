import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/shared_widgets/gradint_button.dart';
import 'package:bikelog_strive_app/app/shared_widgets/player_card1.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../widgets/create_add_player_dialog.dart';
import '../../controllers/completed_match_controller.dart';

class CompletedMatchPlayerStats extends StatelessWidget {
  final CompletedMatchController controller = Get.put(
    CompletedMatchController(),
  );

  CompletedMatchPlayerStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          Align(
            alignment: AlignmentGeometry.centerRight,
            child: Material(
              elevation: 3,
              borderRadius: BorderRadius.circular(14.r),
              child: GradientButton(
                buttonText: 'Add Players',
                buttonIcon: Icons.add,
                onButtonPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return PlayerStatsDialog();
                    },
                  );
                },
                gradientStart: AppColors.gradientStart,
                gradientEnd: AppColors.gradientEnd,
              ),
            ),
          ),

          SizedBox(height: 15),

          Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(14.r),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xff2F7FA6).withAlpha(13),
                    Color(0xff2F7FA6).withAlpha(77),
                  ],
                ),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(15.r),
                child: Column(
                  children: [
                    //Drop Down
                    Obx(
                      () => Utils.customDropdownContainer(
                        context: context,
                        title: 'Select Player',
                        hintText: 'Choose A Player',
                        value: controller.selectedPlayer.value,
                        items: controller.sPlayers,
                        onChanged: (value) {
                          controller.selectedPlayer.value = value!;
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SizedBox(height: 10.h),

          //Player Stats Card

          // Example 1: Only 1 stat
          PlayerCard1(
            playerName: 'Jhon Murphy',
            position: 'Half Back',
            profileImagePath: 'assets/images/profile/Playerreq.jpg',
            stat1Label: 'Goals',
            stat1Value: '5',
            stat2Label: 'Foul',
            stat2Value: '1',
            stat3Label: 'Assists',
            stat3Value: '2',
            onViewAllPressed: () {
              // Handle view all action
            },
          ),

          // Example 2: 2 stats
          PlayerCard1(
            playerName: 'Michael Johnson',
            position: 'Center',
            profileImagePath: 'assets/images/profile/Playerreq.jpg',
            stat1Label: 'Points',
            stat1Value: '28',
            stat2Label: 'Rebounds',
            stat2Value: '12',
            onViewAllPressed: () {
              // Handle view all action
            },
          ),

          // Example 3: 3 stats (Maximum)
          PlayerCard1(
            playerName: 'Virat Kohli',
            position: 'Batsman',
            profileImagePath: 'assets/images/profile/Playerreq.jpg',
            stat1Label: 'Runs',
            stat1Value: '145',
            stat2Label: 'Fours',
            stat2Value: '18',
            stat3Label: 'Sixes',
            stat3Value: '2',
            onViewAllPressed: () {
              // Handle view all action
            },
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentGeometry.bottomLeft,
                  child: Text(
                    "Match Notes",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                ),

                Align(
                  alignment: AlignmentGeometry.bottomLeft,
                  child: Text(
                    '''Coaches can record key observations, 
performance highlights, and improvement areas.''',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: Color(0xff717182),
                    ),
                  ),
                ),
              ],
            ),
          ),

          //
        ],
      ),
    );
  }
}
