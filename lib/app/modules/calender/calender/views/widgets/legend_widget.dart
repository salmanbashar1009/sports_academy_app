import 'package:flutter/material.dart';

class LegendWidget extends StatelessWidget {
  final Map<String, Color> sessionTypes;

  const LegendWidget({
    super.key,
    this.sessionTypes = const {
      'Training': Color(0xFF4CAF50),
      'Match': Color(0xFF2196F3),
      'Gym': Color(0xFFFFC107),
      'Recovery': Color(0xFF9C27B0),
    },
  });

  @override
  Widget build(BuildContext context) {
    if (sessionTypes.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(sessionTypes.length, (index) {
          final entry = sessionTypes.entries.toList()[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index < sessionTypes.length - 1 ? 40 : 0,
            ),
            child: _buildLegendItem(entry.value, entry.key),
          );
        }),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
      ],
    );
  }
}
