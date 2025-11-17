import 'package:flutter/material.dart';

class ToggleButtonTeam extends StatelessWidget {
  final bool isMonthView;              // condition এখানেই নেবে
  final ValueChanged<bool> onChanged;  // tap করলে parent-এ value পাঠাবে

  const ToggleButtonTeam({
    super.key,
    required this.isMonthView,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: 300,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF3D7B9F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // ---------------- Month Button ----------------
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(true),     // true → Month
              child: Container(
                decoration: BoxDecoration(
                  color: isMonthView ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Team',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isMonthView
                        ? const Color(0xFF2B5A6F)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),

          // ---------------- Week Button ----------------
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(false),    // false → Week
              child: Container(
                decoration: BoxDecoration(
                  color: !isMonthView ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Leaderboard',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: !isMonthView
                        ? const Color(0xFF2B5A6F)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
