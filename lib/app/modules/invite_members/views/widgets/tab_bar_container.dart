import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TabBarContainer extends StatefulWidget {
  const TabBarContainer({super.key});

  @override
  State<TabBarContainer> createState() => _TabBarContainerState();
}

class _TabBarContainerState extends State<TabBarContainer> {

  int _selectedIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return  Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF6C7278),
            width: 2.h,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTab(
              title: 'Invite Admin',
              index: 0,
              isSelected: _selectedIndex == 0,
            ),
          ),

          Expanded(
            child: _buildTab(
              title: 'Invite Player',
              index: 1,
              isSelected: _selectedIndex == 1,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildTab({
    required String title,
    required int index,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _onTabSelected(index),
      child: Container(
        padding:  EdgeInsets.symmetric(vertical: 8.r),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondaryColor.withAlpha(25) : Colors.transparent,
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(

            fontWeight: FontWeight.w500,
            color: isSelected ? Color(0xFF1E546E) : AppColors.greyColor,
          ),
        ),
      ),
    );
  }
}
