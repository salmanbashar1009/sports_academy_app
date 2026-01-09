import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';

class CustomMatchDialog extends StatelessWidget {
  final TextEditingController opponentController;
  final TextEditingController venueController;
  final TextEditingController notesController;
  final TextEditingController dateController;
  final String? selectedMatchType;
  final Function(String?) onMatchTypeChanged;
  final DateTime? selectedDate;
  final VoidCallback onDatePick;
  final VoidCallback onCancel;
  final VoidCallback onCreate;

  const CustomMatchDialog({
    super.key,
    required this.opponentController,
    required this.venueController,
    required this.notesController,
    required this.dateController,
    required this.selectedMatchType,
    required this.onMatchTypeChanged,
    required this.selectedDate,
    required this.onDatePick,
    required this.onCancel,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.primaryColor,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Create New Match',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                'Schedule a new match and select your roster.',
                style: TextStyle(fontSize: 14, color: AppColors.textColor),
              ),
              const SizedBox(height: 20),

              Utils.customTextFieldWithLabel(
                title: 'Opponent Team Name',
                controller: opponentController,
                suffixIcon: const Icon(Icons.group_outlined),
                hintText: 'Enter...',
                context: context,
                textColor: AppColors.textColor,
              ),

              const SizedBox(height: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Match Type',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: DropdownButton<String>(
                      isExpanded: true,
                      underline: const SizedBox(),
                      value: selectedMatchType,
                      hint: const Text(
                        'Select match type',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: AppColors.textColor,
                        ),
                      ),
                      items:
                          [
                            'league',
                            'challengeGame',
                            'championship',
                            'cup',
                            'friendly',
                          ].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                value,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                  color: AppColors.textColor,
                                ),
                              ),
                            );
                          }).toList(),
                      onChanged: onMatchTypeChanged,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
              Utils.customTextFieldWithLabel(
                title: 'Date & Time',
                controller: dateController,
                hintText: 'mm/dd/yyyy',
                readOnly: true,
                context: context,
                textColor: AppColors.textColor,
                suffixIcon: GestureDetector(
                  onTap: onDatePick,
                  child: const Icon(Icons.calendar_month_outlined),
                ),
              ),

              const SizedBox(height: 15),
              Utils.customTextFieldWithLabel(
                title: 'Venue',
                controller: venueController,
                hintText: 'Enter location...',
                context: context,
                textColor: AppColors.textColor,
                suffixIcon: const Icon(Icons.location_on_outlined),
              ),

              const SizedBox(height: 15),
              Utils.customTextFieldWithLabel(
                title: 'Notes',
                controller: notesController,
                hintText: 'Add any specific instructions...',
                context: context,
                textColor: AppColors.textColor,
                maxLine: 4,
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    height: 60,
                    child: GestureDetector(
                      onTap: onCancel,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.whiteOpacity,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.whiteOpacityBorder,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(color: AppColors.textColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 60,
                    child: GestureDetector(
                      onTap: onCreate,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.secondaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: Text(
                            'Create Match',
                            style: TextStyle(color: AppColors.primaryColor),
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
}
