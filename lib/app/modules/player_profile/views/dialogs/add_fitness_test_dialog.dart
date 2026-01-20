import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../controllers/player_profile_controller.dart';
import '../../../../core/constants/app_colors.dart';

class AddFitnessTestDialog extends StatefulWidget {
  final PlayerProfileController controller;

  const AddFitnessTestDialog({super.key, required this.controller});

  @override
  State<AddFitnessTestDialog> createState() => _AddFitnessTestDialogState();
}

class _AddFitnessTestDialogState extends State<AddFitnessTestDialog> {
  late TextEditingController disciplineController;
  late TextEditingController testNameController;
  late TextEditingController scoreController;
  late TextEditingController noteController;
  late GlobalKey<FormState> formKey;
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    disciplineController = TextEditingController();
    testNameController = TextEditingController();
    scoreController = TextEditingController();
    noteController = TextEditingController();
    formKey = GlobalKey<FormState>();
    selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    disciplineController.dispose();
    testNameController.dispose();
    scoreController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Add Fitness Test Result',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          fontSize: 18.sp,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 16.h),
              _buildDisciplineField(),
              SizedBox(height: 12.h),
              _buildTestNameField(),
              SizedBox(height: 12.h),
              _buildScoreField(),
              SizedBox(height: 12.h),
              _buildDateField(),
              SizedBox(height: 12.h),
              _buildNoteField(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(fontFamily: 'Poppins', color: Colors.grey),
          ),
        ),
        Obx(
          () => ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: widget.controller.isAddingFitnessTest.value
                ? null
                : _handleAddFitnessTest,
            child: widget.controller.isAddingFitnessTest.value
                ? SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: const CircularProgressIndicator(color: Colors.white),
                  )
                : Text(
                    'Add',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildDisciplineField() {
    return TextFormField(
      controller: disciplineController,
      decoration: InputDecoration(
        labelText: 'Discipline',
        labelStyle: TextStyle(fontFamily: 'Poppins'),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      ),
      validator: (value) {
        if (value?.isEmpty ?? true) {
          return 'Discipline is required';
        }
        return null;
      },
    );
  }

  Widget _buildTestNameField() {
    return TextFormField(
      controller: testNameController,
      decoration: InputDecoration(
        labelText: 'Test Name',
        labelStyle: TextStyle(fontFamily: 'Poppins'),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      ),
      validator: (value) {
        if (value?.isEmpty ?? true) {
          return 'Test Name is required';
        }
        return null;
      },
    );
  }

  Widget _buildScoreField() {
    return TextFormField(
      controller: scoreController,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: 'Score',
        labelStyle: TextStyle(fontFamily: 'Poppins'),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      ),
      validator: (value) {
        if (value?.isEmpty ?? true) {
          return 'Score is required';
        }
        if (double.tryParse(value!) == null) {
          return 'Score must be a number';
        }
        return null;
      },
    );
  }

  Widget _buildDateField() {
    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (picked != null && picked != selectedDate) {
              setState(() => selectedDate = picked);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(selectedDate),
                  style: TextStyle(fontFamily: 'Poppins'),
                ),
                Icon(Icons.calendar_today, size: 20.r),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoteField() {
    return TextFormField(
      controller: noteController,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: 'Note (Optional)',
        labelStyle: TextStyle(fontFamily: 'Poppins'),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      ),
    );
  }

  Future<void> _handleAddFitnessTest() async {
    if (formKey.currentState?.validate() ?? false) {
      final success = await widget.controller.addFitnessTestResult(
        discipline: disciplineController.text,
        testName: testNameController.text,
        score: double.parse(scoreController.text),
        date: selectedDate.toIso8601String(),
        note: noteController.text,
      );

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Fitness test result added successfully!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.controller.errorMessage.value),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
