// // ignore_for_file: use_super_parameters
//
// import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
// import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
//
// class SportsDropdown extends StatelessWidget {
//
//    SportsDropdown({
//     Key? key,
//   }) : super(key: key);
//
//   final ProfileController controller = Get.put(ProfileController());
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => Get.bottomSheet(
//         Container(
//           width: double.infinity,
//           padding: EdgeInsets.symmetric(horizontal:  20.w, vertical: 32.h),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(
//               top: Radius.circular(16.r),
//             ),
//           ),
//           child: Column(
//             spacing: 10.h,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               'Hurling',
//               'Football',
//               'Rugby',
//             ].map((sport) => GestureDetector(
//               onTap: (){
//                Get.back();
//                 controller.navigateToSportsPage(sport);
//               },
//               child: Container(
//                   alignment: Alignment.center,
//                   width:double.infinity,
//                   height: 46.h,
//                   decoration: BoxDecoration(
//                       color: AppColors.secondaryColor,
//                       borderRadius: BorderRadius.circular(10.r)
//                   ),
//                   child: Text(sport,style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                       color: AppColors.primaryColor
//                   ),)),
//             )).toList(),
//           ),
//         ),
//       ),
//       child: Container(
//         height: 48.h,
//         decoration: BoxDecoration(
//           border: Border.all(color: const Color.fromARGB(255, 0, 0, 0)),
//           borderRadius: BorderRadius.circular(8.r),
//         ),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Sports',
//               style: Theme.of(
//                 context,
//               ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
//             ),
//             Icon(
//               Icons.keyboard_arrow_down,
//               color: Color(0xFF000000).withAlpha(178),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
