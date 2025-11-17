import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';

class CompletedMatchDetailsStats extends StatelessWidget {
  const CompletedMatchDetailsStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        children: [
          Row(
            children: [
              Utils.primaryButton(
                context: context,
                onTap: () {},
                backgroundColor: AppColors.secondaryColor,
                child: Row(
                  children: [
                    Image.asset(
                      'assets/icons/target_board.png',
                      width: 16,
                      height: 16,
                      color: AppColors.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Team Stats',
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
