import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/utils.dart';

class QuickFiltersWidget extends StatelessWidget {
  // final VoidCallback? onAllPlayersPressed;
  // final VoidCallback? onForwardsPressed;
  // final VoidCallback? onDefendersPressed;

  const QuickFiltersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.h, vertical: 24.h),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFFFD6A7).withAlpha(128)),
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF9F5), Color(0xFFFFE5D9).withAlpha(78)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 4, bottom: 16),
            child: Text(
              'Quick Filters',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          _buildFilterButton(
            context: context,
            label: 'All Players',
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          _buildFilterButton(
            context: context,
            label: 'Forwards',
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          _buildFilterButton(
            context: context,
            label: 'Defenders',
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton({
    required BuildContext context,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Utils.primaryButton(
        context: context,
        title: label,
        backgroundColor: Color(0xFFFFD6A7),
        textColor: Colors.black,
        fontSize: 14.sp,
        radius: 6.r,
        height: 40.h,
        borderColor: Colors.transparent,
        onTap: onPressed,
      ),
    );
  }
}
