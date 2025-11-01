import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          width: double.infinity,
          height: 290.h,
          decoration: BoxDecoration(
            color: AppColors.secondaryColor,
            image: DecorationImage(
              image: AssetImage(AppImages.bgCircle),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Utils.buildAppBarTitle(
          context: context,
          title: 'Profile',
          icon: Icons.bathroom_outlined,
          textColor: AppColors.primaryColor,
        ),
        Positioned(
          top: 220.h,
          left: 20.w,
          right: 20.w,
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            shadowColor: Colors.black.withAlpha(13),
            color: AppColors.primaryColor,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 60.h),
                  Text(
                    'Coach',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Jason Lee',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.greyColor,
                    ),
                  ),
                  SizedBox(height: 48.h),
                  buildInfoTile(context: context, title: 'Email',valueText: 'jason.lee@email.com'),
                  buildInfoTile(context: context, title: 'Sport',valueText: 'Hurling'),
                  buildInfoTile(context: context, title: 'Approval',),
                  buildInfoTile(context: context, title: 'Subscription',),
                  buildInfoTile(context: context, title: 'Change Password',),
                  buildInfoTile(context: context, title: 'Email',valueText: 'jason.lee@email.com'),
                  SizedBox(height: 44.h),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 175.h,
          left: 0,
          right: 0,
          child: Container(
            width: 95.w,
            height: 95.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryColor,
                width: 1.15.w,
              ),
              image: DecorationImage(
                image: AssetImage(AppImages.onboardingThird),
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 2.r,
                  offset: Offset(0, 1),
                  spreadRadius: -1,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 245.h,
          left: MediaQuery.of(context).size.width / 2 - 32.w,
          right: MediaQuery.of(context).size.width / 2 - 90.w,
          child: Container(
            width: 32.w,
            height: 32.h,
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.topCenter,
                colors: [Color(0xFF2F7FA6), Color(0xFF1E546E)],
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.edit_outlined, color: Color(0xFF6C757D)),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildInfoTile({
    required BuildContext context,
    required String title,
    String? valueText,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.greyColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          valueText != null ? Text(
            valueText,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w400),
          ) : GestureDetector(child: Icon(Icons.arrow_forward_ios_outlined,size: 14.r,color: Colors.black.withAlpha(178),),),
        ],
      ),
    );
  }
}




// class ProfileView extends GetView<ProfileController> {
//   const ProfileView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // --------------------------------------------------------------
//     // 1. CustomScrollView → SliverAppBar (fixed) + scrollable body
//     // --------------------------------------------------------------
//     return Scaffold(
//       body: CustomScrollView(
//         slivers: [
//           // ────── Fixed AppBar (back + title + shield icon) ──────
//           SliverAppBar(
//             backgroundColor: AppColors.secondaryColor,
//             pinned: true,
//             elevation: 0,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
//               onPressed: () => Get.back(),
//             ),
//             title: Text(
//               'Profile',
//               style: TextStyle(
//                 color: AppColors.primaryColor,
//                 fontSize: 20.sp,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             actions: [
//               Padding(
//                 padding: EdgeInsets.only(right: 16.w),
//                 child: Image.asset(
//                   AppImages.shieldIcon, // <-- your shield icon asset
//                   width: 24.w,
//                   height: 24.h,
//                 ),
//               ),
//             ],
//             flexibleSpace: FlexibleSpaceBar(
//               background: Container(
//                 decoration: BoxDecoration(
//                   color: AppColors.secondaryColor,
//                   image: DecorationImage(
//                     image: AssetImage(AppImages.bgCircle),
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             ),
//             expandedHeight: 120.h,
//           ),
//
//           // ────── Scrollable content ──────
//           SliverToBoxAdapter(
//             child: Stack(
//               children: [
//                 // ────── White Card (starts a little below the avatar) ──────
//                 Padding(
//                   padding: EdgeInsets.only(top: 70.h), // space for avatar
//                   child: Card(
//                     elevation: 8,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(24.r),
//                     ),
//                     margin: EdgeInsets.symmetric(horizontal: 20.w),
//                     color: AppColors.primaryColor,
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 20.w),
//                       child: Column(
//                         children: [
//                           // ---- Name & role (under avatar) ----
//                           SizedBox(height: 70.h),
//                           Text(
//                             'Coach',
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .titleMedium
//                                 ?.copyWith(fontWeight: FontWeight.w600),
//                           ),
//                           Text(
//                             'Jason Lee',
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .bodyLarge
//                                 ?.copyWith(
//                               fontWeight: FontWeight.w500,
//                               color: AppColors.greyColor,
//                             ),
//                           ),
//                           SizedBox(height: 32.h),
//
//                           // ---- Info tiles ----
//                           _infoTile(context, 'Email', 'jason.lee@email.com'),
//                           _infoTile(context, 'Sport', 'Hurling'),
//                           _infoTile(context, 'Approval', null),
//                           _infoTile(context, 'Subscription', 'Active'),
//                           _infoTile(context, 'Change Password', null),
//                           _infoTile(context, 'Terms of Service', null),
//                           _infoTile(context, 'Privacy Policy', null),
//
//                           // ---- Logout row (red icon) ----
//                           Container(
//                             margin: EdgeInsets.only(top: 8.h, bottom: 24.h),
//                             padding: EdgeInsets.symmetric(
//                                 horizontal: 12.w, vertical: 12.h),
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(8.r),
//                               border: Border.all(color: AppColors.greyColor),
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(Icons.logout, color: Colors.red, size: 20.r),
//                                 SizedBox(width: 12.w),
//                                 Text(
//                                   'Logout',
//                                   style: Theme.of(context)
//                                       .textTheme
//                                       .bodyLarge
//                                       ?.copyWith(
//                                     fontWeight: FontWeight.w600,
//                                     color: Colors.red,
//                                   ),
//                                 ),
//                                 const Spacer(),
//                                 Icon(Icons.arrow_forward_ios_outlined,
//                                     size: 14.r,
//                                     color: Colors.black.withOpacity(0.7)),
//                               ],
//                             ),
//                           ),
//
//                           // ---- Action buttons ----
//                           _actionButton(
//                             context,
//                             'Edit Account',
//                             AppColors.secondaryColor,
//                             Colors.white,
//                                 () {},
//                           ),
//                           SizedBox(height: 12.h),
//                           _actionButton(
//                             context,
//                             'Invite Members',
//                             const Color(0xFFFFC107),
//                             Colors.black,
//                                 () {},
//                           ),
//                           SizedBox(height: 12.h),
//                           _actionButton(
//                             context,
//                             'Archive Season',
//                             Colors.white,
//                             AppColors.secondaryColor,
//                                 () {},
//                             border: true,
//                           ),
//                           SizedBox(height: 32.h),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 // ────── Avatar (centered on top of the card) ──────
//                 Positioned(
//                   top: 0,
//                   left: 0,
//                   right: 0,
//                   child: Center(
//                     child: Stack(
//                       children: [
//                         // Avatar image
//                         Container(
//                           width: 110.w,
//                           height: 110.h,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: AppColors.primaryColor,
//                               width: 2.w,
//                             ),
//                             image: DecorationImage(
//                               image: AssetImage(AppImages.onboardingThird),
//                               fit: BoxFit.cover,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.15),
//                                 blurRadius: 8.r,
//                                 offset: const Offset(0, 4),
//                               ),
//                             ],
//                           ),
//                         ),
//                         // Edit pencil button
//                         Positioned(
//                           right: 0,
//                           bottom: 0,
//                           child: Container(
//                             width: 32.w,
//                             height: 32.h,
//                             padding: EdgeInsets.all(2.w),
//                             decoration: const BoxDecoration(
//                               shape: BoxShape.circle,
//                               gradient: LinearGradient(
//                                 begin: Alignment.topCenter,
//                                 end: Alignment.bottomCenter,
//                                 colors: [Color(0xFF2F7FA6), Color(0xFF1E546E)],
//                               ),
//                             ),
//                             child: Container(
//                               decoration: const BoxDecoration(
//                                 color: AppColors.primaryColor,
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Icon(
//                                 Icons.edit_outlined,
//                                 color: Color(0xFF6C757D),
//                                 size: 16.r,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ────── Helper: info tile (with optional right text) ──────
//   Widget _infoTile(BuildContext ctx, String title, String? value) {
//     return Container(
//       margin: EdgeInsets.only(bottom: 12.h),
//       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(8.r),
//         border: Border.all(color: AppColors.greyColor),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           value != null
//               ? Text(
//             value,
//             style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
//               fontWeight: FontWeight.w400,
//             ),
//           )
//               : Icon(
//             Icons.arrow_forward_ios_outlined,
//             size: 14.r,
//             color: Colors.black.withOpacity(0.7),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ────── Helper: action button ──────
//   Widget _actionButton(
//       BuildContext ctx,
//       String label,
//       Color bg,
//       Color fg,
//       VoidCallback onTap, {
//         bool border = false,
//       }) {
//     return SizedBox(
//       width: double.infinity,
//       height: 48.h,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: bg,
//           foregroundColor: fg,
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(24.r),
//             side: border
//                 ? BorderSide(color: AppColors.secondaryColor, width: 1.5.w)
//                 : BorderSide.none,
//           ),
//         ),
//         onPressed: onTap,
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: 16.sp,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }
// }
