
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/pending_approval_tile.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/pending_member_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../../../team/team_player_&_profile/modules/controllers/team_modules_controller.dart';

class PendingApprovalsPendingSection extends StatelessWidget {
   PendingApprovalsPendingSection({super.key,} );

  final TeamModulesController teamController = Get.put(TeamModulesController());


  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: AppColors.primaryColor,
      child: Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Column(
          children: [
            // Using same header for UI consistency
            Padding(
               padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Text(
                     "Pending Approvals",
                     style: Theme.of(context).textTheme.titleMedium?.copyWith(
                       fontWeight: FontWeight.w600,
                     ),
                   ),
                   // Optional: Add "See All" or similar if needed, keeping simple for now
                 ],
               ),
            ),
            SizedBox(height: 8.h),
            Obx(() {
              
              if (teamController.isLoading.value) {
                 return const Padding(
                   padding: EdgeInsets.all(20.0),
                   child: Center(child: CircularProgressIndicator(color: Colors.black)),
                 );
              }

              final approvals = teamController.pendingMembers;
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
                itemCount: approvals.length,
                itemBuilder: (context, index) {
                  final member = approvals[index];

                  return PendingMemberTile(
                    member: member,
                    onApprove: () {
                      debugPrint("Approve clicked for ${member.firstName}");
                      teamController.updateMemberAction(member.id, "approve", member.role);
                    },
                    onReject: () {
                      debugPrint("Reject clicked for ${member.firstName}");
                      teamController.updateMemberAction(member.id, "reject", member.role);
                    },
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

