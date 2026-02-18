// ignore_for_file: must_be_immutable, deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../controllers/instruction_controller.dart';
import '../../controllers/lineout_controller.dart';

import '../widgets/player_list_bottom_sheet.dart';

class InstructionsTab extends StatefulWidget {
  const InstructionsTab({super.key});

  @override
  State<InstructionsTab> createState() => _InstructionsTabState();
}

class _InstructionsTabState extends State<InstructionsTab> {
  late InstructionsController instructionController;
  late LineoutController lineoutController;

  @override
  void initState() {
    super.initState();
    instructionController = Get.find<InstructionsController>();
    lineoutController = Get.find<LineoutController>();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canEdit = instructionController.isEditable.value;

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // General Instructions
              Utils.customTextFieldWithLabel(
                title: 'General Instructions',
                hintText: canEdit
                    ? "Enter general instructions here..."
                    : "No instructions provided",
                textColor: AppColors.textColor,
                controller: instructionController.generalInstructionsController,
                context: context,
                maxLine: 4,
                readOnly: !canEdit,
              ),
              SizedBox(height: 16.h),

              // Formation
              if (canEdit)
                Utils.customDropdownContainer(
                  popupWidth: 200.w,
                  selectedColor: AppColors.textColor,
                  context: context,
                  title: 'Formation',
                  hintText: 'Select Formation',
                  value: lineoutController.selectedFormationType.value,
                  items: lineoutController.formationOptions,
                  onChanged: (value) {
                    if (value != null) {
                      lineoutController.changeFormation(value);
                    }
                  },
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Formation',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.greyColor,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Container(
                      alignment: Alignment.centerLeft,
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.h,
                        vertical: 12.h,
                      ),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.strokeColor),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        lineoutController.selectedFormationType.value,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),

              SizedBox(height: 8.h),
              Utils.customTextFieldWithLabel(
                hintText: canEdit
                    ? "Add formation notes here..."
                    : "No formation notes",
                textColor: AppColors.textColor,
                controller: instructionController.formationNotesController,
                context: context,
                maxLine: 3,
                readOnly: !canEdit,
              ),
              SizedBox(height: 24.h),

              // Player Matchups
              Text(
                "Player Matchups",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 12.h),

              _buildMatchupsSection(canEdit),

              if (canEdit) ...[
                SizedBox(height: 20.h),
                // Add Matchup
                Utils.primaryButton(
                  context: context,
                  backgroundColor: AppColors.secondaryColor,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add,
                        color: AppColors.primaryColor,
                        size: 22.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Add Matchup',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 15.sp,
                        ),
                      ),
                    ],
                  ),
                  onTap: instructionController.addNewMatchup,
                ),
              ],

              SizedBox(height: 32.h),

              // Set Pieces
              Utils.customTextFieldWithLabel(
                title: 'Set Pieces',
                hintText: canEdit
                    ? "Add notes for set pieces..."
                    : "No notes for set pieces",
                textColor: AppColors.textColor,
                controller: instructionController.setPiecesController,
                context: context,
                maxLine: 4,
                readOnly: !canEdit,
              ),
              SizedBox(height: 16.h),

              // Restarts
              Utils.customTextFieldWithLabel(
                title: 'Restarts',
                hintText: canEdit
                    ? "Add notes for restarts..."
                    : "No notes for restarts",
                textColor: AppColors.textColor,
                controller: instructionController.restartsController,
                context: context,
                maxLine: 4,
                readOnly: !canEdit,
              ),
              SizedBox(height: 16.h),

              // Add Media
              if (canEdit) ...[
                Utils.primaryButton(
                  context: context,
                  backgroundColor: AppColors.secondaryColor,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.camera_alt_outlined,
                        color: AppColors.primaryColor,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Add Media',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 15.sp,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    Get.snackbar(
                      'Coming Soon',
                      'Media upload feature not implemented yet',
                    );
                  },
                ),
                SizedBox(height: 32.h),
              ],

              // Reminders
              Utils.customTextFieldWithLabel(
                title: 'Reminders',
                hintText: canEdit
                    ? "Write reminders messages..."
                    : "No reminders",
                textColor: AppColors.textColor,
                controller: instructionController.remindersController,
                context: context,
                maxLine: 4,
                readOnly: !canEdit,
              ),

              if (canEdit) ...[
                SizedBox(height: 40.h),
                // Publish Button
                Utils.primaryButton(
                  context: context,
                  backgroundColor: AppColors.tertiaryColor,
                  isLoading: instructionController.isPublishing,
                  child: Text(
                    'Publish Instructions',
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 15.sp,
                    ),
                  ),
                  onTap:
                      instructionController.isSaving.value ||
                          instructionController.isPublishing.value
                      ? null
                      : () => instructionController.saveInstructions(
                          publish: true,
                        ),
                ),
              ],

              SizedBox(height: 40.h),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildMatchupsSection(bool canEdit) {
    if (lineoutController.assignedPlayers.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: const Center(
          child: Text(
            "No players assigned in lineup yet",
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    if (instructionController.matchupItems.isEmpty) {
      return canEdit
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: const Center(
                child: Text(
                  "No matchups defined",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            );
    }

    return SizedBox(
      height: 155.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: instructionController.matchupItems.length,
        itemBuilder: (context, index) {
          final item = instructionController.matchupItems[index];
          final oppController =
              instructionController.opponentControllers[item.id]!;

          return SizedBox(
            width: 145.w,
            child: Card(
              elevation: 2,
              color: AppColors.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              margin: EdgeInsets.only(right: 12.w),
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Remove button
                    if (canEdit)
                      Align(
                        alignment: Alignment.topRight,
                        child: GestureDetector(
                          onTap: () =>
                              instructionController.removeMatchup(item.id),
                          child: Container(
                            padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 18.sp,
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                      ),
                    SizedBox(height: canEdit ? 8.h : 0),

                    // Player Selection
                    GestureDetector(
                      onTap: canEdit
                          ? () {
                              final available = instructionController
                                  .availablePlayersForSelection;
                              if (available.isEmpty) {
                                Get.snackbar(
                                  "Info",
                                  "No more available players",
                                );
                                return;
                              }

                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                builder: (context) {
                                  return PlayerListBottomSheet(
                                    available: available,
                                    instructionController:
                                        instructionController,
                                    item: item,
                                  );
                                },
                              );
                            }
                          : null,
                      child: Container(
                        alignment: Alignment.center,
                        height: 42.h,
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          vertical: 10.h,
                          horizontal: 8.w,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.strokeColor),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          item.selectedPlayer != null
                              ? item.selectedPlayer!.name
                              : "Select Player",
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: item.selectedPlayer != null
                                ? AppColors.textColor
                                : AppColors.greyColor.withOpacity(0.7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                    SizedBox(height: 5.h),

                    // Opponent
                    Utils.customTextFieldWithLabel(
                      hintText: "Opponent",
                      textColor: AppColors.textColor,
                      controller: oppController,
                      context: context,
                      readOnly: !canEdit,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
