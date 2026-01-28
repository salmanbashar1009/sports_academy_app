import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/controllers/player_request_controller.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/views/player_request_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../core/constants/app_colors.dart';

class PendingApprovalsPendingSection extends StatelessWidget {
  PendingApprovalsPendingSection({super.key});

  final PlayerRequestController requestController = Get.put(
    PlayerRequestController(),
  );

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
                  Obx(() {
                    final totalApprovals = requestController.requests.length;
                    if (totalApprovals > 0) {
                      return GestureDetector(
                        onTap: () {
                          // Navigate to full pending approvals page
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RequestView(),
                            ),
                          );
                        },
                        child: Text(
                          'View all',
                          style: TextStyle(
                            color: AppColors.secondaryColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }
                    return SizedBox.shrink();
                  }),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Obx(() {
              if (requestController.isLoading.value) {
                return const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  ),
                );
              }

              final allRequests = requestController.requests;
              if (allRequests.isEmpty) {
                return Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    'No pending approvals',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }

              // Show limited list (first 3 items)
              final displayRequests = allRequests.take(3).toList();

              return Column(
                children: List.generate(displayRequests.length, (index) {
                  final request = displayRequests[index];
                  return _buildRequestTile(
                    context,
                    request,
                    index,
                    displayRequests.length,
                  );
                }),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestTile(
    BuildContext context,
    dynamic request,
    int index,
    int total,
  ) {
    return Column(
      children: [
        if (index > 0) Divider(height: 1, color: Colors.grey.shade300),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20.r,
                    backgroundColor: _getRoleColor(
                      request.role,
                    ).withOpacity(0.2),
                    child: Icon(
                      _getRoleIcon(request.role),
                      color: _getRoleColor(request.role),
                      size: 18.sp,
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
                            fontSize: 13.sp,
                          ),
                        ),
                        Text(
                          _getRoleDisplay(request.role),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: _getRoleColor(request.role),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              // Approve and Reject buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        debugPrint("Approve clicked for ${request.name}");
                        requestController.selectedRequest.value = request;
                        _showPermissionsBottomSheet(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Approve',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        debugPrint("Reject clicked for ${request.name}");
                        requestController.rejectRequest(
                          request.id,
                          request.role,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: Colors.red.shade400,
                          width: 1.5,
                        ),
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Reject',
                        style: TextStyle(
                          color: Colors.red.shade400,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'coach':
        return const Color(0xFF2196F3);
      case 'stat':
        return const Color(0xFF4CAF50);
      case 'selector':
        return const Color(0xFFFF9800);
      case 'kitman':
        return const Color(0xFF9C27B0);
      case 'strengthcoach':
        return const Color(0xFFF44336);
      case 'player':
      default:
        return const Color(0xFF2E8B9E);
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'coach':
        return Icons.school;
      case 'stat':
        return Icons.bar_chart;
      case 'selector':
        return Icons.verified_user;
      case 'kitman':
        return Icons.checkroom;
      case 'strengthcoach':
        return Icons.fitness_center;
      case 'player':
      default:
        return Icons.person;
    }
  }

  String _getRoleDisplay(String role) {
    switch (role.toLowerCase()) {
      case 'stat':
        return 'Statistician';
      case 'kitman':
        return 'Kit Manager';
      case 'strengthcoach':
        return 'Strength Coach';
      default:
        return role[0].toUpperCase() + role.substring(1);
    }
  }

  void _showPermissionsBottomSheet(BuildContext context) {
    final request = requestController.selectedRequest.value;
    if (request != null) {
      // Use initiateApproval which handles checking if permissions are needed
      requestController.initiateApproval(request);

      // Show permissions bottom sheet after a short delay if needed
      Future.delayed(const Duration(milliseconds: 100), () {
        final rolesNeedingPermissions = [
          'coach',
          'stat',
          'selector',
          'kitman',
          'strengthcoach',
        ];

        if (rolesNeedingPermissions.contains(request.role.toLowerCase())) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) =>
                PermissionsBottomSheet(controller: requestController),
          );
        }
      });
    }
  }
}
