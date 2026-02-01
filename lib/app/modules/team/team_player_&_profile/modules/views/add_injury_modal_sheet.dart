import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/DatePickerField.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/NotesField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../controllers/Injury_Modal_Controller.dart';

class CustomModalSheetTeamsInjury extends StatelessWidget {
  final Widget? child;
  final Color backgroundColor;
  final double borderRadius;

  const CustomModalSheetTeamsInjury({
    super.key,
    this.child,
    this.backgroundColor = Colors.white,
    this.borderRadius = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 16.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(borderRadius)),
      ),
      child: child ?? const SizedBox(),
    );
  }
}

class InjuryModalView extends StatefulWidget {
  const InjuryModalView({super.key});

  @override
  State<InjuryModalView> createState() => _InjuryModalViewState();
}

class _InjuryModalViewState extends State<InjuryModalView> {
  late InjuryController controller;
  late TextEditingController dateController;
  late TextEditingController returnDateController;
  late TextEditingController notesController;

  @override
  void initState() {
    super.initState();
    controller = Get.put(InjuryController());
    dateController = TextEditingController();
    returnDateController = TextEditingController();
    notesController = TextEditingController();
  }

  @override
  void dispose() {
    dateController.dispose();
    returnDateController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomModalSheetTeamsInjury(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Close button
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              'Add Injuries',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 18.h),

            // Discipline dropdown
            Obx(() {
              return Utils.customDropdownContainer(
                context: context,
                title: 'Injury',
                value:
                    controller.selectedDiscipline.value ??
                    controller.disciplineItems[0],
                items: controller.disciplineItems,
                onChanged: controller.updateDiscipline,
              );
            }),
            SizedBox(height: 16.h),

            // Date of Injury Picker
            DatePickerField(
              controller: dateController,
              setState: (VoidCallback callback) {
                setState(() {
                  callback();
                  controller.updateInjuryDate(dateController.text);
                });
              },
              label: 'Date of Injury',
            ),
            SizedBox(height: 16.h),

            // Return to Training Date Picker
            DatePickerField(
              controller: returnDateController,
              setState: (VoidCallback callback) {
                setState(() {
                  callback();
                  controller.updateReturnToTrainingDate(
                    returnDateController.text,
                  );
                });
              },
              label: 'Return to Training',
            ),
            SizedBox(height: 16.h),

            // Notes Field
            //NotesField(controller: controller.notesController),
            NotesField(controller: controller.notesController),
            SizedBox(height: 24.h),

            // Submit button
            Obx(() {
              return Utils.primaryButton(
                context: context,
                backgroundColor: AppColors.secondaryColor,
                radius: 16.r,
                title: controller.isLoading.value ? 'Saving...' : 'Save result',
                fontSize: 16.sp,
                textColor: AppColors.primaryColor,
                onTap: controller.isLoading.value
                    ? null
                    : controller.saveInjury,
              );
            }),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

// Function to show the injury modal
void showCustomModalTeamsInjury(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const InjuryModalView(),
  );
}
