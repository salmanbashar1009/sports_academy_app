import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:io';

import '../core/constants/app_colors.dart';
import '../core/utils/utils.dart';
import '../modules/session_form/controllers/session_form_controller.dart';

class FilePickerContainer extends StatelessWidget {
  const FilePickerContainer({super.key, required this.onTap, this.fileName});

  final VoidCallback onTap;
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SessionFormController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attach photos / video (optional)',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Obx(() {
          final hasFiles = controller.selectedMediaFiles.isNotEmpty;
          final filesCount = controller.selectedMediaFiles.length;

          return Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.strokeColor),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Column(
              children: [
                if (hasFiles) ...[
                  // Show selected files count
                  SizedBox(height: 12.h),
                  Text(
                    'Selected: $filesCount file${filesCount > 1 ? 's' : ''}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.greyColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  // Show grid of selected files
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8.w,
                      mainAxisSpacing: 8.h,
                      childAspectRatio: 1,
                    ),
                    itemCount: controller.selectedMediaFiles.length,
                    itemBuilder: (context, index) {
                      final media = controller.selectedMediaFiles[index];
                      final fileName = media.name;
                      final filePath = media.path;

                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // File preview
                            if (fileName.toLowerCase().endsWith('.jpg') ||
                                fileName.toLowerCase().endsWith('.jpeg') ||
                                fileName.toLowerCase().endsWith('.png'))
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.file(
                                  File(filePath),
                                  fit: BoxFit.cover,
                                ),
                              )
                            else
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      fileName.toLowerCase().endsWith('.mp4')
                                          ? Icons.videocam
                                          : Icons.insert_drive_file,
                                      color: AppColors.greyColor,
                                      size: 32.r,
                                    ),
                                    SizedBox(height: 4.h),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4.w,
                                      ),
                                      child: Text(
                                        fileName,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(fontSize: 9.sp),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            // Remove button
                            Positioned(
                              top: 3.r,
                              right: 3.r,
                              child: GestureDetector(
                                onTap: () {
                                  controller.removeMediaFile(index);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: EdgeInsets.all(4.r),
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 14.r,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8.w,
                    children: [
                      Utils.primaryButton(
                        context: context,
                        title: 'Add More',
                        textColor: AppColors.textColor,
                        width: 100.w,
                        height: 32.h,
                        fontSize: 14.sp,
                        onTap: onTap,
                      ),
                      Utils.primaryButton(
                        context: context,
                        title: 'Clear All',
                        textColor: Color(0xFFE62644),
                        backgroundColor: Color(0xFFE62644).withAlpha(28),
                        width: 100.w,
                        height: 32.h,
                        fontSize: 14.sp,
                        onTap: () {
                          controller.clearAllMedia();
                        },
                      ),
                    ],
                  ),
                ] else ...[
                  Icon(
                    Icons.file_upload_outlined,
                    color: AppColors.greyColor,
                    size: 32.r,
                  ),
                  TextFormField(
                    readOnly: true,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: 'Upload images or videos',
                      hintStyle: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: Color(0xFF717182)),
                    ),
                  ),
                  Utils.primaryButton(
                    context: context,
                    title: 'Choose Files',
                    textColor: AppColors.textColor,
                    width: 106.w,
                    height: 32.h,
                    fontSize: 14.sp,
                    onTap: onTap,
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}
