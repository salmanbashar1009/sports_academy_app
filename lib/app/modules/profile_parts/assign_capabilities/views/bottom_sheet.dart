import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/assign_capabilities_controller.dart';

class PermissionsBottomSheet extends GetView<AssignCapabilitiesController> {
   PermissionsBottomSheet({Key? key}) : super(key: key);

  void saveChanges(BuildContext context) {
    // Get only enabled permissions
    List<String> enabledPermissions = controller.getEnabledPermissions();

    print('Saving permissions: ${controller.permissions}');

    // Close the bottom sheet first
    Navigator.pop(context);

    // Show success dialog
    showSuccessDialog(context, enabledPermissions);
  }
  final controller = Get.put(AssignCapabilitiesController());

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
                onPressed: controller.selectAll,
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
                onPressed: controller.resetToDefaults,
                child: const Text(
                  'Reset to defaults',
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
                String label = controller.permissionLabels[key]!;

                return PermissionItem(
                  label: label,
                  value: value,
                  onChanged: (val) => controller.permissions[key] = val,
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: Utils.primaryButton(
              context: context,
              backgroundColor: AppColors.secondaryColor,
              radius: 16.r,
              title: 'Save all changes',
              fontSize: 16.sp,
              textColor: AppColors.primaryColor,
              onTap: () => saveChanges(context),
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
    Key? key,
    required this.label,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primaryColor,
            activeTrackColor: AppColors.secondaryColor,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey.shade300,
          ),
        ],
      ),
    );
  }
}

// Success Dialog
void showSuccessDialog(BuildContext context, List<String> enabledCapabilities) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
            const SizedBox(height: 8),

            // Success Icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                shape: BoxShape.circle,
              ),
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 50,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Title
            const Text(
              'Capabilities Update!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),

            // Subtitle
            const Text(
              'John Murphy-Coach',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 24),

            // Enabled Capabilities Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enabled Capabilities:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...enabledCapabilities.map((capability) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Text('• ', style: TextStyle(fontSize: 16)),
                            Expanded(
                              child: Text(
                                capability,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ))
                      .toList(),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Done Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: Utils.primaryButton(
                  context: context,
                  backgroundColor: AppColors.secondaryColor,
                  radius: 16.r,
                  title: 'Done',
                  fontSize: 16.sp,
                  textColor: AppColors.primaryColor,
                  onTap: () {
                    Navigator.pop(context);
                    //Get.to(AssignCapabilitiesView());
                  }),
            ),
          ],
        ),
      ),
    ),
  );
}

// HOW TO USE:
// Call this function to show the bottom sheet
void showPermissionsBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) =>  PermissionsBottomSheet(),
  );
}

// EXAMPLE USAGE IN YOUR APP:
// ElevatedButton(
//   onPressed: () => showPermissionsBottomSheet(context),
//   child: const Text('Open Permissions'),
// )
