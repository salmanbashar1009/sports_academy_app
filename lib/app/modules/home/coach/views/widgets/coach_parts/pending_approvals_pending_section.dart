
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/pending_approval_tile.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/pending_approvals_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../controllers/home_controller.dart';

class PendingApprovalsPendingSection extends StatelessWidget {
   PendingApprovalsPendingSection({super.key,} );

  final controller = Get.put(HomeController());


  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: AppColors.primaryColor,
      child: Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Column(
          children: [
            PendingApprovalsHeader(controller: controller),
            SizedBox(height: 8.h),
            Obx(() {
              final approvals = controller.approvals;
              if (approvals.isEmpty) {
                return Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    'No pending approvals',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.approvals.length,
                itemBuilder: (context, index) {
                  final approval = controller.approvals[index];

                  return PendingApprovalTile(controller: controller, approval: approval,index: index,);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

