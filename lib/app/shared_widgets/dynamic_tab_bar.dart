// Reusable Dynamic TabBar Widget

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DynamicTabBar extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final Function(int) onTabChanged;
  final Color selectedColor;
  final Color unselectedColor;
  final Color indicatorColor;
  final double indicatorHeight;
  final TextStyle? selectedTextStyle;
  final TextStyle? unselectedTextStyle;
  final double? height;

  const DynamicTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabChanged,
    this.selectedColor = const Color(0xFF2F7FA6),
    this.unselectedColor = const Color(0xFF6F6F6F),
    this.indicatorColor = const Color(0xFF2F7FA6),
    this.indicatorHeight = 2,
    this.selectedTextStyle,
    this.unselectedTextStyle,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(tabs.length, (index) {
        final isSelected = selectedIndex == index;

        return Expanded(
          child: GestureDetector(
            onTap: () => onTabChanged(index),
            child: Container(
              height: height,
              alignment: Alignment.center,
              margin: EdgeInsets.zero,
              decoration: BoxDecoration(
                color: isSelected
                    ? indicatorColor.withAlpha(28)
                    : Colors.transparent,
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? indicatorColor
                        : Color(0xFF6F6F6F).withAlpha(153),
                    width: indicatorHeight.w,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                tabs[index],
                textAlign: TextAlign.center,
                style: isSelected
                    ? (selectedTextStyle ??
                          TextStyle(
                            color: selectedColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ))
                    : (unselectedTextStyle ??
                          TextStyle(
                            color: unselectedColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          )),
              ),
            ),
          ),
        );
      }),
    );
  }
}
