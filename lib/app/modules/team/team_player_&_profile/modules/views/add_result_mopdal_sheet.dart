import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/DatePickerField.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/NotesField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';

import '../controllers/add_result_controller.dart';

class AddResultView extends StatelessWidget {
  const AddResultView({Key? key}) : super(key: key); // Removed parameter

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddResultController>(
      init: AddResultController(),
      builder: (controller) {
        return Container(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(16.0),
            ),
          ),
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
                      onPressed: () {
                        controller.clearForm();
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Add Fitness Test Result',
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
                    items: controller.disciplineItems,
                    onChanged: controller.updateDiscipline,
                  ),
                ),
                const SizedBox(height: 16),

                // Test Type dropdown
                Obx(
                      () => Utils.customDropdownContainer(
                    context: context,
                    title: 'Test Type',
                    value: controller.selectedTestType.value,
                    items: controller.testTypeItems,
                    onChanged: controller.updateTestType,
                  ),
                ),
                const SizedBox(height: 16),

                // Result dropdown
                Obx(
                      () => Utils.customDropdownContainer(
                    context: context,
                    title: 'Result',
                    value: controller.selectedResult.value,
                    items: controller.resultItems,
                    onChanged: controller.updateResult,
                  ),
                ),
                const SizedBox(height: 16),

                // Custom DatePickerField widget
                DatePickerField(
                  controller: controller.dateController,
                  label: 'Date',
                  setState: (void Function() p1) {},
                ),

                const SizedBox(height: 16),

                // Custom NotesField widget
                NotesField(controller: controller.notesController),

                const SizedBox(height: 24),

                // Submit button
                Utils.primaryButton(
                  context: context,
                  backgroundColor: AppColors.secondaryColor,
                  radius: 16.r,
                  title: 'Save result',
                  fontSize: 16.sp,
                  textColor: AppColors.primaryColor,
                  onTap: controller.saveResult,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
