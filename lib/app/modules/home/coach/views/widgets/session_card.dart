

import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/session_card_button_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../data/models/home/session_model.dart';
import '../../controllers/home_controller.dart';
import 'session_icon.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({super.key,required this.session,required this.index,required this.controller});

  final Session session;
  final int index;
  final HomeController controller;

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
        children: [
          Row(
            spacing: 16.w,
            children: [
              SessionIcon(type: session.type),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w,vertical: 3.h),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Text(
                  session.type,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp
                  ),
                ),
              ),
              Column(
                children: [
                  Text(
                    session.dateTime,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              SizedBox(
                width: 90.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(session.location, style: const TextStyle(fontSize: 14)),
                    Text(
                      "Coach: ${session.coach}",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height:20.h),
          SessionCardButtonRow(sessionIndex: index, controller: controller)
        ],
      ),
    );
  }

}
