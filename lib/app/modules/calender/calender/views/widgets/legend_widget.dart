import 'package:flutter/material.dart';

class LegendWidget extends StatelessWidget {
  const LegendWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildLegendItem(const Color(0xFF4CAF50), 'Training'),
        const SizedBox(width: 60),
        _buildLegendItem(const Color(0xFF2196F3), 'Match'),
        const SizedBox(width: 60),
        _buildLegendItem(const Color(0xFFFFC107), 'Gym'),
      ],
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
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }
}