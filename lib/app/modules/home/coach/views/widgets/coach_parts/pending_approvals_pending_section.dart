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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [_buildHeader(context), _buildContent(context)],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text("🤝 ", style: TextStyle(fontSize: 18.sp)),
              Text(
                "Pending Approvals",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
              ),
            ],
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
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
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
        return Center(
          child: Padding(
            padding: EdgeInsets.all(32.r),
            child: const CircularProgressIndicator(
              color: AppColors.secondaryColor,
              strokeWidth: 3,
            ),
          ),
        );
      }

      if (requestController.requests.isEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: Colors.grey[50]?.withAlpha(150),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    size: 40.r,
                    color: Colors.grey[300],
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'All caught up!',
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'There are no pending requests to review.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12.sp),
                ),
                SizedBox(height: 20.h),
                _buildInviteButton(),
              ],
            ),
          ),
        );
      }

      return Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Column(
          children: [
            ...requestController.requests
                .take(3)
                .map(
                  (request) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: PendingMemberTile(
                      member: request,
                      onApprove: () async {
                        requestController.selectedRequest.value = request;
                        final rolesNeedingPermissions = [
                          'coach',
                          'stat',
                          'selector',
                          'kitman',
                          'strengthcoach',
                        ];
                        if (rolesNeedingPermissions.contains(
                          request.role.toLowerCase(),
                        )) {
                          requestController.initiateApproval(request);
                          Future.delayed(const Duration(milliseconds: 100), () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => PermissionsBottomSheet(
                                controller: requestController,
                              ),
                            );
                          });
                        } else {
                          const storage = FlutterSecureStorage();
                          String? sport = await storage.read(key: "sport");
                          sport ??= "Hurling";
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
                      onReject: () => requestController.rejectRequest(
                        request.id,
                        request.role,
                      ),
                    ),
                  ),
                ),
          ],
        ),
      );
    });
  }

  Widget _buildInviteButton() {
    return ElevatedButton(
      onPressed: () => Get.toNamed('/invite-members'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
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
