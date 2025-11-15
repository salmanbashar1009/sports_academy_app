
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/DatePickerField.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/NotesField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';

import '../controllers/custom_test_modal_sheet_controller.dart';


class CustomModalSheetteamstest extends StatelessWidget {
  final Widget? child;
  final Color backgroundColor;
  final double borderRadius;

  const CustomModalSheetteamstest({
    Key? key,
    this.child,
    this.backgroundColor = Colors.white,
    this.borderRadius = 16.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(borderRadius),
        ),
      ),
      child: child ?? const SizedBox(),
    );
  }
}

// Dropdown items (moved to controller)
final List<String> disciplineItems =
    CustomTestModalSheetController.disciplineItems;
final List<String> testTypeItems = CustomTestModalSheetController.testTypeItems;
final List<String> resultItems = CustomTestModalSheetController.resultItems;

void showCustomModalTeamTest(BuildContext context) {
  Get.lazyPut(() => CustomTestModalSheetController());

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return GetBuilder<CustomTestModalSheetController>(
        builder: (controller) {
          return CustomModalSheetteamstest(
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
                  const SizedBox(height: 8),
                  const Text(
                    'Add Custom Test',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Discipline dropdown
                  Obx(
                        () => Utils.customDropdownContainer(
                      context: context,
                      title: 'Discipline',
                      value: controller.selectedDiscipline.value,
                      items: disciplineItems,
                      onChanged: (String? value) {
                        if (value != null) {
                          controller.updateDiscipline(value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Test Type dropdown
                  Obx(
                        () => Utils.customDropdownContainer(
                      context: context,
                      title: 'Test Type',
                      value: controller.selectedTestType.value,
                      items: testTypeItems,
                      onChanged: (String? value) {
                        if (value != null) {
                          controller.updateTestType(value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Result dropdown
                  Obx(
                        () => Utils.customDropdownContainer(
                      context: context,
                      title: 'Result',
                      value: controller.selectedResult.value,
                      items: resultItems,
                      onChanged: (String? value) {
                        if (value != null) {
                          controller.updateResult(value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Custom DatePickerField
                  DatePickerField(
                    controller: controller.dateController,
                    setState: (VoidCallback fn) {
                      Get.forceAppUpdate();
                    },
                    label: 'Test Date',
                  ),

                  const SizedBox(height: 16),

                  // Custom NotesField
                  NotesField(controller: controller.notesController),

                  const SizedBox(height: 24),

                  // Save button
                  Utils.primaryButton(
                    context: context,
                    backgroundColor: AppColors.secondaryColor,
                    radius: 16.r,
                    title: 'Save result',
                    fontSize: 16.sp,
                    textColor: AppColors.primaryColor,
                    onTap: () {
                      controller.saveTestResult();
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}