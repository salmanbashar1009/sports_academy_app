import 'package:bikelog_strive_app/app/modules/edit_profile/controllers/edit_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../profile/controllers/profile_controller.dart';


import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/edit_profile_controller.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/edit_profile_controller.dart';

class EditProfileAvatar extends StatelessWidget {
  const EditProfileAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EditProfileController>();

    return Obx(() {
      final File? localImage = controller.selectedProfileImage.value;
      final String? networkImage =
          controller.userController.currentUser.value?.imageUrl;

      ImageProvider? imageProvider;

      if (localImage != null) {
        imageProvider = FileImage(localImage);
      } else if (networkImage != null && networkImage.isNotEmpty) {
        imageProvider = NetworkImage(networkImage);
      }

      return GestureDetector(
        onTap: controller.pickProfileImage,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            /// -------- AVATAR --------
            CircleAvatar(
              radius: 48.r,
              backgroundColor: Colors.grey.shade300,
              foregroundImage: imageProvider,
              onForegroundImageError:
              imageProvider == null ? null : (_, __) {},
              child: imageProvider == null
                  ? const Icon(
                Icons.person,
                size: 40,
                color: Colors.white,
              )
                  : null,
            ),

            /// -------- EDIT BUTTON --------
            Positioned(
              bottom: -2,
              right: -2,
              child: GestureDetector(
                onTap: controller.pickProfileImage,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}



// class EditProfileAvatar extends StatelessWidget {
//   const EditProfileAvatar({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final editProfileCtrl = Get.find<EditProfileController>();
//     final profileCtrl = Get.find<ProfileController>();
//
//     return Stack(
//       children: [
//         // Avatar part
//         Obx(() {
//           final selectedFile = editProfileCtrl.selectedProfileImage.value;
//           final networkUrl = profileCtrl.currentUser.value?.imageUrl;
//
//           ImageProvider? imageProvider;
//
//           if (selectedFile != null) {
//             imageProvider = FileImage(selectedFile);
//           } else if (networkUrl != null && networkUrl.trim().isNotEmpty) {
//             imageProvider = NetworkImage(networkUrl);
//           }
//
//           return Container(
//             width: 100.w,
//             height: 100.h,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: AppColors.primaryColor,
//                 width: 1.1.w,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withAlpha(28),
//                   blurRadius: 2,
//                   offset: const Offset(0, 1),
//                   spreadRadius: -1,
//                 ),
//               ],
//             ),
//             child: CircleAvatar(
//               backgroundColor: Colors.grey.shade200,
//               foregroundImage: imageProvider,
//               // Important: Provide empty error handler to satisfy assertion
//               // when foregroundImage is null
//               onForegroundImageError: (_, __) {},
//               child: imageProvider == null
//                   ? Icon(
//                 Icons.person,
//                 size: 52.r,
//                 color: AppColors.secondaryColor.withOpacity(0.7),
//               )
//                   : null,
//             ),
//           );
//         }),
//
//         // Edit button
//         Positioned(
//           bottom: 4.h,
//           right: 4.w,
//           child: Material(
//             elevation: 2,
//             shape: const CircleBorder(),
//             color: Colors.transparent,
//             child: Container(
//               width: 36.w,
//               height: 36.h,
//               padding: EdgeInsets.all(2.r),
//               decoration: const BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Color(0xFF2F7FA6),
//                     Color(0xFF1E546E),
//                   ],
//                 ),
//               ),
//               child: GestureDetector(
//                 behavior: HitTestBehavior.opaque,
//                 onTap: () async {
//                   await editProfileCtrl.pickProfileImage();
//                 },
//                 child: Container(
//                   width: double.infinity,
//                   height: double.infinity,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: AppColors.primaryColor
//                   ),
//                   child: Icon(
//                     Icons.edit_outlined,
//                     size: 18.r,
//                     color: Color(0xFF6C757D),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }