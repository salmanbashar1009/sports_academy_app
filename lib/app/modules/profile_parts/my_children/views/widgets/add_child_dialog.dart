import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/my_children_controller.dart';

class AddChildDialog extends GetView<MyChildrenController> {
  const AddChildDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add Your Child',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF3282B8),
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 24.h),
              _buildLabel("Child's First Name"),
              _buildTextField(
                controller: controller.firstNameController,
                hint: 'Enter..',
                icon: Icons.person_outline,
              ),
              SizedBox(height: 16.h),
              _buildLabel("Child's Last Name"),
              _buildTextField(
                controller: controller.lastNameController,
                hint: 'Enter..',
                icon: Icons.person_outline,
              ),
              SizedBox(height: 16.h),
              _buildLabel("Date of Birth"),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().subtract(
                      const Duration(days: 365 * 10),
                    ),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    controller.selectedDob.value = date;
                    controller.dobController.text = DateFormat(
                      'dd/MM/yyyy',
                    ).format(date);
                  }
                },
                child: AbsorbPointer(
                  child: _buildTextField(
                    controller: controller.dobController,
                    hint: 'mm/dd/yyyy',
                    icon: Icons.calendar_today_outlined,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              _buildLabel("Preferred positions (optional)"),
              _buildTextField(
                controller: controller.positionController,
                hint: 'forward / Midfield / Defender',
              ),
              SizedBox(height: 16.h),
              _buildLabel("Invite code / Team link (optional)"),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: controller.inviteCodeController,
                      hint: 'Enter link',
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    height: 44.h,
                    child: ElevatedButton(
                      onPressed: () {
                        // Handle apply logic
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3282B8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                      ),
                      child: Text(
                        'Apply',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                'If you have a team invite code, apply it to join faster. Admin must still approve.',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.grey.shade600,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 16.h),
              _buildLabel("Notes (medical/allergies / safeguarding info)"),
              _buildTextField(
                controller: controller.notesController,
                hint: 'Optional notes for coach (e.g.asthma)...',
                maxLines: 4,
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFCE4EC),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text(
                          'Cancle',
                          style: TextStyle(
                            color: Colors.red.shade400,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: ElevatedButton(
                        onPressed: () {
                          controller.addChild();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3282B8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text(
                          'View',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
            fontFamily: 'Poppins',
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13.sp),
          prefixIcon: icon != null
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 12.w),
                    Icon(icon, size: 20.r, color: Colors.grey.shade600),
                    SizedBox(width: 8.w),
                    Container(
                      height: 20.h,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                    SizedBox(width: 12.w),
                  ],
                )
              : null,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: 12.h,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
