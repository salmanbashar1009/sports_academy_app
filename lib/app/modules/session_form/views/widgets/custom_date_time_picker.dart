import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import 'package:get/get.dart';
import '../../controllers/session_form_controller.dart';
import '../../../../core/constants/app_colors.dart';

class CustomDateTimePicker extends StatelessWidget {
  const CustomDateTimePicker({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the controller to get/set selected date and time
    final controller = Get.find<SessionFormController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date & Time',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        InkWell(
          onTap: () async {
            final date = await _selectDate(context);
            if (!context.mounted) return;
            if (date != null) {
              controller.selectedDate.value = date;
              final time = await _selectTime(context);
              if (time != null) {
                controller.selectedTime.value = time;
                
                // CRITICAL FIX: Update the form model so controller sees it!
                final combined = DateTime(
                  date.year, 
                  date.month, 
                  date.day, 
                  time.hour, 
                  time.minute
                );
                controller.form.update((f) => f?.dateTime = combined); 
              }
            }
          },
          child: Container(
            height: 46.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.strokeColor),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() {
                  final date = controller.selectedDate.value;
                  final time = controller.selectedTime.value;
                  String display = 'Select Date & Time';
                  if (date != null && time != null) {
                    final dt = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                    display = DateFormat('MM/dd/yyyy HH:mm').format(dt);
                  }
                  return Text(
                    display,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textColor.withAlpha(125),
                    ),
                  );
                }),
                const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.greyColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<DateTime?> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),

      // 👇 The key part for customization
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor, // <-- selected date color
              onPrimary:
                  AppColors.secondaryColor, // <-- text color on selected date
              onSurface: AppColors.textColor, // <-- default text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.secondaryColor, // button text color
                textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryColor,
                ),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      debugPrint("Selected date: $picked");
    }

    return picked;
  }

  Future<TimeOfDay?> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: AppColors.primaryColor,
              onSurface: AppColors.textColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.secondaryColor,
                textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryColor,
                ),
              ),
            ),
            timePickerTheme: TimePickerThemeData(
              dialHandColor: AppColors.secondaryColor,
              dialBackgroundColor: AppColors.secondaryColor.withAlpha(12),
              hourMinuteTextColor: AppColors.primaryColor,
              hourMinuteColor: AppColors.secondaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              dayPeriodBorderSide: BorderSide(
                color: AppColors.greyColor.withAlpha(100),
                width: 1.5,
              ),
              dayPeriodColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.secondaryColor;
                }
                return AppColors.primaryColor;
              }),
              dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.primaryColor;
                }
                return AppColors.textColor;
              }),
            ),
          ),
          child: child!,
        );
      },
    );
    if (!context.mounted) return null;
    return picked;
  }
}
