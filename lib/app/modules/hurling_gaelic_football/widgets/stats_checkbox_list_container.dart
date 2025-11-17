// ignore_for_file: unused_element
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/completed_match/views/tab/completed_match_utils/stat_item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatsListContainer extends StatefulWidget {
  final Function(List<String>)? onStatsSelected;
  final List<String>? initialSelectedStats;

  const StatsListContainer({
    super.key,
    this.onStatsSelected,
    this.initialSelectedStats,
  });

  @override
  State<StatsListContainer> createState() => _StatsListContainerState();
}

class _StatsListContainerState extends State<StatsListContainer> {
  late List<StatItem1> stats; // Changed from StatItem1 to StatItem

  @override
  void initState() {
    super.initState();
    stats = [
      StatItem1(label: 'Goals'),
      StatItem1(label: 'Assists'),
      StatItem1(label: 'Tackles'),
      StatItem1(label: 'Points Scored'),
      StatItem1(label: 'Lost Possession'),
      StatItem1(label: 'Wides'),
      StatItem1(label: 'Turnovers Won'),
      StatItem1(label: 'Puckouts Won'),
      StatItem1(label: 'Possessions'),
      StatItem1(label: 'Frees Conceded'),
      StatItem1(label: 'Work Rate'),
      StatItem1(label: 'Minutes Played'),
      StatItem1(label: 'Frees Taken'),
      StatItem1(label: 'Frees Won'),
      StatItem1(label: 'Yellow Cards'),
      StatItem1(label: 'Red Cards'),
    ];
  }

  void _toggleCheckbox(int index) {
    setState(() {
      stats[index] = StatItem1(
        label: stats[index].label,
        isChecked: !stats[index].isChecked,
        value: stats[index].value,
        isStarred: stats[index].isStarred,
      );
    });
  }

  void _handleAddStats() {
    final selectedStats = stats
        .where((stat) => stat.isChecked)
        .map((stat) => stat.label)
        .toList();

    debugPrint('Selected stats: $selectedStats');

    // Call the callback if provided
    widget.onStatsSelected?.call(selectedStats);

    // Close the dropdown after selection
    Navigator.of(context).pop(selectedStats);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 320),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      padding: EdgeInsets.all(20.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Stats List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.length,
            separatorBuilder: (context, index) => SizedBox(height: 16.h),
            itemBuilder: (context, index) {
              final stat = stats[index];
              return GestureDetector(
                onTap: () => _toggleCheckbox(index),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        stat.label,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    _buildCheckbox(stat.isChecked),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: 16.h),
          // Add Stats Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleAddStats,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF2F7FA6),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Add Stats',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckbox(bool isChecked) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isChecked ? const Color(0xFF2F7FA6) : Colors.white,
        border: Border.all(
          color: isChecked ? const Color(0xFF2F7FA6) : const Color(0xFF6C7278),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: isChecked
          ? Icon(Icons.check, size: 16.r, color: Colors.white)
          : null,
    );
  }
}