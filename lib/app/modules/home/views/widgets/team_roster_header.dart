import 'package:bikelog_strive_app/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';

class TeamRosterHeader extends StatelessWidget {
  const TeamRosterHeader({
    super.key, required this.controller,
  });

  final HomeController controller ;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        children: [
          Text(
            '👥 Team Roster',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          Spacer(),
          Obx(
                  () => Container(
                  height: 35.h,
                  width: 138.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99.r),
                    border: Border.all(
                      color: Color(0xFFE5E7EB),
                      width: 1.w,
                    ),
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                        focusColor: AppColors.secondaryColor,
                        dropdownMenuTheme: DropdownMenuThemeData(
                            menuStyle: MenuStyle(
                              padding: WidgetStateProperty.all(EdgeInsets.zero),
                              elevation: WidgetStateProperty.all(2),
                              shape: WidgetStateProperty.all(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                            )
                        )

                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedPosition.value,
                        isExpanded: true,
                        menuWidth: 150.w,
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        dropdownColor: Colors.white,
                        icon: Icon(Icons.keyboard_arrow_down, color: AppColors.greyColor),
                        focusColor: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),

                        selectedItemBuilder: (BuildContext context) {
                          return controller.positions.map((String item) {
                            return Container(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                item,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Color(0xFF0A0A0A),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            );
                          }).toList();
                        },
                        items: controller.positions.map((String item) {

                          final bool isSelected = item == controller.selectedPosition.value;
                          return DropdownMenuItem<String>(
                            value: item,
                            child: Text(
                              item,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color:  isSelected ? Colors.white : AppColors.textColor,
                                fontWeight: FontWeight.w500 ,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value){
                          controller.selectedPosition.value = value!;
                        },
                      ),
                    ),
                  ),
                )
          )
        ],
      ),
    );
  }
}
