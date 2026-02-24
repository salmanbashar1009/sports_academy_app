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
                value: data != null
                    ? '${data.matchAverage.toStringAsFixed(0)}%'
                    : '--%',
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
                value: data != null
                    ? '${data.trainingAverage.toStringAsFixed(0)}%'
                    : '--%',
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
                value: data != null
                    ? '${data.overallAverage.toStringAsFixed(0)}%'
                    : '--%',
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
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
        );
      case 'Training':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3E5F5), Color(0xFFE1BEE7)],
        );
      case 'Overall':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
        );
      default:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.grey[100]!, Colors.grey[300]!],
        );
    }
  }

  Color _getTextColor(String title) {
    switch (title) {
      case 'Matches':
        return Color(0xFF00695C);
      case 'Training':
        return Color(0xFF6A1B9A);
      case 'Overall':
        return Color(0xFFEF6C00);
      default:
        return Colors.black87;
    }
  }

  Color _getValueAndIconColor(String title) {
    return _getTextColor(title);
  }
}
