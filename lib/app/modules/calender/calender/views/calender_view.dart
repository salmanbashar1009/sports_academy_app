import 'package:flutter/material.dart';

import '../../../../core/services/storage_service/storage_service.dart';
import 'team_calender_view.dart';
import 'player_calender_view.dart';
import 'parent_calender_view.dart';

class CalenderView extends StatelessWidget {
  const CalenderView({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final role = storage.userRole.toLowerCase();

    if (role == 'player') {
      return PlayerCalenderView();
    } else if (role == 'parent') {
      return ParentCalenderView();
    }

    // Default to team calendar for admin/coach and unknown roles
    return TeamCalenderView();
  }
}
