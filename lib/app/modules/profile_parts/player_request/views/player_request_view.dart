import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/player_request_controller.dart';

extension on String {
  String get roleDisplay {
    switch (toLowerCase()) {
      case 'stat':
        return 'Statistician';
      case 'kitman':
        return 'Kit Manager';
      case 'strengthcoach':
        return 'Strength Coach';
      default:
        return this[0].toUpperCase() + substring(1);
    }
  }

  Color get roleColor {
    switch (toLowerCase()) {
      case 'coach':
        return const Color(0xFF2196F3);
      case 'stat':
        return const Color(0xFF4CAF50);
      case 'selector':
        return const Color(0xFFFF9800);
      case 'kitman':
        return const Color(0xFF9C27B0);
      case 'strength':
      case 'strengthcoach':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF2E8B9E);
    }
  }

  IconData get roleIcon {
    switch (toLowerCase()) {
      case 'coach':
        return Icons.school;
      case 'stat':
        return Icons.bar_chart;
      case 'selector':
        return Icons.verified_user;
      case 'kitman':
        return Icons.checkroom;
      case 'strength':
      case 'strengthcoach':
        return Icons.fitness_center;
      default:
        return Icons.person;
    }
  }
}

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
                    if (controller.pendingCoaches.isNotEmpty)
                      _buildCategorySection(
                        'Coaches',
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
              color: Colors.grey[800],
            ),
          ),
        ),
        ...List.generate(categoryRequests.length, (index) {
          final request = categoryRequests[index];
          final roleColor = request.role.roleColor;
          final roleDisplayName = request.role.roleDisplay;

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28.r,
                          backgroundColor: roleColor.withOpacity(0.2),
                          child: Icon(
                            request.role.roleIcon,
                            color: roleColor,
                            size: 24,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                request.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15.sp,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                request.email,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                request.formattedDate,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.grey[500],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: roleColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  roleDisplayName,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: roleColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              controller.initiateApproval(request);
                              // Show permissions sheet if needed
                              if ([
                                'coach',
                                'stat',
                                'selector',
                                'kitman',
                                'strengthcoach',
                              ].contains(request.role.toLowerCase())) {
                                _showPermissionsBottomSheet(Get.context!);
                              }
                            },
                            icon: Icon(Icons.check, size: 18.sp),
                            label: Text(
                              'Approve',
                              style: TextStyle(fontSize: 12.sp),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4CAF50),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 10.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              controller.rejectRequest(
                                request.id,
                                request.role,
                              );
                            },
                            icon: Icon(Icons.close, size: 18.sp),
                            label: Text(
                              'Reject',
                              style: TextStyle(fontSize: 12.sp),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFF44336),
                              padding: EdgeInsets.symmetric(vertical: 10.h),
                              side: const BorderSide(color: Color(0xFFF44336)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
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

                return PermissionItem(
                  label: key,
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
