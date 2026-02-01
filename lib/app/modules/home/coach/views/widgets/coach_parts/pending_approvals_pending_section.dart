import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/pending_member_tile.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/controllers/player_request_controller.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/views/player_request_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../core/constants/app_colors.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'position_selection_bottom_sheet.dart';

class PendingApprovalsPendingSection extends StatelessWidget {
  PendingApprovalsPendingSection({super.key});

  final PlayerRequestController requestController = Get.put(
    PlayerRequestController(),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        _buildContent(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Pending Approvals",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF101727),
            ),
          ),
          Obx(
            () => requestController.requests.isNotEmpty
                ? GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RequestView()),
                    ),
                    child: Text(
                      'View all',
                      style: TextStyle(
                        color: AppColors.secondaryColor,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Obx(() {
      if (requestController.isLoading.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(color: AppColors.secondaryColor),
          ),
        );
      }

      if (requestController.requests.isEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Column(
              children: [
                Text(
                  'No pending approvals',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                _buildInviteButton(),
              ],
            ),
          ),
        );
      }

      return Column(
        children: [
          ...requestController.requests.take(5).map(
            (request) => PendingMemberTile(
              member: request,
              onApprove: () async {
                requestController.selectedRequest.value = request;
                
                // Roles that need permissions
                final rolesNeedingPermissions = [
                  'coach', 'stat', 'selector', 'kitman', 'strengthcoach'
                ];
                
                if (rolesNeedingPermissions.contains(request.role.toLowerCase())) {
                   requestController.initiateApproval(request);
                   Future.delayed(const Duration(milliseconds: 100), () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => PermissionsBottomSheet(controller: requestController),
                    );
                  });
                } else {
                  // For players/members, check sport and show position selection
                  const storage = FlutterSecureStorage();
                  String? sport = await storage.read(key: "sport");
                  
                  // Verification print as requested
                  if (sport != null) {
                    debugPrint('"sport": "$sport"');
                  } else {
                    debugPrint('"sport": null');
                    sport = "Hurling"; // Default fallback if needed, or handle empty
                  }

                  if (context.mounted) {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => PositionSelectionBottomSheet(
                        controller: requestController,
                        sport: sport!,
                        request: request,
                      ),
                    );
                  }
                }
              },
              onReject: () => requestController.rejectRequest(request.id, request.role),
            ),
          ),
          SizedBox(height: 16.h),
        ],
      );
    });
  }

  Widget _buildInviteButton() {
    return ElevatedButton(
      onPressed: () => Get.toNamed('/invite-members'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        padding: EdgeInsets.symmetric(
          horizontal: 32.w,
          vertical: 12.h,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
      child: Text(
        'Invite now',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
