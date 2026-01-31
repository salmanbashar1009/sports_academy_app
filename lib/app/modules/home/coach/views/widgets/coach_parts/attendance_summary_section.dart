import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../core/constants/app_icons.dart';
import '../../../controllers/home_controller.dart';
import '../../attendance_details_view.dart';

class AttendanceSummaryWidget extends StatelessWidget {
  const AttendanceSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Obx(() {
      if (controller.isAttendanceLoading.value) {
        return _buildLoadingState(context);
      }

      final data = controller.attendanceData.value;
      
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          spacing: 15.w,
          children: [
            Expanded(
              child: Utils.statCard(
                context: context,
                title: 'Matches',
                value: data != null ? '${data.matchAverage.toStringAsFixed(0)}%' : '--%',
                imagePath: AppIcons.rebelsIcon,
                gradient: _getGradientColor('Matches'),
                textColor: _getTextColor('Matches'),
                valueAndIconColor: _getValueAndIconColor('Matches'),
                isViewButtonVisible: true,
                onTap: () {
                  Get.to(() => const AttendanceDetailsView(type: 'match'));
                },
              ),
            ),
            Expanded(
              child: Utils.statCard(
                title: 'Training',
                value: data != null ? '${data.trainingAverage.toStringAsFixed(0)}%' : '--%',
                imagePath: AppIcons.trainingIcon,
                context: context,
                gradient: _getGradientColor("Training"),
                textColor: _getTextColor("Training"),
                valueAndIconColor: _getValueAndIconColor("Training"),
                isViewButtonVisible: true,
                onTap: () {
                  Get.to(() => const AttendanceDetailsView(type: 'training'));
                },
              ),
            ),
            Expanded(
              child: Utils.statCard(
                title: 'Overall',
                value: data != null ? '${data.overallAverage.toStringAsFixed(0)}%' : '--%',
                imagePath: AppIcons.personal,
                context: context,
                gradient: _getGradientColor('Overall'),
                textColor: _getTextColor('Overall'),
                valueAndIconColor: _getValueAndIconColor('Overall'),
                isViewButtonVisible: true,
                onTap: () {
                  Get.to(() => const AttendanceDetailsView(type: 'overall'));
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildLoadingState(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        spacing: 15.w,
        children: List.generate(3, (index) {
          return Expanded(
            child: Container(
              height: 120.h,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          );
        }),
      ),
    );
  }

  LinearGradient _getGradientColor(String title) {
    switch (title) {
      case 'Matches':
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD4EDDA), Color(0xFFEDF7EF)],
        );
      case 'Training':
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5D4ED), Color(0xFFF5EEFA)],
        );
      case 'Overall':
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE5D9), Color(0xFFFFF5F0)],
        );
      default:
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5D4ED), Color(0xFFF5EEFA)],
        );
    }
  }

  Color _getTextColor(String title) {
    switch (title) {
      case 'Matches':
        return Color(0xFF2D5016).withAlpha(179);
      case 'Training':
        return Color(0xFF79573F).withAlpha(179);
      case 'Overall':
        return Color(0xFF6B4423).withAlpha(179);
      default:
        return Color(0xFF79573F).withAlpha(179);
    }
  }

  Color _getValueAndIconColor(String title) {
    switch (title) {
      case 'Matches':
        return Color(0xFF2D5016);
      case 'Training':
        return Color(0xFF79573F);
      case 'Overall':
        return Color(0xFF6B4423);
      default:
        return Color(0xFF79573F);
    }
  }
}
