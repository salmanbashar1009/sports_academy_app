import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/home_view.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/player_view.dart';
import 'package:bikelog_strive_app/app/modules/home/parent/views/parent_view.dart';
import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/notice_board_modules_view.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/profile_view.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/views/match_view.dart';
import 'package:bikelog_strive_app/app/modules/team_management_dashboard/views/widgets/custom_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../analytics/views/analytics_view.dart';
import '../../calender/calender/views/calender_view.dart';
import '../../team/team_player_&_profile/modules/views/team_modules_view.dart';
import '../controllers/team_management_dashboard_controller.dart';

class TeamManagementDashboardView
    extends GetView<TeamManagementDashboardController> {
  TeamManagementDashboardView({super.key});

  // Player pages
  final playerPages = [const PlayerView(), CalenderView(), ProfileView()];

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final userRole = storage.userRole.toLowerCase();

    debugPrint('═══════════════════════════════════════════════');
    debugPrint('🎯 TeamManagementDashboard Build Started');
    debugPrint('📋 UserRole from storage: "$userRole"');
    debugPrint('📏 UserRole length: ${userRole.length}');
    debugPrint('🔍 UserRole bytes: ${userRole.codeUnits}');
    debugPrint(
      '✅ Is player or parent? ${userRole == 'player' || userRole == 'parent'}',
    );
    debugPrint('═══════════════════════════════════════════════');

    // Build pages list based on user role
    final List<Widget> pages;

    if (userRole == 'player') {
      debugPrint(
        '🎮 Building PLAYER pages: [PlayerView, Calendar, MatchView, NoticeBoard, Profile]',
      );
      pages = [
        const PlayerView(),
        CalenderView(),
        const MatchView(),
        NoticeBoardModulesView(),
        ProfileView(),
      ];
    } else if (userRole == 'parent') {
      debugPrint(
        '👨‍👩‍👧 Building PARENT pages: [ParentView, Calendar, MatchView, NoticeBoard, Profile]',
      );
      pages = [
        const ParentView(),
        CalenderView(),
        const MatchView(),
        NoticeBoardModulesView(),
        ProfileView(),
      ];
    } else if (storage.isStaff) {
      debugPrint(
        '👨‍💼 Building STAFF pages: [Home, Calendar, Sports, Analytics, Profile]',
      );
      pages = [
        HomeView(),
        CalenderView(),
        TeamModulesView(),
        AnalyticsView(),
        ProfileView(),
      ];
    } else {
      // Fallback for any other roles
      pages = [const PlayerView(), CalenderView(), ProfileView()];
    }

    debugPrint('📦 Total pages: ${pages.length}');

    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Stack(
        children: [
          Obx(() {
            final currentIndex = controller.selectedIndex.value;
            debugPrint(
              '🎬 Rendering page at index: $currentIndex (${pages.length} total)',
            );
            debugPrint('📺 Page type: ${pages[currentIndex].runtimeType}');
            return pages[currentIndex];
          }),
          Positioned(
            left: 0,
            right: 0,
            bottom: 10.h,
            child: CustomBottomNavBar(
              controller: controller,
              userRole: userRole,
              pageCount: pages.length,
            ),
          ),
        ],
      ),
    );
  }
}
