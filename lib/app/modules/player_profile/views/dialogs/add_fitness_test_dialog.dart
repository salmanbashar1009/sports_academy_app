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
  late TextEditingController scoreController;
  late TextEditingController noteController;
  late TextEditingController customDisciplineController;
  late TextEditingController customTestTypeController;
  late GlobalKey<FormState> formKey;
  late DateTime selectedDate;
  String? selectedDiscipline;
  String? selectedTestType;

  final List<String> disciplines = [
    'Speed',
    'Agility',
    'Power',
    'Strength',
    'Aerobic / Repeat Sprint',
    'Flexibility / Mobility',
    'Body Composition',
    'Monitoring',
    'Aerobic / Endurance',
    'Custom',
  ];

  final Map<String, List<String>> testTypesByDiscipline = {
    'Speed': [
      '5m Sprint',
      '10m Sprint',
      '20m Sprint',
      '30m Sprint',
      '40m Sprint',
      '50m Sprint',
      '100m Sprint',
    ],
    'Agility': [
      'Illinois Agility Test',
      '505 Agility Test',
      'Pro Agility (5-10-5) Test',
      'GAA Agility Grid',
    ],
    'Power': [
      'Countermovement Jump (CMJ)',
      'Vertical Jump',
      'Standing Broad Jump / Long Jump',
      'Medicine Ball Throw',
    ],
    'Strength': [
      '1RM Squat',
      '1RM Bench Press',
      '1RM Trap Bar Deadlift',
      'Isometric Mid-Thigh Pull',
    ],
    'Aerobic / Repeat Sprint': [
      'Yo-Yo Intermittent Recovery Test Level 1',
      'Yo-Yo Intermittent Recovery Test Level 2',
      'Repeated Sprint Ability Test',
      'Sprint Interval Test',
    ],
    'Flexibility / Mobility': [
      'Sit & Reach Test',
      'Overhead Squat',
      'Shoulder Flexibility Test',
    ],
    'Body Composition': [
      'Skinfold / Body Fat %',
      'DEXA Scan',
      'Bioelectrical Impedance',
    ],
    'Monitoring': [
      'GPS Load / Total Distance',
      'Heart Rate Recovery Test',
      'Plank Hold (Core Stability)',
      'RPE (Rate of Perceived Exertion)',
    ],
    'Aerobic / Endurance': [
      'Beep Test (Multi-Stage Shuttle Run)',
      '12-Minute Cooper Run',
      'Bronco Test',
      'Pacer Test',
    ],
    'Custom': ['Custom Test Type'],
  };

  @override
  void initState() {
    super.initState();
    scoreController = TextEditingController();
    noteController = TextEditingController();
    customDisciplineController = TextEditingController();
    customTestTypeController = TextEditingController();
    formKey = GlobalKey<FormState>();
    selectedDate = DateTime.now();
    selectedDiscipline = null;
    selectedTestType = null;
  }

  @override
  void dispose() {
    scoreController.dispose();
    noteController.dispose();
    customDisciplineController.dispose();
    customTestTypeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      backgroundColor: Colors.white,
      elevation: 0,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add Results',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w800,
                      fontSize: 24.sp,
                      color: AppColors.textColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 20.sp,
                        color: AppColors.textColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 28.h),
              // Form
              Form(
                key: formKey,
                child: Column(
                  children: [
                    // Discipline Dropdown
                    _buildDropdownField(
                      label: 'Discipline',
                      value: selectedDiscipline,
                      items: disciplines,
                      onChanged: (value) {
                        setState(() {
                          selectedDiscipline = value;
                          selectedTestType = null;
                        });
                      },
                      hintText: 'Select Discipline',
                    ),
                    SizedBox(height: 18.h),
                    // Custom Discipline Input
                    if (selectedDiscipline == 'Custom')
                      _buildTextField(
                        label: 'Custom Discipline',
                        controller: customDisciplineController,
                        hintText: 'Enter custom discipline',
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Custom discipline is required';
                          }
                          return null;
                        },
                      ),
                    if (selectedDiscipline == 'Custom') SizedBox(height: 18.h),
                    // Custom Test Type Input
                    if (selectedDiscipline == 'Custom')
                      _buildTextField(
                        label: 'Custom Test Type',
                        controller: customTestTypeController,
                        hintText: 'Enter custom test type',
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Custom test type is required';
                          }
                          return null;
                        },
                      ),
                    if (selectedDiscipline == 'Custom') SizedBox(height: 18.h),
                    // Test Type Dropdown (only show for non-custom disciplines)
                    if (selectedDiscipline != null &&
                        selectedDiscipline != 'Custom')
                      _buildDropdownField(
                        label: 'Test Type',
                        value: selectedTestType,
                        items: testTypesByDiscipline[selectedDiscipline] ?? [],
                        onChanged: (value) {
                          setState(() {
                            selectedTestType = value;
                          });
                        },
                        hintText: 'Select Test Type',
                      ),
                    if (selectedDiscipline != null) SizedBox(height: 18.h),
                    // Result Field
                    _buildTextField(
                      label: 'Result',
                      controller: scoreController,
                      hintText: 'Enter result',
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Result is required';
                        }
                        if (double.tryParse(value!) == null) {
                          return 'Result must be a number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 18.h),
                    // Test Date Field
                    _buildDateField(),
                    SizedBox(height: 18.h),
                    // Notes Field
                    _buildTextField(
                      label: 'Notes(Optional)',
                      controller: noteController,
                      hintText: 'add any notes...',
                      maxLines: 3,
                    ),
                    SizedBox(height: 28.h),
                    // Save Button
                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF2F7FA6),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          onPressed: widget.controller.isAddingFitnessTest.value
                              ? null
                              : _handleAddFitnessTest,
                          child: widget.controller.isAddingFitnessTest.value
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Save Result',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16.sp,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required String hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          height: 50.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: Color(0xFFE0E0E0), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              hint: Text(
                hintText,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14.sp,
                  color: Color(0xFFBDBDBD),
                ),
              ),
              value: value,
              isExpanded: true,
              dropdownColor: Colors.white,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF2F7FA6),
                size: 20.sp,
              ),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14.sp,
                      color: AppColors.textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
    int? maxLines,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines ?? 1,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14.sp,
              color: Color(0xFFBDBDBD),
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: Color(0xFF2F7FA6), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 12.h,
            ),
          ),
          validator: validator,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14.sp,
            color: AppColors.textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Test Date',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 8.h),
        GestureDetector(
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
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: Color(0xFFE0E0E0), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDateShort(selectedDate),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textColor,
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  size: 18.sp,
                  color: Color(0xFF2F7FA6),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleAddFitnessTest() async {
    if (formKey.currentState?.validate() ?? false) {
      if (selectedDiscipline == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select Discipline'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate custom inputs if Custom is selected
      if (selectedDiscipline == 'Custom') {
        if (customDisciplineController.text.isEmpty ||
            customTestTypeController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please enter custom discipline and test type'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      } else if (selectedTestType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select Test Type'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Use custom values or selected values
      final disciplineToSave = selectedDiscipline == 'Custom'
          ? customDisciplineController.text
          : selectedDiscipline!;
      final testTypeToSave = selectedDiscipline == 'Custom'
          ? customTestTypeController.text
          : selectedTestType!;

      final success = await widget.controller.addFitnessTestResult(
        discipline: disciplineToSave,
        testName: testTypeToSave,
        score: double.parse(scoreController.text),
        date: selectedDate.toIso8601String(),
        note: noteController.text,
      );

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fitness test result added successfully!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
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

  String _formatDateShort(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
