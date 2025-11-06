import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/button_row.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/custom_date_time_picker.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/file_picker_conteiner.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/player_selection_container.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/utils.dart';
import '../controllers/session_form_controller.dart';

class SessionFormView extends StatelessWidget {
  SessionFormView({super.key});

  final controller = Get.put(SessionFormController());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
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
              controller.selectedSessionType.value == 'GYM' ? SizedBox.shrink() :
              Column(
                children: [
                  Row(
                    spacing: 10.w,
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
                                size: 20.r,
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
                ],
              ),



              Obx(
                () => controller.selectedSessionType.value == 'Match'
                    ? Column(
                        children: [
                          Utils.customTextFieldWithLabel(
                            context: context,
                            title: 'Opponent',
                            hintText: 'Tiger',
                            readOnly: true
                          ),
                          SizedBox(height: 20.h),
                          Utils.customDropdownContainer(
                            context: context,
                            title: "Competition",
                            value: 'League',
                            items: ['League', 'Championship', 'Cup'],
                            width: 160.w,
                            onChanged: (value) {},
                          ),
                        ],
                      )
                    : controller.selectedSessionType.value == 'GYM'
                    ? Column(
                  spacing: 20.h,
                  children: [
                      Utils.customTextFieldWithLabel(
                        context: context,
                        title: 'Duration (minutes)',
                        hintText: 'Enter Duration in minute',
                        suffixIcon: Icon(Icons.access_time_outlined,color: AppColors.greyColor,size: 16.r,),
                      ),
                      Utils.customTextFieldWithLabel(
                        context: context,
                        title: 'Tag Players (Tag someone with you)',
                        hintText: 'Enter...',
                      ),
                    PlayerSelectionContainer()

                ],) : Column(
                        children: [
                          Utils.customDropdownContainer(
                            context: context,
                            title: 'Intensity',
                            width: MediaQuery.of(context).size.width * 0.8,
                            value: controller.selectedIntensity.value,
                            items: controller.intensity,
                            onChanged: (value) {
                              controller.selectedIntensity.value = value!;
                            },
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Intensity applies to Training only. For Matches leave blank.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 10.sp,
                                  color: AppColors.greyColor,
                                ),
                          ),
                        ],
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
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.greyColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Utils.customTextFieldWithLabel(
                controller: controller.notesController,
                context: context,
                title: 'Notes / Instructions',
                hintText: 'Add any additional notes...',
                maxLine: 3,
              ),
              SizedBox(height: 20.h),
              FilePickerContainer(controller: controller),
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
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.greyColor,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Turn on to auto-post reschedule notice on the noticeboard when saving.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
      ],
    );
  }
}
