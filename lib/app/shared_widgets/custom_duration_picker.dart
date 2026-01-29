import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/constants/app_colors.dart';

class CustomDurationPicker extends StatefulWidget {
  final int initialHours;
  final int initialMinutes;

  const CustomDurationPicker({
    Key? key,
    this.initialHours = 1,
    this.initialMinutes = 0,
  }) : super(key: key);

  @override
  State<CustomDurationPicker> createState() => _CustomDurationPickerState();
}

class _CustomDurationPickerState extends State<CustomDurationPicker> {
  late FixedExtentScrollController hourController;
  late FixedExtentScrollController minuteController;
  late int selectedHours;
  late int selectedMinutes;

  @override
  void initState() {
    super.initState();
    selectedHours = widget.initialHours.clamp(0, 12);
    selectedMinutes = widget.initialMinutes;
    hourController = FixedExtentScrollController(initialItem: selectedHours);
    minuteController = FixedExtentScrollController(
      initialItem: selectedMinutes,
    );
  }

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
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
              'Select Duration',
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
                      itemExtent: 50.h,
                      physics: const FixedExtentScrollPhysics(),
                      childDelegate: ListWheelChildBuilderDelegate(
                        builder: (context, index) {
                          final isSelected =
                              hourController.selectedItem == index;
                          return Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontSize: isSelected ? 28.sp : 18.sp,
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
                        childCount: 13,
                      ),
                      onSelectedItemChanged: (index) {
                        setState(() {
                          selectedHours = index;
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Text(
                      'h',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  // Minutes
                  Expanded(
                    child: ListWheelScrollView.useDelegate(
                      controller: minuteController,
                      itemExtent: 50.h,
                      physics: const FixedExtentScrollPhysics(),
                      childDelegate: ListWheelChildBuilderDelegate(
                        builder: (context, index) {
                          final isSelected =
                              minuteController.selectedItem == index;
                          return Center(
                            child: Text(
                              '${index.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: isSelected ? 28.sp : 18.sp,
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
                          selectedMinutes = index;
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Text(
                      'm',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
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
                    final totalMinutes = selectedHours * 60 + selectedMinutes;
                    Navigator.pop(context, totalMinutes);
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
