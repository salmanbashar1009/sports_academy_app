import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditAttendanceDialog extends StatefulWidget {
  final String playerName;
  final String position;
  final String? currentStatus; // 'attending', 'not-attending', or null/pending
  final String? currentReason;

  const EditAttendanceDialog({
    super.key,
    required this.playerName,
    required this.position,
    this.currentStatus,
    this.currentReason,
  });

  @override
  State<EditAttendanceDialog> createState() => _EditAttendanceDialogState();
}

class _EditAttendanceDialogState extends State<EditAttendanceDialog> {
  String? selectedAttendance;
  String? selectedReason;
  final TextEditingController _otherReasonController = TextEditingController();

  final List<String> absenceReasons = [
    'Holiday',
    'Exams / Study Commitments',
    'Work Commitments',
    'Illness / Medical',
    'Travel',
    'Other Team Commitments',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    selectedAttendance = widget.currentStatus;
    selectedReason = widget.currentReason;
    if (selectedReason != null && !absenceReasons.contains(selectedReason)) {
      _otherReasonController.text = selectedReason!;
      selectedReason = 'Others';
    }
  }

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: AppColors.secondaryColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            child: Text(
              'Edit Attendance',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Player Info
                  Text(
                    'Player',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.greyColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    widget.playerName,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF101828),
                      fontFamily: 'Poppins',
                    ),
                  ),
                  Text(
                    widget.position,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.greyColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Attendance Buttons
                  Text(
                    'Status',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.greyColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Attending Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedAttendance == 'attending'
                            ? const Color(0xFFFFD6A7).withAlpha(100)
                            : const Color(0xFFFFF9F5),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          side: BorderSide(
                            color: selectedAttendance == 'attending'
                                ? const Color(0xFFFFD6A7)
                                : const Color(0xFFFFD6A7).withAlpha(128),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      onPressed: () {
                        setState(() {
                          selectedAttendance = 'attending';
                          selectedReason = null;
                        });
                      },
                      child: Text(
                        'Attendant',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: selectedAttendance == 'attending'
                              ? Colors.black87
                              : Colors.grey[700],
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Not Attending Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedAttendance == 'not-attending'
                            ? Colors.orange[100]
                            : Colors.orange[50],
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          side: BorderSide(
                            color: selectedAttendance == 'not-attending'
                                ? Colors.orange[300]!
                                : Colors.orange[200]!,
                          ),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      onPressed: () {
                        setState(() {
                          selectedAttendance = 'not-attending';
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Not Attendant',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.orange[700],
                              fontFamily: 'Poppins',
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            color: Colors.orange[700],
                            size: 20.r,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Absence Reasons Picker
                  if (selectedAttendance == 'not-attending') ...[
                    SizedBox(height: 16.h),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!, width: 1),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...absenceReasons.map((reason) {
                            final isSelected = selectedReason == reason;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedReason = reason;
                                });
                              },
                              child: Container(
                                color: isSelected ? Colors.blue[50] : null,
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 10.h,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      reason,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: isSelected
                                            ? Colors.blue
                                            : Colors.grey[700],
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          if (selectedReason == 'Others')
                            Padding(
                              padding: EdgeInsets.all(12.w),
                              child: TextField(
                                controller: _otherReasonController,
                                decoration: InputDecoration(
                                  hintText: 'Enter reason...',
                                  hintStyle: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey[400],
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 8.h,
                                  ),
                                ),
                                maxLines: 2,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 24.h),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            backgroundColor: Colors.red[50],
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: selectedAttendance == null
                              ? null
                              : () {
                                  String finalReason = selectedReason ?? '';
                                  if (selectedReason == 'Others') {
                                    finalReason = _otherReasonController.text;
                                  }
                                  Navigator.pop(context, {
                                    'status': selectedAttendance,
                                    'reason': finalReason,
                                  });
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondaryColor,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Save',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                              fontFamily: 'Poppins',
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
        ],
      ),
    );
  }
}

Future<dynamic> showEditAttendanceDialog(
  BuildContext context, {
  required String playerName,
  required String position,
  String? currentStatus,
  String? currentReason,
}) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return EditAttendanceDialog(
        playerName: playerName,
        position: position,
        currentStatus: currentStatus,
        currentReason: currentReason,
      );
    },
  );
}
