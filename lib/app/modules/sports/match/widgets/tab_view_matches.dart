import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/views/match_view.dart';
import 'package:flutter/material.dart';

import 'match_tab_slider.dart';

class TabViewMatches extends StatelessWidget {
  final bool? showViewAll;

  const TabViewMatches({super.key, this.showViewAll});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            const MatchTabSlider(),
            const SizedBox(height: 12),
            TabContent(showViewAll: showViewAll ?? false),
          ],
        ),
      ),
    );
  }
}
