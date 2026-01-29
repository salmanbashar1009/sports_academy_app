import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/constants/app_colors.dart';

class CustomHourPicker extends StatefulWidget {
  final int initialHours;

  const CustomHourPicker({Key? key, this.initialHours = 24}) : super(key: key);

  @override
  State<CustomHourPicker> createState() => _CustomHourPickerState();
}

class _CustomHourPickerState extends State<CustomHourPicker> {
  late FixedExtentScrollController hourController;
  late int selectedHours;

  @override
  void initState() {
    super.initState();
    selectedHours = widget.initialHours.clamp(0, 24);
    hourController = FixedExtentScrollController(initialItem: selectedHours);
  }

  @override
  void dispose() {
    hourController.dispose();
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
              'Select Hours',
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
              child: ListWheelScrollView.useDelegate(
                controller: hourController,
                itemExtent: 50.h,
                physics: const FixedExtentScrollPhysics(),
                childDelegate: ListWheelChildBuilderDelegate(
                  builder: (context, index) {
                    final isSelected = hourController.selectedItem == index;
                    return Center(
                      child: Text(
                        '${index.toString().padLeft(2, '0')} h',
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
                  childCount: 25, // 0-24 hours
                ),
                onSelectedItemChanged: (index) {
                  setState(() {
                    selectedHours = index;
                  });
                },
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
                    Navigator.pop(context, selectedHours);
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
