import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';


class LoginWithSocialMediaBar extends StatelessWidget {
  const LoginWithSocialMediaBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Utils.primaryButton(
              context: context,
              onTap: (){},
              radius: 10.r,
              child: Row(
                spacing: 10.w,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(AppIcons.googleIcon,fit: BoxFit.contain,width: 18.w,height: 18.h,),
                  Text('Google',style: Theme.of(context).textTheme.titleSmall)
                ],
              )
          ),
        ),
        // SizedBox(width: 16),
        // Expanded(
        //   child: Utils.primaryButton(
        //       context: context,
        //       onTap: (){},
        //       radius: 10.r,
        //       child: Row(
        //         spacing: 10.w,
        //         mainAxisAlignment: MainAxisAlignment.center,
        //         children: [
        //           Image.asset(AppIcons.facebookIcon,fit: BoxFit.contain,width: 18.w,height: 18.h,),
        //           Text('FaceBook',style: Theme.of(context).textTheme.titleSmall)
        //         ],
        //       )
        //   ),
        // ),
      ],
    );
  }
}
