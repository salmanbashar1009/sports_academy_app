import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GymSessionInfoCard extends StatelessWidget {
  const GymSessionInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:  EdgeInsets.symmetric(horizontal: 10.w,vertical: 6.h),
      constraints: const BoxConstraints(maxWidth: 600),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.strokeColor),
        borderRadius: BorderRadius.circular(6.r)
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14.h,
        children: [
          _buildInfoRow(context:context, label: 'Date:', value: 'Fri, May 10'),
          _buildInfoRow(context:context, label: 'Time:', value: '9:00 AM'),
          _buildInfoRow(context:context, label: 'Coach:', value:  'Mike Roberts'),
          _buildInfoRow(context:context,label:  'Location:',value:  'Field A, Stadium Complex'),
          _buildInfoRow( context: context, label: 'Duration (minutes):', value:  '45'),
        ],
      ),
    );
  }
  Widget _buildInfoRow({required BuildContext context,required String label,required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style:  Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color:AppColors.greyColor,
            ),
          ),
        ),
      ],
    );
  }
}
