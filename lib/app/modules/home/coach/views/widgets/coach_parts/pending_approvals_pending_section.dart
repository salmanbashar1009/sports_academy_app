import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/controllers/player_request_controller.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/views/player_request_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../core/constants/app_colors.dart';

// Role Helper
class _RoleHelper {
  static const Map<String, dynamic> _roleData = {
    'coach': {'color': 0xFF2196F3, 'icon': Icons.school, 'display': 'Coach'},
    'stat': {
      'color': 0xFF4CAF50,
      'icon': Icons.bar_chart,
      'display': 'Statistician',
    },
    'selector': {
      'color': 0xFFFF9800,
      'icon': Icons.verified_user,
      'display': 'Selector',
    },
    'kitman': {
      'color': 0xFF9C27B0,
      'icon': Icons.checkroom,
      'display': 'Kit Manager',
    },
    'strengthcoach': {
      'color': 0xFFF44336,
      'icon': Icons.fitness_center,
      'display': 'Strength Coach',
    },
    'player': {'color': 0xFF2E8B9E, 'icon': Icons.person, 'display': 'Player'},
  };

  static Color getColor(String role) =>
      Color(_roleData[role.toLowerCase()]?['color'] ?? 0xFF2E8B9E);
  static IconData getIcon(String role) =>
      _roleData[role.toLowerCase()]?['icon'] ?? Icons.person;
  static String getDisplay(String role) =>
      _roleData[role.toLowerCase()]?['display'] ?? role;
  static bool needsPermission(String role) => [
    'coach',
    'stat',
    'selector',
    'kitman',
    'strengthcoach',
  ].contains(role.toLowerCase());
}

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
      child: Column(
        children: [
          _buildHeader(context),
          _buildContent(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Text(
              "Pending Approvals",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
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
                : SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Obx(() {
      if (requestController.isLoading.value) {
        return CircularProgressIndicator(color: Colors.black);
      }

      if (requestController.requests.isEmpty) {
        return Padding(
          padding: EdgeInsets.symmetric( vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'No pending approvals',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: 12.h),
              ElevatedButton(
                onPressed: () => Get.toNamed('/invite-members'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryColor,
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 10.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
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
              ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      }

      return Column(
        children: List.generate(
          requestController.requests.take(3).length,
          (index) => _buildRequestTile(
            context,
            requestController.requests[index],
            index,
            3,
          ),
        ),
      );
    });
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
                    backgroundColor: _RoleHelper.getColor(
                      request.role,
                    ).withOpacity(0.2),
                    child: Icon(
                      _RoleHelper.getIcon(request.role),
                      color: _RoleHelper.getColor(request.role),
                      size: 18.sp,
                    ),
                  ),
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
                          _RoleHelper.getDisplay(request.role),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: _RoleHelper.getColor(request.role),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              _buildActionButtons(context, request),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, dynamic request) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              requestController.selectedRequest.value = request;
              requestController.initiateApproval(request);
              if (_RoleHelper.needsPermission(request.role)) {
                Future.delayed(Duration(milliseconds: 100), () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) =>
                        PermissionsBottomSheet(controller: requestController),
                  );
                });
              }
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
            onPressed: () =>
                requestController.rejectRequest(request.id, request.role),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.red.shade400, width: 1.5),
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
    );
  }
}
