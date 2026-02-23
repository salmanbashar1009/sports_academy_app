import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/medicalinfo_controller.dart';
import '../../../core/services/storage_service/storage_service.dart';

class MedicalinfoView extends GetView<MedicalinfoController> {
  const MedicalinfoView({super.key});

  void _showAddDialog(
    BuildContext context,
    String title,
    void Function(String) onAdd,
  ) {
    final TextEditingController textController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add $title'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = textController.text.trim();
              if (text.isNotEmpty) {
                onAdd(text);
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    final storage = StorageService();
    final role = storage.userRole.toLowerCase();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        title: const Text('Medical Information'),
        centerTitle: false,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Medical Info',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Row(
                  children: [
                    if (role == 'coach')
                      ElevatedButton.icon(
                        onPressed: () =>
                            _showAddDialog(context, 'Medical Info', (text) {
                              ctrl.addCondition(text);
                              Get.snackbar(
                                'Added',
                                'Medical info added',
                                snackPosition: SnackPosition.BOTTOM,
                              );
                            }),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(72.w, 36.h),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // The content area has been simplified — allergies and conditions sections removed
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: Colors.transparent),
              ),
            ),

            Obx(
              () => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: ctrl.isSaving.value
                      ? null
                      : () async {
                          final ok = await ctrl.saveMedicalInfo();
                          if (ok) {
                            Get.snackbar(
                              'Saved',
                              'Medical info updated',
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          } else {
                            Get.snackbar(
                              'Error',
                              'Failed to save',
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    child: Text(ctrl.isSaving.value ? 'Saving...' : 'Update'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
