import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../controllers/player_profile_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/urls/urls.dart';

class EditFitnessTestDialog extends StatefulWidget {
  final PlayerProfileController controller;
  final dynamic testData;
  final String profileId;
  final VoidCallback? onSuccess;

  const EditFitnessTestDialog({
    super.key,
    required this.controller,
    required this.testData,
    required this.profileId,
    this.onSuccess,
  });

  @override
  State<EditFitnessTestDialog> createState() => _EditFitnessTestDialogState();
}

class _EditFitnessTestDialogState extends State<EditFitnessTestDialog> {
  late TextEditingController scoreController;
  late TextEditingController noteController;
  late TextEditingController customDisciplineController;
  late TextEditingController customTestTypeController;
  late GlobalKey<FormState> formKey;
  late DateTime selectedDate;
  String? selectedDiscipline;
  String? selectedTestType;
  bool isLoading = false;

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

    // Initialize with existing data
    _initializeFormData();
  }

  void _initializeFormData() {
    final testData = widget.testData;

    scoreController.text = testData['score']?.toString() ?? '';
    noteController.text = testData['note']?.toString() ?? '';
    selectedDiscipline = testData['discipline']?.toString();
    selectedTestType = testData['testName']?.toString();

    // Parse date
    try {
      if (testData['date'] != null) {
        selectedDate = DateTime.parse(testData['date'].toString());
      } else {
        selectedDate = DateTime.now();
      }
    } catch (e) {
      selectedDate = DateTime.now();
    }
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        padding: EdgeInsets.all(20.w),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edit Fitness Test',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          size: 20.sp,
                          color: AppColors.textColor,
                        ),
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
                    if (selectedDiscipline != null &&
                        selectedDiscipline != 'Custom')
                      SizedBox(height: 18.h),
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
                        if (double.tryParse(value ?? '') == null) {
                          return 'Result must be a valid number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 18.h),
                    // Date Picker
                    _buildDatePickerField(context),
                    SizedBox(height: 18.h),
                    // Notes Field
                    _buildTextField(
                      label: 'Notes (Optional)',
                      controller: noteController,
                      hintText: 'Add any notes',
                      maxLines: 3,
                    ),
                    SizedBox(height: 28.h),
                    // Buttons
                    Row(
                      children: [
                        Expanded(child: _buildCancelButton()),
                        SizedBox(width: 12.w),
                        Expanded(child: _buildSaveButton()),
                      ],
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
    required Function(String?) onChanged,
    required String hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8.r),
            color: Colors.grey.shade50,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textColor,
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
              hint: Text(hintText),
              isExpanded: true,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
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
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          minLines: maxLines == 1 ? 1 : maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: AppColors.secondaryColor),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 12.h,
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildDatePickerField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (picked != null) {
              setState(() {
                selectedDate = picked;
              });
            }
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8.r),
              color: Colors.white,
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textColor),
                ),
                Icon(Icons.calendar_today, size: 18.sp, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCancelButton() {
    return OutlinedButton(
      onPressed: () => Navigator.pop(context),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: AppColors.secondaryColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        padding: EdgeInsets.symmetric(vertical: 12.h),
      ),
      child: Text(
        'Cancel',
        style: TextStyle(
          color: AppColors.secondaryColor,
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: isLoading ? null : _handleUpdateFitnessTest,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        padding: EdgeInsets.symmetric(vertical: 12.h),
      ),
      child: isLoading
          ? SizedBox(
              height: 20.h,
              width: 20.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Text(
              'Save Changes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }

  Future<void> _handleUpdateFitnessTest() async {
    if (formKey.currentState?.validate() ?? false) {
      if (selectedDiscipline == null) {
        Fluttertoast.showToast(
          msg: 'Please select Discipline',
          backgroundColor: Colors.red,
        );
        return;
      }

      // Validate custom inputs if Custom is selected
      if (selectedDiscipline == 'Custom') {
        if (customDisciplineController.text.isEmpty ||
            customTestTypeController.text.isEmpty) {
          Fluttertoast.showToast(
            msg: 'Please enter custom discipline and test type',
            backgroundColor: Colors.red,
          );
          return;
        }
      } else if (selectedTestType == null) {
        Fluttertoast.showToast(
          msg: 'Please select Test Type',
          backgroundColor: Colors.red,
        );
        return;
      }

      setState(() => isLoading = true);

      try {
        final storage = const FlutterSecureStorage();
        final token = await storage.read(key: 'auth_token');

        if (token == null || token.isEmpty) {
          Fluttertoast.showToast(
            msg: 'Authorization token not found',
            backgroundColor: Colors.red,
          );
          setState(() => isLoading = false);
          return;
        }

        // Use custom values or selected values
        final disciplineToSave = selectedDiscipline == 'Custom'
            ? customDisciplineController.text
            : selectedDiscipline!;
        final testTypeToSave = selectedDiscipline == 'Custom'
            ? customTestTypeController.text
            : selectedTestType!;

        final dio = Dio();
        final testId = widget.testData['_id']?.toString() ?? '';

        final response = await dio.patch(
          '${Urls.baseUrl}/fitness/${widget.profileId}/fitness-tests/$testId',
          options: Options(
            headers: {
              'Authorization': token,
              'Content-Type': 'application/json',
            },
          ),
          data: {
            'discipline': disciplineToSave,
            'testName': testTypeToSave,
            'score': double.parse(scoreController.text),
            'date': selectedDate.toIso8601String(),
            'note': noteController.text,
          },
        );

        setState(() => isLoading = false);

        if (response.statusCode == 200) {
          Fluttertoast.showToast(
            msg: 'Fitness test updated successfully!',
            backgroundColor: Colors.green,
          );
          widget.onSuccess?.call();
          Navigator.pop(context);
        }
      } catch (e) {
        setState(() => isLoading = false);
        Fluttertoast.showToast(
          msg: 'Failed to update test: ${e.toString()}',
          backgroundColor: Colors.red,
        );
        debugPrint('Update error: $e');
      }
    }
  }
}
