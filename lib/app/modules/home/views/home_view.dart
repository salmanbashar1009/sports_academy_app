import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/session_card.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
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
          Obx(
            () => Card(
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              color: AppColors.primaryColor,
              child: Padding(
                padding: EdgeInsets.only(top: 12.h),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '📅  Upcoming Sessions',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textColor,
                                    ),
                              ),
                              Spacer(),
                              TextButton(
                                onPressed: () {},
                                child: Text(
                                  'View all',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'This Week',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF79573F),
                                ),
                          ),
                        ],
                      ),
                    ),
                    ListView.builder(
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
