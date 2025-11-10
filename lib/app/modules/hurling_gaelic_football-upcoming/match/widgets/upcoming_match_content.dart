// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football-upcoming/match/widgets/completed_match_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UpcomingMatchContent extends StatelessWidget {
  const UpcomingMatchContent({super.key});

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
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              CompletedMatchCard(
                clubName: 'Galway Hurling Club',
                statusLabel: 'upcoming',
                statusColor: AppColors.gradientStart.withOpacity(0.2),
                dateLabel: 'Wed, Oct 8 at 15:00',
                locationLabel: 'Old Trafford Stadium',
                categoryLabel: 'Hurling - League',
                onEdit: () {
                  // handle edit
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Edit tapped')));
                },
                onView: () {
                  // handle view
                  Get.toNamed('/upcoming-match-view');
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('View tapped')));
                },
                leadingIcon: Icons
                    .sports_baseball, // swap to custom icon/asset if desired
              ),
              SizedBox(height: 15),
              CompletedMatchCard(
                clubName: 'Galway Hurling Club',
                statusLabel: 'upcoming',
                statusColor: AppColors.gradientStart.withOpacity(0.2),
                dateLabel: 'Wed, Oct 8 at 15:00',
                locationLabel: 'Old Trafford Stadium',
                categoryLabel: 'Hurling - League',
                onEdit: () {
                  // handle edit
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Edit tapped')));
                },
                onView: () {
                  // handle view
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('View tapped')));
                },
                leadingIcon: Icons
                    .sports_baseball, // swap to custom icon/asset if desired
              ),
              SizedBox(height: 15),
              CompletedMatchCard(
                clubName: 'Galway Hurling Club',
                statusLabel: 'upcoming',
                statusColor: AppColors.gradientStart.withOpacity(0.2),
                dateLabel: 'Wed, Oct 8 at 15:00',
                locationLabel: 'Old Trafford Stadium',
                categoryLabel: 'Hurling - League',
                onEdit: () {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Edit tapped')));
                },
                onView: () {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('View tapped')));
                },
                leadingIcon: Icons
                    .sports_baseball, // swap to custom icon/asset if desired
              ),
            ],
          ),
        ),
      ),
    );
  }
}
