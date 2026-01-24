import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../controllers/player_profile_controller.dart';

class AddInjuryDialog extends StatefulWidget {
  final PlayerProfileController controller;

  const AddInjuryDialog({super.key, required this.controller});

  @override
  State<AddInjuryDialog> createState() => _AddInjuryDialogState();
}

class _AddInjuryDialogState extends State<AddInjuryDialog> {
  late TextEditingController injuryNameController;
  late TextEditingController noteController;
  late GlobalKey<FormState> formKey;
  late DateTime selectedDate;
  late DateTime selectedReturnDate;

  @override
  void initState() {
    super.initState();
    injuryNameController = TextEditingController();
    noteController = TextEditingController();
    formKey = GlobalKey<FormState>();
    selectedDate = DateTime.now();
    selectedReturnDate = DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    injuryNameController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Color(0xFFFFE8E8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      title: Text(
        'Add Injury',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w400,
          fontSize: 18.sp,
          color: Color(0xFF2F7FA6),
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 16.h),
              _buildInjuryNameField(),
              SizedBox(height: 12.h),
              _buildInjuryDateField(),
              SizedBox(height: 12.h),
              _buildReturnDateField(),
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
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Color(0xFF999999),
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Obx(
          () => ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFE62644),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: widget.controller.isAddingInjury.value
                ? null
                : _handleAddInjury,
            child: widget.controller.isAddingInjury.value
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
                      fontWeight: FontWeight.w400,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildInjuryNameField() {
    return TextFormField(
      controller: injuryNameController,
      decoration: InputDecoration(
        labelText: 'Injury Name',
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          color: Color(0xFF2F7FA6),
          fontWeight: FontWeight.w400,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Color(0xFFFFD4D4), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Color(0xFF2F7FA6), width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        hintText: 'e.g., Broken Hand, Sprain, Fracture',
        hintStyle: TextStyle(fontFamily: 'Poppins', color: Color(0xFF999999)),
        fillColor: Colors.white.withOpacity(0.8),
        filled: true,
      ),
      validator: (value) {
        if (value?.isEmpty ?? true) {
          return 'Injury name is required';
        }
        return null;
      },
    );
  }

  Widget _buildInjuryDateField() {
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
              border: Border.all(color: Color(0xFFFFD4D4), width: 1),
              borderRadius: BorderRadius.circular(8.r),
              color: Colors.white.withOpacity(0.8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Injury Date',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Color(0xFF999999),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _formatDate(selectedDate),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.sp,
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.calendar_today,
                  size: 20.r,
                  color: Color(0xFF2F7FA6),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReturnDateField() {
    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: selectedReturnDate,
              firstDate: selectedDate,
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (picked != null && picked != selectedReturnDate) {
              setState(() => selectedReturnDate = picked);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xFFFFD4D4), width: 1),
              borderRadius: BorderRadius.circular(8.r),
              color: Colors.white.withOpacity(0.8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expected Return Date',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Color(0xFF999999),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _formatDate(selectedReturnDate),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.sp,
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.calendar_today,
                  size: 20.r,
                  color: Color(0xFF2F7FA6),
                ),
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
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          color: Color(0xFF2F7FA6),
          fontWeight: FontWeight.w400,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Color(0xFFFFD4D4), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Color(0xFF2F7FA6), width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        hintText: 'Additional details about the injury',
        hintStyle: TextStyle(fontFamily: 'Poppins', color: Color(0xFF999999)),
        fillColor: Colors.white.withOpacity(0.8),
        filled: true,
      ),
    );
  }

  Future<void> _handleAddInjury() async {
    if (formKey.currentState?.validate() ?? false) {
      final success = await widget.controller.addInjury(
        injuryName: injuryNameController.text,
        date: selectedDate.toIso8601String(),
        returnDate: selectedReturnDate.toIso8601String(),
        note: noteController.text,
      );

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Injury added successfully!'),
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
