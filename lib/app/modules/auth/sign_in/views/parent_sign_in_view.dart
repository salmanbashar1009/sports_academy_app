// import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
// import 'package:bikelog_strive_app/app/core/utils/utils.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
//
// class ParentSignInView extends StatefulWidget {
//   const ParentSignInView({super.key});
//
//   @override
//   State<ParentSignInView> createState() => _ParentSignInViewState();
// }
//
// class _ParentSignInViewState extends State<ParentSignInView> {
//   final TextEditingController inviteTokenController = TextEditingController();
//   final RxBool isLoading = false.obs;
//
//   @override
//   void dispose() {
//     inviteTokenController.dispose();
//     super.dispose();
//   }
//
//   void _handleSignIn() async {
//     final token = inviteTokenController.text.trim();
//
//     if (token.isEmpty) {
//       Get.snackbar(
//         'Error',
//         'Please enter an invite link or token',
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: Colors.red.shade400,
//         colorText: Colors.white,
//       );
//       return;
//     }
//
//     try {
//       isLoading.value = true;
//       // Implement API call to validate token and sign in parent
//       // For now, just simulate delay
//       await Future.delayed(const Duration(seconds: 2));
//
//       Get.snackbar(
//         'Success',
//         'Signed in successfully',
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: Colors.green.shade400,
//         colorText: Colors.white,
//       );
//
//       // Navigate to home page after successful sign-in
//       // Get.offAllNamed(Routes.home);
//     } catch (e) {
//       Get.snackbar(
//         'Error',
//         'Invalid token or link',
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: Colors.red.shade400,
//         colorText: Colors.white,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         surfaceTintColor: Colors.transparent,
//         leading: Utils.backButton(context: context),
//       ),
//       body: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 24.w),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               /// sign in page header
//               Text(
//                 'Parent Sign In',
//                 style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               SizedBox(height: 8.h),
//               Text(
//                 'Enter your invite link to access your child\'s account',
//                 style: Theme.of(
//                   context,
//                 ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
//               ),
//               SizedBox(height: 32.h),
//               Text(
//                 'Invite Link or Token',
//                 style: Theme.of(
//                   context,
//                 ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
//               ),
//               SizedBox(height: 8.h),
//               Utils.customTextField(
//                 context: context,
//                 icon: Icons.key_outlined,
//                 hintText: 'Paste your invite link or token',
//                 onChanged: (value) {
//                   inviteTokenController.text = value;
//                 },
//               ),
//               SizedBox(height: 12.h),
//               Obx(
//                 () => Utils.primaryButton(
//                   context: context,
//                   title: isLoading.value ? "Signing in..." : "Sign In",
//                   backgroundColor: AppColors.tertiaryColor,
//                   textColor: AppColors.textColor,
//                   isLoading: isLoading,
//                   onTap: _handleSignIn,
//                 ),
//               ),
//               SizedBox(height: 56.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
