import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';
import 'add_result_mopdal_sheet.dart';
import 'custom_test_modal_sheet.dart';

class PlayerFitnessOverview extends StatelessWidget {
  const PlayerFitnessOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Fitness Test History',
            textColor: AppColors.primaryColor,
            backgroundColor: AppColors.secondaryColor,
            iconPath: AppIcons.profileHeaderIcon,
            elevation: 0,
          ),
          Expanded(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: Image.asset(
                            'assets/icons/fitness.png',
                            width: 24,
                            height: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Player Fitness Overview',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF3FA9D9),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Fitness Test Cards
                    FitnessTestCard(
                      iconWidget: Image.asset(
                        'assets/icons/beepTest.png',
                        width: 60,
                        height: 60,
                      ),
                      iconColor: const Color(0xFF3FA9D9),
                      title: 'Beep Test - May 2026',
                      subtitle: 'Score: 12.8',
                      percentage: '+2.3%',
                      isPositive: true,
                    ),
                    const SizedBox(height: 16),
                    FitnessTestCard(
                      iconWidget: Image.asset(
                        'assets/icons/sprinta.png',
                        width: 60,
                        height: 60,
                      ),
                      title: 'Sprint - April 2026',
                      subtitle: 'Time: 5.1s',
                      percentage: '-1.2%',
                      isPositive: false,
                    ),
                    const SizedBox(height: 16),
                    FitnessTestCard(
                      iconWidget: Image.asset(
                        'assets/icons/run_icon.png',
                        width: 60,
                        height: 60,
                      ),
                      iconColor: const Color(0xFFFFB74D),
                      title: 'Endurance - March 2026',
                      subtitle: 'Score: 48',
                      percentage: '+6.5%',
                      isPositive: true,
                    ),
                    const SizedBox(height: 24),

                    // ADD FITNESS TEST BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Utils.primaryButton(
                        context: context,
                        backgroundColor: AppColors.secondaryColor,
                        radius: 16.r,
                        title: '+ Add Fitness Test',
                        fontSize: 16.sp,
                        textColor: AppColors.primaryColor,
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => AddResultView(),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ADD CUSTOM TEST BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          showCustomModalTeamTest(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE0E0E0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, color: Colors.black87, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Add Custom Test',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FitnessTestCard extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final String percentage;
  final bool isPositive;
  final Widget? iconWidget;

  const FitnessTestCard({
    super.key,
    this.icon,
    this.iconColor,
    required this.title,
    required this.subtitle,
    required this.percentage,
    required this.isPositive,
    this.iconWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE5D9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child:
                  iconWidget ??
                  (icon != null
                      ? Icon(icon, color: iconColor ?? Colors.black, size: 26)
                      : const SizedBox()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF3FA9D9),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '($percentage)',
                      style: TextStyle(
                        fontSize: 14,
                        color: isPositive
                            ? const Color(0xFF10B981)
                            : const Color(0xFFE57373),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
