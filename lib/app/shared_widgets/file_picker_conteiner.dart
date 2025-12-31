import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/utils.dart';


class FilePickerContainer extends StatelessWidget {
  const FilePickerContainer({
    super.key, required this.onTap, this.fileName,
  });

  final VoidCallback onTap;
  final String? fileName;


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attach photos / video (optional)',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.strokeColor),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Column(
            children: [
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
                  hintText: fileName ??
                  'Upload images, documents, or other files',
                  hintStyle: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: fileName != null ? Colors.black : Color(0xFF717182)),
                ),
              ),
              Utils.primaryButton(
                context: context,
                title: 'Choose Files',
                textColor: AppColors.textColor,
                width: 106.w,
                height: 32.h,
                fontSize: 14.sp,
                onTap:  onTap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
