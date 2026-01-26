import 'package:adoptive_calendar/adoptive_calendar.dart' as adoptive_calendar;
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
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: 16.sp,
            color: AppColors.greyColor,
          ),
        ),
        InkWell(
          onTap: () async {
            final dateTime = await showDialog<DateTime>(
              context: context,
              builder: (BuildContext context) {
                return adoptive_calendar.AdoptiveCalendar(
                  initialDate: DateTime.now(),
                  use24hFormat: false,
                );
              },
            );
            if (!context.mounted) return;
            if (dateTime != null) {
              controller.selectedDate.value = dateTime;
              controller.selectedTime.value = TimeOfDay.fromDateTime(dateTime);
              controller.form.update((f) => f?.dateTime = dateTime);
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
}
