import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ExercisesSelectionContainer extends StatelessWidget {
  ExercisesSelectionContainer({super.key});

  final SessionFormController controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Exercises (Multi-select)',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.greyColor,
              ),
        ),
        SizedBox(height: 10.h),
        Container(
           width: double.infinity,
           padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
           decoration: BoxDecoration(
             borderRadius: BorderRadius.circular(10.r),
             border: Border.all(color: AppColors.strokeColor),
           ),
           child: Obx(
             () => Wrap(
               spacing: 8.w,
               runSpacing: 8.h,
               children: controller.exercisesList.map((exercise) {
                 final isSelected =
                     controller.selectedExercises.contains(exercise);
                 return GestureDetector(
                   onTap: () => controller.toggleExercise(exercise),
                   child: Container(
                     padding:
                         EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                     decoration: BoxDecoration(
                       color: isSelected ? const Color(0xFFD8D8D8) : Color(0xFFD8D8D8).withAlpha(80),
                       borderRadius: BorderRadius.circular(4.r),
                     ),
                     child: Text(
                       exercise,
                       style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                             color: isSelected ? Colors.black : AppColors.greyColor,
                             fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                           ),
                     ),
                   ),
                 );
               }).toList(),
             ),
           ),
         ),
      ],
    );
  }
}
