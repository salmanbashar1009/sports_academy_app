import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class LocationSection extends StatelessWidget {
  LocationSection({super.key});

  final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Utils.customTextFieldWithLabel(
                controller: controller.locationController,
                context: context,
                title: 'Location',
                hintText: 'Enter Location',
              ),
            ),
            SizedBox(width: 10.w),
            _gpsButton(context),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          '*No location captured*',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                color: AppColors.greyColor,
              ),
        ),
        SizedBox(height: 20.h),
      ],
    );
  }

  Widget _gpsButton(BuildContext context) {
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        dashPattern: [2, 2],
        strokeWidth: 2,
        color: AppColors.strokeColor,
        radius: Radius.circular(8.r),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.5.h),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_outlined,
              size: 20.r, color: Colors.black.withAlpha(128)),
          SizedBox(width: 6),
          Text('GPS'),
        ],
      ),
    );
  }
}
