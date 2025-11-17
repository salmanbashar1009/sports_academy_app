import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class YesNoToggleController extends GetxController {
  final isYes = false.obs; // false = "No", true = "Yes"

  void setSelection(bool value) {
    isYes.value = value;
  }

  void toggleSelection() {
    isYes.value = !isYes.value;
  }
}

class YesNoToggleSwitch extends StatelessWidget {
  final YesNoToggleController controller;
  final Function(bool)? onChanged;
  final Color backgroundColor;
  final Color textColor;

  const YesNoToggleSwitch({
    super.key,
    required this.controller,
    this.onChanged,
    this.backgroundColor = const Color(0xFF2B6B8F),
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        height: 36.h,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Yes Button
            Expanded(
              flex: controller.isYes.value ? 6 : 4,
              child: GestureDetector(
                onTap: () {
                  controller.setSelection(true);
                  onChanged?.call(true);
                },
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: controller.isYes.value
                        ? Colors.white
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Yes',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: controller.isYes.value
                          ? backgroundColor
                          : textColor,
                    ),
                  ),
                ),
              ),
            ),
            // No Button
            Expanded(
              flex: !controller.isYes.value ? 6 : 4,
              child: GestureDetector(
                onTap: () {
                  controller.setSelection(false);
                  onChanged?.call(false);
                },
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: !controller.isYes.value
                        ? Colors.white
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'No',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: controller.isYes.value
                          ? textColor
                          : backgroundColor ,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}