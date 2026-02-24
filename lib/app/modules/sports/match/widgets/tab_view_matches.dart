import 'package:bikelog_strive_app/app/modules/sports/match/views/match_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'match_tab_slider.dart';

class TabViewMatches extends StatelessWidget {
  final bool? showViewAll;

  const TabViewMatches({super.key, this.showViewAll});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(height: 16.h),
          const MatchTabSlider(),
          SizedBox(height: 12.h),
          TabContent(showViewAll: showViewAll ?? false),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}
