import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class DateOfBirth extends StatelessWidget {
  const DateOfBirth({super.key, required this.controller});

  final SignUpController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date of Birth',
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: AppColors.greyColor),
        ),

        GestureDetector(
          onTap: () async {
            FocusScope.of(context).unfocus(); // Keyboard hide

            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: DateTime(2000),
              firstDate: DateTime(1950),
              lastDate: DateTime.now(),
            );

            if (picked != null) {
              // ✅ Store in YYYY-MM-DD format for easy parsing
              controller.dateOfBirthController.text =
              "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
            }
          },

          child: AbsorbPointer(
            child: Utils.customTextField(
              context: context,
              icon: Icons.calendar_month,
              hintText: 'yyyy-mm-dd',
              controller: controller.dateOfBirthController,
              onChanged: (value){
                debugPrint('\n\n========== $value');
                controller.calculateAge(value);
              }
            ),
          ),
        ),
      ],
    );
  }
}