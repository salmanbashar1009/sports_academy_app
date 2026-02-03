import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../../../home/coach/views/widgets/coach_parts/pending_member_tile.dart';
import '../controllers/player_request_controller.dart';
import 'widgets/position_bottom_sheet.dart';



class RequestView extends GetView<PlayerRequestController> {
  RequestView({super.key});
  @override
  final PlayerRequestController controller = Get.put(PlayerRequestController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "Pending Requests",
          icon: Icons.person,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16.0.w),
            child: Obx(() {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: AppColors.secondaryColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.sports_soccer,
                      color: AppColors.secondaryColor,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Team: ${controller.teamName.value}',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.requests.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No pending requests',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.refreshRequests,
                child: ListView(
                  children: [
                    if (controller.pendingMembers.isNotEmpty)
                      _buildCategorySection(
                        'Players',
                        controller.pendingMembers,
                      ),
                    if (controller.pendingParents.isNotEmpty)
                      _buildCategorySection(
                        'Parents',
                        controller.pendingParents,
                      ),
                    if (controller.pendingCoaches.isNotEmpty)
                      _buildCategorySection(
                        'Management Team',
                        controller.pendingCoaches,
                      ),
                    if (controller.pendingStats.isNotEmpty)
                      _buildCategorySection(
                        'Statisticians',
                        controller.pendingStats,
                      ),
                    if (controller.pendingSelectors.isNotEmpty)
                      _buildCategorySection(
                        'Selectors',
                        controller.pendingSelectors,
                      ),
                    if (controller.pendingKitman.isNotEmpty)
                      _buildCategorySection(
                        'Kit Managers',
                        controller.pendingKitman,
                      ),
                    if (controller.pendingStrengthCoach.isNotEmpty)
                      _buildCategorySection(
                        'Strength Coaches',
                        controller.pendingStrengthCoach,
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showPermissionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PermissionsBottomSheet(controller: controller),
    );
  }

  Widget _buildCategorySection(
    String categoryTitle,
    RxList<PlayerRequest> categoryRequests,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
          child: Text(
            categoryTitle,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF101727),
            ),
          ),
        ),
        ...categoryRequests.map((request) => PendingMemberTile(
              member: request,
              onApprove: () {
                controller.initiateApproval(request);
                
                // Roles that need permissions
                final rolesNeedingPermissions = [
                  'coach', 'stat', 'selector', 'kitman', 'strengthcoach'
                ];
                
                if (rolesNeedingPermissions.contains(request.role.toLowerCase())) {
                  // Show permissions bottom sheet for management roles
                  Future.delayed(const Duration(milliseconds: 100), () {
                    _showPermissionsBottomSheet(Get.context!);
                  });
                } else {
                  // Show position bottom sheet for players
                  Future.delayed(const Duration(milliseconds: 100), () {
                    _showPositionBottomSheet(Get.context!);
                  });
                }
              },
              onReject: () => controller.rejectRequest(request.id, request.role),
            )),
      ],
    );
  }
  
  void _showPositionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PositionBottomSheet(controller: controller),
    );
  }
}

class PermissionsBottomSheet extends StatelessWidget {
  final PlayerRequestController controller;

  const PermissionsBottomSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Role Dropdown
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: const Color(0xFFF3F4F6),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Obx(() {
              return DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.selectedRole.value,
                  isExpanded: true,
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.secondaryColor,
                  ),
                  style: const TextStyle(
                    color: Color(0xFF0A0A0A),
                    fontSize: 16,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                  items: controller.roleOptions.map((String role) {
                    return DropdownMenuItem<String>(
                      value: role,
                      child: Text(role),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      controller.selectedRole.value = newValue;
                    }
                  },
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  controller.permissions.forEach((key, _) {
                    controller.permissions[key] = true;
                  });
                },
                child: const Text(
                  'Select all',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  controller.permissions.forEach((key, _) {
                    controller.permissions[key] = false;
                  });
                },
                child: const Text(
                  'Deselect all',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Permission Items
          Obx(
            () => Column(
              children: controller.permissions.entries.map((entry) {
                String key = entry.key;
                bool value = entry.value;
                
                // Convert key to readable label
                String label = _getPermissionLabel(key);

                return PermissionItem(
                  label: label,
                  value: value,
                  onChanged: (val) {
                    controller.permissions[key] = val;
                  },
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                controller.approveWithPermissions();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Text(
                'Approve with Permissions',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _getPermissionLabel(String key) {
    switch (key) {
      case 'createEditSessions':
        return 'Create/Edit Sessions';
      case 'manageAttendance':
        return 'Manage Attendance';
      case 'approvedPlayer':
        return 'Approve Players';
      case 'inputMatchState':
        return 'Input Match Stats';
      case 'selectTeam':
        return 'Select Team';
      case 'viewAnalytics':
        return 'View Analytics';
      case 'postAnnouncement':
        return 'Post Announcements';
      case 'logInjuries':
        return 'Log Injuries';
      case 'viewPlayerProfile':
        return 'View Player Profiles';
      default:
        return key;
    }
  }
}

class PermissionItem extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const PermissionItem({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primaryColor,
            activeTrackColor: AppColors.secondaryColor,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey.shade300,
          ),
        ],
      ),
    );
  }
}
