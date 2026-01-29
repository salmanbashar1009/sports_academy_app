import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/constants/app_colors.dart';

class CustomTimePicker extends StatefulWidget {
  final TimeOfDay initialTime;

  const CustomTimePicker({Key? key, required this.initialTime})
    : super(key: key);

  @override
  State<CustomTimePicker> createState() => _CustomTimePickerState();
}

class _CustomTimePickerState extends State<CustomTimePicker> {
  late FixedExtentScrollController hourController;
  late FixedExtentScrollController minuteController;
  late FixedExtentScrollController periodController;

  late int selectedHour;
  late int selectedMinute;
  late int selectedPeriod; // 0 for AM, 1 for PM

  @override
  void initState() {
    super.initState();
    selectedHour = widget.initialTime.hour % 12;
    if (selectedHour == 0) selectedHour = 12;
    selectedMinute = widget.initialTime.minute;
    selectedPeriod = widget.initialTime.hour >= 12 ? 1 : 0;

    hourController = FixedExtentScrollController(initialItem: selectedHour - 1);
    minuteController = FixedExtentScrollController(initialItem: selectedMinute);
    periodController = FixedExtentScrollController(initialItem: selectedPeriod);
  }

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    periodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Time',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20.h),
            Container(
              height: 200.h,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  // Hours
                  Expanded(
                    child: ListWheelScrollView.useDelegate(
                      controller: hourController,
                      itemExtent: 40.h,
                      physics: const FixedExtentScrollPhysics(),
                      childDelegate: ListWheelChildBuilderDelegate(
                        builder: (context, index) {
                          final hour = index + 1;
                          final isSelected =
                              hourController.selectedItem == index;
                          return Center(
                            child: Text(
                              hour.toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontSize: isSelected ? 24.sp : 16.sp,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? AppColors.secondaryColor
                                    : Colors.grey[600],
                              ),
                            ),
                          );
                        },
                        childCount: 12,
                      ),
                      onSelectedItemChanged: (index) {
                        setState(() {
                          selectedHour = index + 1;
                        });
                      },
                    ),
                  ),
                  // Separator
                  Text(
                    ':',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Minutes
                  Expanded(
                    child: ListWheelScrollView.useDelegate(
                      controller: minuteController,
                      itemExtent: 40.h,
                      physics: const FixedExtentScrollPhysics(),
                      childDelegate: ListWheelChildBuilderDelegate(
                        builder: (context, index) {
                          final isSelected =
                              minuteController.selectedItem == index;
                          return Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontSize: isSelected ? 24.sp : 16.sp,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? AppColors.secondaryColor
                                    : Colors.grey[600],
                              ),
                            ),
                          );
                        },
                        childCount: 60,
                      ),
                      onSelectedItemChanged: (index) {
                        setState(() {
                          selectedMinute = index;
                        });
                      },
                    ),
                  ),
                  // AM/PM
                  Expanded(
                    child: ListWheelScrollView.useDelegate(
                      controller: periodController,
                      itemExtent: 40.h,
                      physics: const FixedExtentScrollPhysics(),
                      childDelegate: ListWheelChildBuilderDelegate(
                        builder: (context, index) {
                          final periods = ['AM', 'PM'];
                          final isSelected =
                              periodController.selectedItem == index;
                          return Center(
                            child: Text(
                              periods[index],
                              style: TextStyle(
                                fontSize: isSelected ? 24.sp : 16.sp,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? AppColors.secondaryColor
                                    : Colors.grey[600],
                              ),
                            ),
                          );
                        },
                        childCount: 2,
                      ),
                      onSelectedItemChanged: (index) {
                        setState(() {
                          selectedPeriod = index;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'CANCEL',
                    style: TextStyle(
                      color: AppColors.secondaryColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                TextButton(
                  onPressed: () {
                    int hour = selectedHour;
                    if (selectedPeriod == 1 && hour != 12) {
                      hour += 12;
                    } else if (selectedPeriod == 0 && hour == 12) {
                      hour = 0;
                    }
                    final timeOfDay = TimeOfDay(
                      hour: hour,
                      minute: selectedMinute,
                    );
                    Navigator.pop(context, timeOfDay);
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(
                      color: AppColors.secondaryColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
