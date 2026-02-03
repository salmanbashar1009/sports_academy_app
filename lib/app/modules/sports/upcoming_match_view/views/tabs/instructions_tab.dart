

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
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // General Instructions
            Utils.customTextFieldWithLabel(
              title: 'General Instructions',
              hintText: "Enter general instructions here...",
              textColor: AppColors.textColor,
              controller: instructionController.generalInstructionsController,
              context: context,
              maxLine: 4,
            ),
            SizedBox(height: 16.h),

            // Formation
            Obx(
                  () => Utils.customDropdownContainer(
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
              ),
            ),
            SizedBox(height: 8.h),
            Utils.customTextFieldWithLabel(
              hintText: "Add formation notes here...",
              textColor: AppColors.textColor,
              controller: instructionController.formationNotesController,
              context: context,
              maxLine: 3,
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

            Obx(() {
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

              return instructionController.matchupItems.isNotEmpty ? SizedBox(
                height: 155.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: instructionController.matchupItems.length,
                  itemBuilder: (context, index) {
                    final item = instructionController.matchupItems[index];
                    final oppController = instructionController.opponentControllers[item.id]!;

                    return SizedBox(
                      width: 145.w,
                      child: Card(
                        elevation: 2,
                        color: AppColors.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        margin: EdgeInsets.only(right: 12.w),
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Remove button
                              Align(
                                alignment: Alignment.topRight,
                                child: GestureDetector(
                                  onTap: () => instructionController.removeMatchup(item.id),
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
                              SizedBox(height: 8.h),

                              // Player Selection
                              GestureDetector(
                                onTap: () {
                                  final available = instructionController.availablePlayersForSelection;
                                  if (available.isEmpty) {
                                    Get.snackbar("Info", "No more available players");
                                    return;
                                  }

                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                    ),
                                    builder: (context) {
                                      return PlayerListBottomSheet(
                                        available: available,
                                        instructionController: instructionController,
                                        item: item,
                                      );
                                    },
                                  );
                                },
                                child: Container(
                                  alignment: Alignment.center,
                                  height: 42.h,
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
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
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ) : SizedBox.shrink();
            }),

            SizedBox(height: 20.h),

            // Add Matchup
            Utils.primaryButton(
              context: context,
              backgroundColor: AppColors.secondaryColor,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: AppColors.primaryColor, size: 22.sp),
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

            SizedBox(height: 32.h),

            // Set Pieces
            Utils.customTextFieldWithLabel(
              title: 'Set Pieces',
              hintText: "Add notes for set pieces...",
              textColor: AppColors.textColor,
              controller: instructionController.setPiecesController,
              context: context,
              maxLine: 4,
            ),
            SizedBox(height: 16.h),

            // Restarts
            Utils.customTextFieldWithLabel(
              title: 'Restarts',
              hintText: "Add notes for restarts...",
              textColor: AppColors.textColor,
              controller: instructionController.restartsController,
              context: context,
              maxLine: 4,
            ),
            SizedBox(height: 16.h),

            // Add Media
            Utils.primaryButton(
              context: context,
              backgroundColor: AppColors.secondaryColor,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.camera_alt_outlined, color: AppColors.primaryColor, size: 20.sp),
                  SizedBox(width: 8.w),
                  Text(
                    'Add Media',
                    style: TextStyle(color: AppColors.primaryColor, fontSize: 15.sp),
                  ),
                ],
              ),
              onTap: () {
                Get.snackbar('Coming Soon', 'Media upload feature not implemented yet');
              },
            ),

            SizedBox(height: 32.h),

            // // Matchday Checklist
            // Text(
            //   'Match Day Checklist',
            //   style: TextStyle(
            //     fontSize: 18.sp,
            //     fontWeight: FontWeight.w600,
            //     color: AppColors.textColor,
            //   ),
            // ),
            // SizedBox(height: 12.h),
            //
            // Obx(
            //       () => Column(
            //     children: List.generate(
            //       instructionController.checklistItems.length,
            //           (index) {
            //         final item = instructionController.checklistItems[index];
            //         return Padding(
            //           padding: EdgeInsets.symmetric(vertical: 4.h),
            //           child: Row(
            //             children: [
            //               SizedBox(
            //                 width: 24.w,
            //                 height: 24.h,
            //                 child: Checkbox(
            //                   value: item.isChecked,
            //                   onChanged: (val) => instructionController.toggleChecklistItem(index),
            //                   activeColor: AppColors.secondaryColor,
            //                   shape: RoundedRectangleBorder(
            //                     borderRadius: BorderRadius.circular(4.r),
            //                   ),
            //                 ),
            //               ),
            //               SizedBox(width: 12.w),
            //               Expanded(
            //                 child: Text(
            //                   item.label,
            //                   style: TextStyle(fontSize: 15.sp),
            //                 ),
            //               ),
            //             ],
            //           ),
            //         );
            //       },
            //     ),
            //   ),
            // ),
            //
            // SizedBox(height: 24.h),

            // Reminders
            Utils.customTextFieldWithLabel(
              title: 'Reminders',
              hintText: "Write reminders messages...",
              textColor: AppColors.textColor,
              controller: instructionController.remindersController,
              context: context,
              maxLine: 4,
            ),

            SizedBox(height: 40.h),

            // Save Button
            // Obx(
            //       () => Utils.primaryButton(
            //     context: context,
            //     backgroundColor: AppColors.secondaryColor,
            //     isLoading: instructionController.isSaving,
            //     child: Row(
            //       mainAxisAlignment: MainAxisAlignment.center,
            //       children: [
            //         Icon(Icons.save, color: Colors.white),
            //         SizedBox(width: 10.w),
            //         Text(
            //           'Save Instructions',
            //           style: TextStyle(color: Colors.white, fontSize: 16.sp),
            //         ),
            //       ],
            //     ),
            //     onTap: instructionController.isSaving.value || instructionController.isPublishing.value
            //         ? null
            //         : () => instructionController.saveInstructions(publish: false),
            //   ),
            // ),
            //
            // SizedBox(height: 12.h),

            // Publish Button
            Obx(
                  () => Utils.primaryButton(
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
                onTap: instructionController.isSaving.value || instructionController.isPublishing.value
                    ? null
                    : () => instructionController.saveInstructions(publish: true),
              ),
            ),

            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }
}


// class InstructionsTab extends StatefulWidget {
//   const InstructionsTab({super.key});
//
//   @override
//   State<InstructionsTab> createState() => _InstructionsTabState();
// }
//
// class _InstructionsTabState extends State<InstructionsTab> {
//   late InstructionsController instructionController;
//   late LineoutController lineoutController;
//
//   @override
//   void initState() {
//     super.initState();
//     instructionController = Get.find<InstructionsController>();
//     lineoutController = Get.find<LineoutController>();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // General Instructions
//             Utils.customTextFieldWithLabel(
//               title: 'General Instructions',
//               textColor: AppColors.textColor,
//               hintText: "Enter general instructions here...",
//               context: context,
//               maxLine: 4,
//             ),
//             SizedBox(height: 16.h),
//
//             // Formation Selector
//             Obx(
//                   () => Utils.customDropdownContainer(
//                 popupWidth: 200.w,
//                 selectedColor: AppColors.textColor,
//                 context: context,
//                 title: 'Formation',
//                 hintText: 'Select Formation',
//                 value: lineoutController.selectedFormationType.value,
//                 items: lineoutController.formationOptions,
//                 onChanged: (value) {
//                   if (value != null) {
//                     lineoutController.changeFormation(value);
//                   }
//                 },
//               ),
//             ),
//             SizedBox(height: 8.h),
//             Utils.customTextFieldWithLabel(
//               hintText: "Add formation notes here...",
//               textColor: AppColors.textColor,
//               context: context,
//               maxLine: 3,
//             ),
//             SizedBox(height: 16.h),
//
//             // ── PLAYER MATCHUPS SECTION ─────────────────────────────────────────────
//             Text(
//               "Player Matchups",
//               style: TextStyle(
//                 fontSize: 18.sp,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textColor,
//               ),
//             ),
//             SizedBox(height: 8.h),
//
//             Obx(() {
//               if (lineoutController.assignedPlayers.isEmpty) {
//                 return const Padding(
//                   padding: EdgeInsets.symmetric(vertical: 16),
//                   child: Center(
//                     child: Text(
//                       "No players assigned in lineup yet",
//                       style: TextStyle(color: Colors.grey),
//                     ),
//                   ),
//                 );
//               }
//
//               return instructionController.matchupItems.isNotEmpty ? SizedBox(
//                 height: 155.h,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: instructionController.matchupItems.length,
//                   itemBuilder: (context, index) {
//                     final item = instructionController.matchupItems[index];
//                     final oppController =
//                     instructionController.opponentControllers[item.id]!;
//
//                     return SizedBox(
//                       width: 140.w,
//                       child: Card(
//                         color: AppColors.primaryColor,
//                         child: Padding(
//                           padding: EdgeInsets.all(10.w),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               // Player Selection (Our Team)
//                               // Player Selection (Our Team) - Now using Bottom Modal Sheet
//                               Align(
//                                 alignment: Alignment.topRight,
//                                 child: GestureDetector(
//                                   onTap: () {
//                                     instructionController.removeMatchup(item.id);
//                                   },
//                                   child: Container(
//                                     padding: EdgeInsets.all(6.w),
//                                     decoration: BoxDecoration(
//                                       color: Colors.red.withOpacity(0.1),
//                                       shape: BoxShape.circle,
//                                     ),
//                                     child: Icon(
//                                       Icons.close,
//                                       size: 18.sp,
//                                       color: Colors.redAccent,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               5.verticalSpace,
//                               GestureDetector(
//                                 onTap: () {
//                                   final available = instructionController.availablePlayersForSelection;
//
//                                   if (available.isEmpty) {
//                                     Get.snackbar("Info", "No more available players");
//                                     return;
//                                   }
//
//                                   // Show bottom sheet
//                                   showModalBottomSheet(
//                                     context: context,
//                                     isScrollControlled: true, // allows full height if needed
//                                     shape: const RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//                                     ),
//                                     builder: (context) {
//                                       return PlayerListBottomSheet(available: available, instructionController: instructionController, item: item);
//                                     },
//                                   );
//                                 },
//
//                                 // The visual trigger (same as before)
//                                 child: Container(
//                                   alignment: Alignment.center,
//                                   height: 56,
//                                   width: double.infinity,
//                                   padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
//                                   decoration: BoxDecoration(
//                                     border: Border.all(color: AppColors.strokeColor),
//                                     borderRadius: BorderRadius.circular(8.r),
//                                   ),
//                                   child: Text(
//                                     item.selectedPlayer != null
//                                         ? item.selectedPlayer!.name
//                                         : "Select Player",
//                                     style: TextStyle(
//                                       fontSize: 10.sp,
//                                       color: item.selectedPlayer != null
//                                           ? AppColors.textColor
//                                           : AppColors.greyColor.withAlpha(200),
//                                     ),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                               ),
//
//                               SizedBox(height: 5.h),
//
//                               // Opponent Input
//                               Utils.customTextFieldWithLabel(
//                                 hintText: "Opponent",
//                                 textColor: AppColors.textColor,
//                                 controller: oppController,
//                                 context: context,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ):SizedBox.shrink();
//             }),
//
//             SizedBox(height: 12.h),
//
//             // Add Matchup Button
//             Utils.primaryButton(
//               context: context,
//               backgroundColor: AppColors.secondaryColor,
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.add, color: AppColors.primaryColor, size: 22.sp),
//                   SizedBox(width: 8.w),
//                   Text(
//                     'Add Matchup',
//                     style: TextStyle(
//                       color: AppColors.primaryColor,
//                       fontSize: 15.sp,
//                     ),
//                   ),
//                 ],
//               ),
//               onTap: instructionController.addNewMatchup,
//             ),
//
//             SizedBox(height: 24.h),
//
//             // Set Pieces
//             Utils.customTextFieldWithLabel(
//               title: 'Set Pieces',
//               hintText: "Add notes for set pieces...",
//               textColor: AppColors.textColor,
//               context: context,
//               maxLine: 4,
//             ),
//             SizedBox(height: 16.h),
//
//             // Restarts
//             Utils.customTextFieldWithLabel(
//               title: 'Restarts',
//               hintText: "Add notes for restarts...",
//               textColor: AppColors.textColor,
//               context: context,
//               maxLine: 4,
//             ),
//             SizedBox(height: 16.h),
//
//             // Add Media
//             Utils.primaryButton(
//               context: context,
//               backgroundColor: AppColors.secondaryColor,
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.camera_alt_outlined,
//                       color: AppColors.primaryColor, size: 20.sp),
//                   SizedBox(width: 8.w),
//                   Text(
//                     'Add Media',
//                     style: TextStyle(color: AppColors.primaryColor, fontSize: 15.sp),
//                   ),
//                 ],
//               ),
//               onTap: () {
//                 // TODO: Implement media picker
//                 Get.snackbar('Coming Soon', 'Media upload not implemented yet');
//               },
//             ),
//
//             SizedBox(height: 24.h),
//
//             // Matchday Checklist
//             Text(
//               'Matchday Checklist',
//               style: TextStyle(
//                 fontSize: 18.sp,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textColor,
//               ),
//             ),
//             SizedBox(height: 12.h),
//
//             Obx(
//                   () => Column(
//                 children: List.generate(
//                   instructionController.checklistItems.length,
//                       (index) {
//                     final item = instructionController.checklistItems[index];
//                     return Padding(
//                       padding: EdgeInsets.symmetric(vertical: 4.h),
//                       child: Row(
//                         children: [
//                           SizedBox(
//                             width: 24.w,
//                             height: 24.h,
//                             child: Checkbox(
//                               value: item.isChecked,
//                               onChanged: (val) {
//                                 instructionController.toggleChecklistItem(index);
//                               },
//                               activeColor: AppColors.secondaryColor,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(4.r),
//                               ),
//                             ),
//                           ),
//                           SizedBox(width: 12.w),
//                           Expanded(
//                             child: Text(
//                               item.label,
//                               style: TextStyle(fontSize: 15.sp),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ),
//
//             SizedBox(height: 16.h),
//
//             // Reminders
//             Utils.customTextFieldWithLabel(
//               title: 'Reminders',
//               hintText: "Write reminders messages...",
//               textColor: AppColors.textColor,
//               context: context,
//               maxLine: 4,
//             ),
//
//             SizedBox(height: 32.h),
//
//             // Save & Publish Row
//             Utils.primaryButton(
//               context: context,
//               backgroundColor: AppColors.secondaryColor,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.save, color: Colors.white),
//                   SizedBox(width: 10.w),
//                   Text(
//                     'Save Instructions',
//                     style: TextStyle(color: AppColors.primaryColor, fontSize: 16.sp),
//                   ),
//                 ],
//               ),
//               onTap: () {
//                 // TODO: Implement save logic
//                 Get.snackbar('Saved', 'Instructions saved locally (mock)');
//               },
//             ),
//             12.verticalSpace,
//             Row(
//               children: [
//                 // Expanded(
//                 //   child: Obx(
//                 //         () => Utils.customDropdownContainer(
//                 //       selectedColor: AppColors.textColor,
//                 //       context: context,
//                 //       value: instructionController.publishInstructionType.value,
//                 //       items: instructionController.publishInstructionOptions,
//                 //       onChanged: instructionController.publishInstructionFunction,
//                 //     ),
//                 //   ),
//                 // ),
//                 // SizedBox(width: 12.w),
//                 Expanded(
//                   child: Utils.primaryButton(
//                     context: context,
//                     backgroundColor: AppColors.tertiaryColor,
//                     child: Text(
//                       'Publish Instructions',
//                       style: TextStyle(
//                         color: AppColors.textColor,
//                         fontSize: 15.sp,
//                       ),
//                     ),
//                     onTap: () {
//                       // TODO: Implement real publish logic
//                       Get.snackbar('Info', 'Publish functionality coming soon');
//                     },
//                   ),
//                 ),
//               ],
//             ),
//
//             SizedBox(height: 24.h),
//
//
//           ],
//         ),
//       ),
//     );
//   }
// }

