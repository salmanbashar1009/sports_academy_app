import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/attendees_section.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/session_details_button_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';
import '../../controllers/session_details_controller.dart';
import 'media_section.dart';

class MatchSessionInfoCard extends StatelessWidget {
   MatchSessionInfoCard({super.key});

  final SessionDetailsController controller = Get.find<SessionDetailsController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 30.h,
      children: [
        Container(
          padding:  EdgeInsets.symmetric(horizontal: 10.w,vertical: 7.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: AppColors.strokeColor)
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Teams and Score
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTeam(context: context, logo: AppImages.onboardingThird,name:  'Blue Hawks'),
                   Text(
                    '0-0',
                     style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor
                  ),
                  ),
                  _buildTeam( context: context,logo: AppImages.onboardingThird,name:  'Red City'),
                ],
              ),
               SizedBox(height: 20.h),
              const Divider(color: Color(0xFFE6EEF8),),
               SizedBox(height: 16.h),
              // Match Details
              _buildDetail(context: context, label: 'Date:', value:  'Fri, May 10, 9:00 AM'),
              _buildDetail(context: context, label: 'Coach:', value:  'Mike Roberts'),
              _buildDetail(context: context, label: 'Location:', value: 'Field A, Stadium Complex'),
              _buildDetail(context: context, label:  'Competition:',value:  'League'),
              _buildDetail(context: context, label: 'Opponent:', value:  'Tiger'),
            ],
          ),
        ),
        AttendeesSection(controller: controller,),
        Utils.customTextFieldWithLabel(
            context: context,
            title: 'Notes/Instruction',
            textColor: AppColors.textColor,
            maxLine: 4,
            hintText: 'No Attachments yet...',
            radius: 6.r
        ),
        MediaSection(),
        SessionDetailsButtonRow(),
      ],
    );
  }

  Widget _buildTeam({required BuildContext context, required String logo, required String name}) {
    return Column(
      children: [
        Container(
          width: 36.w,
          height: 32.h,
          decoration:BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              image: DecorationImage(image: AssetImage(logo),fit: BoxFit.cover)
          ),
        ),

         SizedBox(height:8.h),
        Text(
          name,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textColor
          ),
        ),
      ],
    );
  }

  Widget _buildDetail({required BuildContext context, required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style:  Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textColor
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style:  Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                color: AppColors.greyColor
              ),
            ),
          ),
        ],
      ),
    );
  }
}