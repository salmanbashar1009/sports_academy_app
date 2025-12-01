import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../controllers/home_controller.dart';
import '../session_icon.dart';
import '../session_type_chip.dart';

class SessionCardPlayer extends StatelessWidget {
  const SessionCardPlayer({super.key, required this.controller, required this.index});

  final HomeController controller;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:  EdgeInsets.only(bottom: 20.h,left: 10.w,right: 10.w),
      padding: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(color: AppColors.strokeColor)
          )
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16.h,
        children: [
          Row(
            children: [
              SessionIcon(type: controller.sessions[index].type),
              SizedBox(width: 20.w,),
              SessionTypeChip(type: controller.sessions[index].type),
              Spacer(),
              Text(controller.sessions[index].dateTime, style: Theme.of(context).textTheme.bodySmall,)
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// avatar stack
              SizedBox(
                height: 36.h,
                width: 130.w,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      child: _buildAvatar('https://i.pravatar.cc/150?img=12'),
                    ),
                    Positioned(
                      left: 25,
                      child: _buildAvatar('https://i.pravatar.cc/150?img=45'),
                    ),
                    Positioned(
                      left: 50,
                      child: _buildAvatar('https://i.pravatar.cc/150?img=47'),
                    ),
                    Positioned(
                      left: 75,
                      child: _buildAvatar('https://i.pravatar.cc/150?img=32'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Field: ${controller.sessions[index].location}',style: Theme.of(context).textTheme.bodySmall),
                    Text('Coach: ${controller.sessions[index].coach}',style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              )
            ],
          ),
          SizedBox(
            height: 40.h,
            child: Row(
              spacing: 24.w,
              children: [
                Utils.primaryButton(
                  context: context,
                  width: 95.w,
                  title: 'View',
                  radius: 8.r,
                  backgroundColor: Color(0xFF008236).withAlpha(51),
                  borderColor: Colors.black.withAlpha(25),
                  textColor: Color(0xFF008236)
                ),
                Expanded(
                  child: Utils.primaryButton(
                    context: context,
                    title: 'View',
                    backgroundColor: Color(0xFF008236).withAlpha(51),
                    borderColor: Colors.black.withAlpha(25),
                    textColor: Color(0xFF008236)
                  ),
                ),
              ],
            ),
          )

        ],
      ),
    );
  }
  Widget _buildAvatar(String imageUrl) {
    return Container(
      width: 36.w,
      height: 36.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class TrainingSessionCard extends StatelessWidget {
  const TrainingSessionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Dumbbell Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB8D8E8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.fitness_center,
                    color: Color(0xFF5A7C8C),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                // Training Label
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBDDF4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Training',
                    style: TextStyle(
                      color: Color(0xFF2C5F7F),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                // Date and Time
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Thu, May 9  •',
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '7:00 PM',
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Avatars Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 50,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    child: _buildAvatar('https://i.pravatar.cc/150?img=12'),
                  ),
                  Positioned(
                    left: 35,
                    child: _buildAvatar('https://i.pravatar.cc/150?img=45'),
                  ),
                  Positioned(
                    left: 70,
                    child: _buildAvatar('https://i.pravatar.cc/150?img=47'),
                  ),
                  Positioned(
                    left: 105,
                    child: _buildAvatar('https://i.pravatar.cc/150?img=32'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Field and Coach Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Field: Community Pitch',
                  style: TextStyle(
                    color: Colors.grey[900],
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Coach: Sarah Johnson',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Buttons Row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // View Button
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4E8D8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'View',
                        style: TextStyle(
                          color: Colors.green[800],
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Mark as Attendance Button
                Expanded(
                  flex: 3,
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4CC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Mark as Attendance',
                            style: TextStyle(
                              color: Colors.grey[900],
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey[900],
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String imageUrl) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}