import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class DynamicTabBarChat extends StatelessWidget {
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

  const DynamicTabBarChat({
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
      children: List.generate(
        tabs.length,
            (index) {
          final isSelected = selectedIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTabChanged(index),
              child: Container(
                height: height,
                alignment: Alignment.center,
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
                padding: EdgeInsets.symmetric(vertical: 4.h),

                // ✅ AutoSizeText ensures proper vertical centering
                child: Center(
                  child: AutoSizeText(
                    tabs[index],
                    maxLines: 1,
                    minFontSize: 8,
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.center,
                    style: isSelected
                        ? (selectedTextStyle ??
                        Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                          color: selectedColor,
                          fontWeight: FontWeight.w500,
                        ))
                        : (unselectedTextStyle ??
                        Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                          color: unselectedColor,
                          fontWeight: FontWeight.w500,
                        )),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
