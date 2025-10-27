import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/gradient_progress_bar.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/session_card.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/session_card_header.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/stat_card.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/team_roster_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_images.dart';
import '../controllers/home_controller.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 30.h),

          /// stat tiles row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 3.w,
              children: [
                StatCard('Total Sessions', '5', Icons.calendar_today_outlined),
                StatCard('Active Players', '6', Icons.people_outline),
                StatCard('Avg Attendance', '91%', Icons.trending_up),
              ],
            ),
          ),
          SizedBox(height: 30.h),

          /// session block
          Card(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            color: AppColors.primaryColor,
            child: Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: Column(
                children: [
                  SessionCardHeader(),
                  SizedBox(height: 8.h),
                  Obx(
                    () => ListView.builder(
                      shrinkWrap: true,
                      // ✅ makes it take only the space it needs
                      physics: const NeverScrollableScrollPhysics(),
                      // ✅ disable inner scroll
                      itemCount: controller.sessions.length,
                      itemBuilder: (context, index) {
                        final session = controller.sessions[index];
                        return FittedBox(
                          child: SessionCard(
                            session: session,
                            index: index,
                            controller: controller,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 30.h),
          Card(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            color: AppColors.primaryColor,
            child: Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: Column(
                children: [
                  TeamRosterHeader(controller: controller),
                  SizedBox(height: 8.h),
                  Obx(
                    () => ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.players.length,
                      itemBuilder: (context, index) {
                        final player = controller.players[index];

                        return Container(
                          margin: EdgeInsets.only(
                            left: 10.w,
                            right: 10.w,
                            bottom: 15.h,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.circular(16.r),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF2F7FA6).withAlpha(13),
                                Color(0xFF2F7FA6).withAlpha(52),
                              ],
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 12.w,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    height: 40.h,
                                    width: 40.h,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.primaryColor,
                                        width: 2.w,
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(25),
                                          spreadRadius: 0.5,
                                          blurRadius: 3,
                                          offset: Offset(1, 2),
                                        ),
                                      ],
                                      image: DecorationImage(
                                        image: AssetImage(
                                          AppImages.onboardingFourth,
                                        ),
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 16.w),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        player.name,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyLarge,
                                      ),
                                      Text(
                                        player.position,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Color(0xFF6A7282),
                                            ),
                                      ),
                                    ],
                                  ),
                                  Spacer(),
                                  Wrap(
                                    spacing: 10.w,
                                    children: [
                                      ImageIcon(
                                        AssetImage(AppIcons.edit),
                                        color: Color(0xFF1447E6),
                                        size: 16.r,
                                      ),
                                      Text('Edit',style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Color(0xFF1447E6),
                                      ),)
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                height: 1.h,
                                width: double.infinity,
                                color: Color(0xFFF3F4F6),
                              ),
                              Row(
                                children: [
                                  Text('Attendance',style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Color(0xFF4A5565)
                                  ),),
                                  Spacer(),
                                  Text('${player.attendance}%',style: Theme.of(context).textTheme.bodyMedium),
                                ],
                              ),
                              GradientProgressBar(controller: controller, index: index)


                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
