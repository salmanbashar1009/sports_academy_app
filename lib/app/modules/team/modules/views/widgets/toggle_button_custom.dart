import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../calender/calender/controllers/calender_controller.dart';



class ToggleButtonWidgetteam extends StatelessWidget {
  final CalenderController controller;

  const ToggleButtonWidgetteam({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
      height: 45,
      width: 200,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF3D7B9F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => controller.setViewMode(true),
              child: Container(
                decoration: BoxDecoration(
                  color: controller.isMonthView.value
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Month',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: controller.isMonthView.value
                        ? const Color(0xFF2B5A6F)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => controller.setViewMode(false),
              child: Container(
                decoration: BoxDecoration(
                  color: !controller.isMonthView.value
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Week',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: !controller.isMonthView.value
                        ? const Color(0xFF2B5A6F)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }
}