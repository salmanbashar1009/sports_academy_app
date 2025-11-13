import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/analytics_controller.dart';



class AnalyticsToggleButtonWidget extends StatelessWidget {
  final AnalyticsController controller;

  const AnalyticsToggleButtonWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
      height: 45,
      width: 250,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF3D7B9F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => controller.isOverview.value = true,
              child: Container(
                decoration: BoxDecoration(
                  color: controller.isOverview.value
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                alignment: Alignment.center,
                child: Text(
                  'OverView',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: controller.isOverview.value
                        ? const Color(0xFF2B5A6F)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: ()=> controller.isOverview.value = false,
              child: Container(
                decoration: BoxDecoration(
                  color: !controller.isOverview.value
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Individual',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: !controller.isOverview.value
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