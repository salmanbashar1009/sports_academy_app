import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/home/views/widgets/pending_approvals_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../controllers/home_controller.dart';

class PendingApprovalsPendingSection extends StatelessWidget {
   PendingApprovalsPendingSection({super.key,} );

  final controller = Get.put(HomeController());


  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: AppColors.primaryColor,
      child: Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Column(
          children: [
            PendingApprovalsHeader(controller: controller),
            SizedBox(height: 8.h),
            Obx(() {
              final approvals = controller.approvals;
              if (approvals.isEmpty) {
                return Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    'No pending approvals',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.approvals.length,
                itemBuilder: (context, index) {
                  final approval = controller.approvals[index];

                  return Container(
                    margin: EdgeInsets.only(
                      left: 10.w,
                      right: 10.w,
                      bottom: 15.h,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(16.r),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFF9F5),
                          Color(0xFFFFE5D9).withAlpha(78),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5.h,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Utils.primaryButton(
                              context: context,
                              width: 85.w,
                              height: 30.h,
                              radius: 100.r,
                              gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFA8D5B0),
                                    Color(0xFFD4EDDA)
                                  ]),
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle_outline,color: Color(0xFF0D542B),size: 16.r,),
                                    Text('Approve',style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Color(0xFF0D542B)
                                    ),)

                                  ]
                              ),
                            onTap: (){
                                controller.approveItem(index);
                            }
                          ),
                        ),
                        Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              height: 35.h,
                              width: 35.h,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.primaryColor,
                                  width: 2.w,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(25),
                                    spreadRadius: 0.5,
                                    blurRadius: 3,
                                    offset: Offset(1, 2),
                                  ),
                                ],
                                image: DecorationImage(
                                  image: AssetImage(AppImages.onboardingFourth),
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8.w,
                                    children: [
                                      Text(
                                        approval.name,
                                        style: Theme.of(context).textTheme.bodyLarge
                                            ?.copyWith(color: Color(0xFF101828)),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 8.w,vertical: 3.h),
                                        decoration: BoxDecoration(
                                          color: Color(0xFF2F7FA6).withAlpha(52),
                                          borderRadius: BorderRadius.circular(99.r),
                                        ),
                                        child: Text(
                                          approval.role,
                                          style: Theme.of(context).textTheme.bodySmall
                                              ?.copyWith(color: Color(0xFF1C4E66),fontSize: 10.sp),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    approval.email,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: Color(0xFF6A7282)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Utils.primaryButton(
                              context: context,
                              width: 85.w,
                              height: 30.h,
                              radius: 100.r,
                              borderColor: Color(0xFFFFC9C9),
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.cancel_outlined,color: Color(0xFFE62644),size: 16.r,),
                                    Text('Reject',style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Color(0xFFE62644)
                                    ),)

                                  ]
                              ),
                            onTap: (){
                                controller.rejectItem(index);
                            }
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
