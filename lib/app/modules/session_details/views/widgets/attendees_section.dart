import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_details/controllers/session_details_controller.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/attendee_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';


class AttendeesSection extends StatelessWidget {
  const AttendeesSection({super.key, required this.controller});

  final SessionDetailsController controller;


  @override
  Widget build(BuildContext context) {
    return  Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Players Attending',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w500,color: AppColors.textColor),
        ),
        SizedBox(height: 8.h,),
        Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Color(0xFFFFD6A7).withAlpha(128)),
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
             Color(0xFFFFD6A6).withAlpha(78),
              Color(0xFFFFF9F5)
            ]),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 16.r,
                spreadRadius: 0,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            // spacing: 0,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text(
                    'Attendees',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Color(0xFF0F1724),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24.r),
                        color: AppColors.primaryColor
                    ),
                    child: TextButton.icon(
                      onPressed: controller.viewAllAttendees,
                      icon:  Icon(
                        Icons.group_outlined,
                        color: Color(0xFF1E546E),
                        size: 20.r
                      ),
                      label:  Text(
                        'View all',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Color(0xFF1E546E)
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h,),
              Container(
                height: 1.h,
                color: AppColors.primaryColor,
              ),
              Obx(() => GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 0.7,
                ),
                itemCount: controller.attendees.length,
                itemBuilder: (context, index) {
                  return FittedBox(
                    child: AttendeeAvatar(
                      attendee: controller.attendees[index],
                    ),
                  );
                },
              )),
            ],
          ),
        ),
      ],
    );
  }
}


