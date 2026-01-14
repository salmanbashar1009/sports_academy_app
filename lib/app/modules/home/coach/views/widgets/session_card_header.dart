import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';


class SessionCardHeader extends StatelessWidget {
  const SessionCardHeader({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Row(
                children: [
                  Text('🗓️ ',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(
                        fontSize: 35.sp,
                        fontWeight: FontWeight.w600,
                      )),
                  Text(
                    'Upcoming\nSessions',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                ],
              ),
              Spacer(),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View all',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(
                      fontSize: 14.sp,
                        fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          Text(
            'This Week',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(
              fontWeight: FontWeight.w500,
              color: Color(0xFF79573F),
            ),
          ),
        ],
      ),
    );
  }
}
