// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/shared_widgets/available_players_widget.dart';
import 'package:bikelog_strive_app/app/shared_widgets/player_widget.dart';
import 'package:bikelog_strive_app/app/shared_widgets/reserve_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class LineoutTab extends StatelessWidget {
  const LineoutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final players = [
      Player(
        name: 'Alex',
        number: 9,
        imageUrl: 'https://i.pravatar.cc/150?img=1',
      ),
      Player(
        name: 'Brian',
        number: 10,
        imageUrl: 'https://i.pravatar.cc/150?img=2',
      ),
      Player(
        name: 'Carlos',
        number: 11,
        imageUrl: 'https://i.pravatar.cc/150?img=3',
      ),
      Player(
        name: 'Diana',
        number: 6,
        imageUrl: 'https://i.pravatar.cc/150?img=4',
      ),
      Player(
        name: 'Ethan',
        number: 7,
        imageUrl: 'https://i.pravatar.cc/150?img=5',
      ),
      Player(
        name: 'Fatima',
        number: 8,
        imageUrl: 'https://i.pravatar.cc/150?img=6',
      ),
      Player(
        name: 'Gabriel',
        number: 2,
        imageUrl: 'https://i.pravatar.cc/150?img=7',
      ),
      Player(
        name: 'Hannah',
        number: 3,
        imageUrl: 'https://i.pravatar.cc/150?img=8',
      ),
      Player(
        name: 'Ivan',
        number: 4,
        imageUrl: 'https://i.pravatar.cc/150?img=9',
      ),
      Player(
        name: 'Ivan2',
        number: 1,
        imageUrl: 'https://i.pravatar.cc/150?img=12',
      ),
      Player(
        name: 'Jasmine',
        number: 5,
        imageUrl: 'https://i.pravatar.cc/150?img=10',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AvailablePlayersWidget(
            players: players,
            onPlayerTap: (player) {
              debugPrint('Tapped: ${player.name}');
            },
          ),

          SizedBox(height: 20),

          //Player Field formation area
          Container(
            width: double.infinity,
            height: 500.h, // ← Increase/decrease this for more/less height
            decoration: BoxDecoration(
              color: Colors.green[700],
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Stack(
              children: [
                // Field lines
                _buildFieldLines(),

                // Goalkeeper (1)
                PlayerWidget(
                  top: 20.h,
                  left: 50.w,
                  right: 50.w,
                  number: '1',
                  // imageUrl: 'https://i.pravatar.cc/150?img=1',
                  // isAsset: false,
                ),
                
                // Defense Line (4 players)
                PlayerWidget(
                  top: 90.h,
                  left: 30.w,
                  number: '2',
                  // imageUrl: 'https://i.pravatar.cc/150?img=2',
                  // isAsset: false,
                ),
                PlayerWidget(
                  top: 100.h,
                  left: 100.w,
                  number: '3',
                  // imageUrl: 'https://i.pravatar.cc/150?img=3',
                  // isAsset: false,
                ),
                PlayerWidget(
                  top: 100.h,
                  right: 100.w,
                  number: '4',
                  // imageUrl: 'https://i.pravatar.cc/150?img=4',
                  // isAsset: false,
                ),
                PlayerWidget(
                  top: 90.h,
                  right: 30.w,
                  number: '5',
                  imageUrl: 'https://i.pravatar.cc/150?img=5',
                  isAsset: false,
                ),

                // Midfield Line (3 players)
                PlayerWidget(
                  top: 200.h,
                  left: 30.w,
                  number: '6',
                  imageUrl: 'https://i.pravatar.cc/150?img=6',
                  isAsset: false,
                ),
                PlayerWidget(
                  top: 225.h,
                  left: 60.w,
                  right: 50.w,
                  number: '7',
                  imageUrl: 'https://i.pravatar.cc/150?img=7',
                  isAsset: false,
                ),
                PlayerWidget(
                  top: 200.h,
                  right: 30.w,
                  number: '8',
                  imageUrl: 'https://i.pravatar.cc/150?img=8',
                  isAsset: false,
                ),

                // Forward/Striker Line (3 players)
                PlayerWidget(
                  top: 320.h,
                  left: 30.w,
                  number: '9',
                  imageUrl: 'https://i.pravatar.cc/150?img=9',
                  isAsset: false,
                ),
                PlayerWidget(
                  top: 350.h,
                  left: 50.w,
                  right: 50.w,
                  number: '10',
                  imageUrl: 'https://i.pravatar.cc/150?img=10',
                  isAsset: false,
                ),
                PlayerWidget(
                  top: 320.h,
                  right: 30.w,
                  number: '11',
                  imageUrl: 'https://i.pravatar.cc/150?img=11',
                  isAsset: false,
                ),
              ],
            ),
          ),

          //fomation
          SizedBox(height: 20),
          Center(
            child: Text(
              'Reserv Branch\'s',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              ReserveCard(onTap: () {}),
              SizedBox(width: 16.w),
              ReserveCard(onTap: () {}),
              SizedBox(width: 16.w),
              ReserveCard(onTap: () {}),
            ],
          ),
          SizedBox(height: 20.h),

          Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(10.r),
            child: Utils.primaryButton(
              context: context,
              backgroundColor: AppColors.completedMatchInfoIcon,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.save_outlined, color: AppColors.primaryColor),
                  SizedBox(width: 8.w),
                  Text(
                    'Confirm Lineout',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              onTap: () {},
            ),
          ),

          SizedBox(height: 10),

          Utils.primaryButton(
            context: context,
            backgroundColor: AppColors.primaryColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_outline_rounded, color: AppColors.textColor),
                SizedBox(width: 8.w),
                Text(
                  'Confirm Lineout',
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            onTap: () {},
          ),

          SizedBox(height: 10),

          Utils.primaryButton(
            context: context,
            backgroundColor: AppColors.tertiaryColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/send.svg',
                  color: AppColors.textColor,
                  height: 18.h,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Publish Lineout',
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            onTap: () {},
          ),

          SizedBox(height: 20.h),

          Center(
            child: Text(
              "Drag attending players to jersey slots. Only attending players shown.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.greyColor, fontSize: 16.sp),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildFieldLines() {
  return Center(
    child: Image.asset(
      'assets/game_pitch/hurling.png', // Replace with your image path
      fit: BoxFit.contain,
      height: 480.h,
    ),
  );
}


