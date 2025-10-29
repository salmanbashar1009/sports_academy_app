import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/add_new_session/views/widgets/button_row.dart';
import 'package:bikelog_strive_app/app/modules/add_new_session/views/widgets/custom_date_time_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/add_new_session_controller.dart';

class AddNewSessionView extends GetView<AddNewSessionController> {
  const AddNewSessionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          /// app bar
          Utils.buildAppBarTitle(
            context: context,
            title: 'Add New Session',
            icon: Icons.calendar_today_outlined,
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 30.h),

                    /// session type dropdown
                    Obx(
                      () => Utils.customDropdownContainer(
                        context: context,
                        title: 'Session Type',
                        value: controller.selectedSessionType.value,
                        items: controller.sessionTypes,
                        onChanged: (value) {
                          controller.selectedSessionType.value = value!;
                        },
                      ),
                    ),
                    SizedBox(height: 20.h),

                    /// date & time picker
                    CustomDateTimePicker(),
                    SizedBox(height: 20.h),

                    /// location text field & gps picker
                    Row(
                      spacing: 10.w,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Utils.customTextFieldWithLabel(
                            context: context,
                            title: 'Location',
                            hintText: 'Enter Location',
                          ),
                        ),
                        DottedBorder(
                          options: RoundedRectDottedBorderOptions(
                            dashPattern: [2, 2],
                            strokeWidth: 2,
                            color: AppColors.strokeColor,
                            radius: Radius.circular(8.r),
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 11.5.h,
                            ),
                          ),
                          child: SizedBox(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  color: Color(0xFF0A0A0A).withAlpha(128),
                                  size: 20,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'GPS',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Color(0xFF0A0A0A).withAlpha(128),
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'No location captured',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 10.sp,
                        color: AppColors.greyColor,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    /// intensity dropdown
                    Obx(
                      () => Utils.customDropdownContainer(
                        context: context,
                        title: 'Session Type',
                        width: MediaQuery.of(context).size.width * 0.8,
                        value: controller.selectedIntensity.value,
                        items: controller.intensity,
                        onChanged: (value) {
                          controller.selectedIntensity.value = value!;
                        },
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Intensity applies to Training only. For Matches leave blank.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 10.sp,
                        color: AppColors.greyColor,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      spacing: 10.w,
                      children: [
                        Icon(
                          Icons.check_box_outline_blank_rounded,
                          color: AppColors.greyColor,
                          size: 15.r,
                        ),
                        Text(
                          'Repeat session',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.greyColor,
                              ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Utils.customTextFieldWithLabel(
                      context: context,
                      title: 'Notes / Instructions',
                      hintText: 'Add any additional notes...',
                      maxLine: 3,
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'Attach photos / video (optional)',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.greyColor,
                      ),
                    ),
                    Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: 24,vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.strokeColor),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child:Column(
                        children: [
                          Icon(Icons.file_upload_outlined,color: AppColors.greyColor,size: 32.r,),
                          TextFormField(
                            readOnly: true,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              hintText: 'Upload images, documents, or other files',
                              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Color(0xFF717182),
                              )

                            ),
                          ),
                          Utils.primaryButton(context: context,title: 'Choose Files',textColor: AppColors.textColor,width: 106.w,height: 32.h,fontSize: 14.sp)
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      spacing: 10.w,
                      children: [
                        Icon(
                          Icons.check_box_outline_blank_rounded,
                          color: AppColors.greyColor,
                          size: 15.r,
                        ),
                        Text(
                          'Reschedule Notice',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.greyColor,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Turn on to auto-post reschedule notice on the noticeboard when saving.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                              fontSize: 10.sp,
                              color: AppColors.greyColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32.h),
                    ButtonRow(),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}



