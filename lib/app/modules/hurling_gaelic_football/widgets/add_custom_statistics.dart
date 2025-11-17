import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddCustomStatisticsDialog extends StatefulWidget {
  const AddCustomStatisticsDialog({super.key});

  @override
  State<AddCustomStatisticsDialog> createState() =>
      _AddCustomStatisticsDialogState();
}

class _AddCustomStatisticsDialogState extends State<AddCustomStatisticsDialog> {
  late TextEditingController _statNameController;
  late TextEditingController _valuePercentageController;

  @override
  void initState() {
    super.initState();
    _statNameController = TextEditingController();
    _valuePercentageController = TextEditingController();
  }

  @override
  void dispose() {
    _statNameController.dispose();
    _valuePercentageController.dispose();
    super.dispose();
  }

  void _handleCancel() {
    Navigator.of(context).pop();
  }

  void _handleSave() {
    // Implement save logic
  }

  void _handleUploadFile() {
    // Implement file upload logic
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(16),
        ),
        width: 500,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Close Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add Custom Statistics',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, size: 23.r),
                    onPressed: _handleCancel,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: AppColors.textColor,
                  ),
                ],
              ),
              SizedBox(height: 10.h),

              // Value/Percentage Field
              Utils.customTextFieldWithLabel(
                context: context,
                title: 'Value/percentage(%)',
                textColor: AppColors.textColor,
                hintText: 'Enter Value/percentage',
                controller: _valuePercentageController,
              ),

              SizedBox(height: 10.h),

              // Stat Name Field
              Utils.customTextFieldWithLabel(
                context: context,
                title: 'State Name',
                textColor: AppColors.textColor,
                hintText: 'Enter State Name',
                controller: _statNameController,
              ),

              SizedBox(height: 20.h),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: Utils.primaryButton(
                      context: context,
                      title: 'Cancel',
                      textColor: AppColors.textColor,
                      height: 40.h,
                      fontSize: 14.sp,
                      backgroundColor: AppColors.transparent,
                      onTap: _handleCancel,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Utils.primaryButton(
                      context: context,
                      title: 'Save',
                      textColor: AppColors.primaryColor,
                      height: 40.h,
                      fontSize: 14.sp,
                      backgroundColor: Color(0xFF2F7FA6),
                      onTap: _handleSave,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // Upload Stats File Button
              Utils.primaryButton(
                context: context,
                title: 'Upload Stats File ',
                textColor: AppColors.textColor,
                height: 40.h,
                width: double.infinity,
                fontSize: 14.sp,
                backgroundColor: AppColors.tertiaryColor,
                onTap: _handleUploadFile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}