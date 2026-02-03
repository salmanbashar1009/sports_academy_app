import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/management_members_controller.dart';

class AssignCapabilitiesDialog extends StatelessWidget {
  final ManagementMember member;

  const AssignCapabilitiesDialog({
    super.key,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ManagementMembersController>();
    
    // Initialize permissions for this member
    controller.initializePermissionsForMember(member);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 350,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 33),
        decoration: ShapeDecoration(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 1,
              color: Color(0xFFF3F4F6),
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          shadows: const [
            BoxShadow(
              color: Color(0x0C000000),
              blurRadius: 7.40,
              offset: Offset(3, 4),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: Color(0xFF666666),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Header with icon and title
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: ShapeDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment(0.50, 0.00),
                      end: Alignment(0.50, 1.00),
                      colors: [Color(0x192F7FA6), Color(0xFF2F7FA6)],
                    ),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(
                        width: 2,
                        color: Color(0xFF1E546E),
                      ),
                      borderRadius: BorderRadius.circular(33554400),
                    ),
                    shadows: const [
                      BoxShadow(
                        color: Color(0x19000000),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                        spreadRadius: -1,
                      ),
                      BoxShadow(
                        color: Color(0x19000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.shield_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Assign Capabilities',
                    style: TextStyle(
                      color: Color(0xFF2F7FA6),
                      fontSize: 24,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      height: 1.67,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Action buttons
            Container(
              height: 59,
              decoration: const ShapeDecoration(
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    width: 1,
                    color: Color(0xFFF3F4F6),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: controller.selectAllPermissions,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const RoundedRectangleBorder(),
                      ),
                      child: const Text(
                        'Select all',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF222222),
                          fontSize: 18,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          height: 1.50,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: const Color(0xFFF3F4F6),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: controller.resetToDefaults,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const RoundedRectangleBorder(),
                      ),
                      child: const Text(
                        'Reset All',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF222222),
                          fontSize: 18,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          height: 1.50,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Permissions list
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildPermissionTile('Create/Edit Sessions', 'createEditSessions', controller),
                    const SizedBox(height: 24),
                    _buildPermissionTile('Manage Attendance', 'manageAttendance', controller),
                    const SizedBox(height: 24),
                    _buildPermissionTile('Approve Players', 'approvedPlayer', controller),
                    const SizedBox(height: 24),
                    _buildPermissionTile('Select Team', 'selectTeam', controller),
                    const SizedBox(height: 24),
                    _buildPermissionTile('Input Match Stats', 'inputMatchState', controller),
                    const SizedBox(height: 24),
                    _buildPermissionTile('View Analytics', 'viewAnalytics', controller),
                    const SizedBox(height: 24),
                    _buildPermissionTile('Post Announcements', 'postAnnouncement', controller),
                    const SizedBox(height: 24),
                    _buildPermissionTile('Log Injuries', 'logInjuries', controller),
                    const SizedBox(height: 24),
                    _buildPermissionTile('View Player Profiles', 'viewPlayerProfile', controller),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Save button
            GestureDetector(
              onTap: () => controller.savePermissions(member),
              child: Container(
                width: double.infinity,
                height: 48,
                decoration: ShapeDecoration(
                  color: const Color(0xFF2F7FA6),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(
                      width: 2,
                      color: Color(0xFF1C4D65),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Save all changes',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionTile(
    String title,
    String key,
    ManagementMembersController controller,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF0A0A0A),
              fontSize: 18,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              height: 1.67,
            ),
          ),
        ),
        Obx(() {
          final isEnabled = controller.permissions[key] ?? false;
          return GestureDetector(
            onTap: () => controller.togglePermission(key, !isEnabled),
            child: Container(
              width: 50,
              height: 30,
              decoration: BoxDecoration(
                color: isEnabled ? const Color(0xFF2F7FA6) : const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(15),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: isEnabled ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

