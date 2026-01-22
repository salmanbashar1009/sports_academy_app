import 'package:bikelog_strive_app/app/modules/sports/match/views/match_view.dart';
import 'package:flutter/material.dart';

import 'match_tab_slider.dart';

class TabViewMatches extends StatelessWidget {
  const TabViewMatches({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const MatchTabSlider(),
        const SizedBox(height: 12),
        const TabContent(),
      ],
    );
  }
}