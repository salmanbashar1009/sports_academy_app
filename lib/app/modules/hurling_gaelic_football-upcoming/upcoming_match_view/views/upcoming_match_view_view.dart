import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/upcoming_match_view/controllers/upcoming_match_view_controller.dart';
import 'package:bikelog_strive_app/app/shared_widgets/custom_event_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UpcomingMatchviewView extends GetView<UpcomingMatchViewController> {
  const UpcomingMatchviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomEventAppbar(
        onBackPressed: () => Navigator.pop(context),
        title: 'vs Galway Hurling Club',
        showCheckmark: true,
        category: 'Soccer',
        matchType: 'League Match',
        status: 'upcoming',
        dateTime: DateTime(2024, 10, 15, 02, 30),
        location: 'Pearse Stadium',
      ),
      body: Column(
        children: [],
      ),
    );
  }
}
