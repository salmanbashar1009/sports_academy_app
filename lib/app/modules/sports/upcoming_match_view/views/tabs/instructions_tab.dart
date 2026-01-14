// ignore_for_file: must_be_immutable, deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../controllers/instruction_controller.dart';
import '../../controllers/lineout_controller.dart';

class InstructionsTab extends StatefulWidget {
  const InstructionsTab({super.key});

  @override
  State<InstructionsTab> createState() => _InstructionsTabState();
}

class _InstructionsTabState extends State<InstructionsTab> {
  // final TextEditingController gnrlinstrusctionsController =
  //     TextEditingController();
  // final TextEditingController formationnotesController =
  //     TextEditingController();
  // final TextEditingController playerMatchupsController =
  //     TextEditingController();
  // final TextEditingController restartsController = TextEditingController();
  // final TextEditingController setPiecesController = TextEditingController();
  // final TextEditingController remaindersController = TextEditingController();
  // final TextEditingController matcht1Controller = TextEditingController();
  // final TextEditingController matcht2Controller = TextEditingController();
  // final TextEditingController matcht3Controller = TextEditingController();
  late InstructionsController instructionController;
  late LineoutController lineoutController;

  @override
  void initState() {
    super.initState();
    instructionController = Get.find<InstructionsController>();
    lineoutController = Get.find<LineoutController>();
  }

  // @override
  // void dispose() {
  //   gnrlinstrusctionsController.dispose();
  //   formationnotesController.dispose();
  //   playerMatchupsController.dispose();
  //   restartsController.dispose();
  //   setPiecesController.dispose();
  //   matcht1Controller.dispose();
  //   matcht2Controller.dispose();
  //   matcht3Controller.dispose();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Utils.customTextFieldWithLabel(
                  title: 'General Instructions',
                  textColor: AppColors.textColor,
                  // controller: gnrlinstrusctionsController,
                  context: context,
                  maxLine: 2,
                ),
                SizedBox(height: 10.h),
                // Formation Selector Dropdown from Controller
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
                      lineoutController.changeFormation(value!);
                    },
                  ),
                ),
                SizedBox(height: 5.h),
                Utils.customTextFieldWithLabel(
                  hintText: "Add Formation Notes Here",
                  textColor: AppColors.textColor,
                  // controller: formationnotesController,
                  context: context,
                  maxLine: 2,
                ),
                SizedBox(height: 10.h),

                lineoutController.availablePlayers.isNotEmpty ? Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Player Matchups",
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textColor,
                    ),
                  ),
                ) : SizedBox.shrink(),

                //Player Matchups Section
                SizedBox(height: 5.h),
                Row(
                  children: List.generate( lineoutController.availablePlayers.length , (index) {
                    final key = 'matchups${index + 1}';
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: index < 2 ? 5.w : 0),
                        child: Column(
                          children: [
                            Obx(
                              () => Utils.customDropdownContainer(
                                selectedColor: AppColors.textColor,
                                context: context,
                                hintText: 'select',
                                value: instructionController.getMatchup(key),
                                items: [],// InstructionsController.matchupsOptions,
                                onChanged: (value) =>
                                    instructionController.changeMatchup(key, value),
                              ),
                            ),
                            SizedBox(height: 5.h),
                            Utils.customTextFieldWithLabel(
                              hintText: "#00",
                              textColor: AppColors.textColor,
                              controller: instructionController.textControllers[key]!,
                              context: context,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(
                  height: 110.h, // constrain height for horizontal ListView
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5 ,// lineoutController.availablePlayers.length,
                    itemBuilder: (context, index) {
                      final key = 'matchups${index + 1}';

                      return SizedBox(
                        width: 110.w, // fixed width improves performance
                        child: Padding(
                          padding: EdgeInsets.only(left: index == 0 ? 0 : 5.w, right: index == 4 ? 0 : 5.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Obx(
                                    () => Utils.customDropdownContainer(
                                  selectedColor: AppColors.textColor,
                                  context: context,
                                  hintText: 'select',
                                  value:instructionController.selectedMatchupPlayer.value, // lineoutControll,
                                  items:lineoutController.availablePlayers ,// lineoutController.availablePlayers,
                                  onChanged: (value) =>
                                      instructionController.changeMatchup(key, value),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Utils.customTextFieldWithLabel(
                                hintText: "#00",
                                textColor: AppColors.textColor,
                                controller: instructionController.textControllers[key],
                                context: context,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: 5.h),
                lineoutController.availablePlayers.isNotEmpty ?  Utils.customTextFieldWithLabel(
                  hintText: "Write player matchups notes...",
                  textColor: AppColors.textColor,
                  // controller: playerMatchupsController,
                  context: context,
                  maxLine: 2,
                ) : SizedBox.shrink(),
                SizedBox(height: 10.h),

                //Add Matchup Button
                Utils.primaryButton(
                  context: context,
                  backgroundColor: AppColors.secondaryColor,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add,
                        color: AppColors.primaryColor,
                        size: 25.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Add Matchup',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {},
                ),

                //Set Pieces Section
                SizedBox(height: 10.h),
                Utils.customTextFieldWithLabel(
                  title: 'Set Pieces',
                  hintText: "Add notes for set pieces...",
                  textColor: AppColors.textColor,
                  // controller: setPiecesController,
                  context: context,
                  maxLine: 2,
                ),
                SizedBox(height: 10.h),

                //Restarts Section
                Utils.customTextFieldWithLabel(
                  title: 'Restarts',
                  hintText: "Add notes for restarts...",
                  textColor: AppColors.textColor,
                  // controller: restartsController,
                  context: context,
                  maxLine: 2,
                ),
                SizedBox(height: 10.h),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Utils.primaryButton(
                    context: context,
                    backgroundColor: AppColors.secondaryColor,
                    // width: MediaQuery.of(context).size.width * 0.4,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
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
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    onTap: () {},
                  ),
                ),

                //MatcHDay Checklist Section
                SizedBox(height: 20.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Matchday Checklist',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Obx(
                  () => Column(
                    children: List.generate(instructionController.checklistItems.length, (
                      index,
                    ) {
                      final item = instructionController.checklistItems[index];
                      return Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 3.h),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24.w,
                                  height: 24.h,
                                  child: Checkbox(
                                    value: item.isChecked,
                                    onChanged: (value) {
                                      instructionController.toggleChecklistItem(index);
                                    },
                                    activeColor: AppColors.secondaryColor,
                                    checkColor: AppColors.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),

                Container(
                  height: 2,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(1.r),
                  ),
                ),
                SizedBox(height: 10.h),

                Utils.customTextFieldWithLabel(
                  title: 'Remainders',
                  hintText: "Write Remainders Message...",
                  textColor: AppColors.textColor,
                  // controller: remaindersController,
                  context: context,
                  maxLine: 2,
                ),
                SizedBox(height: 10.h),

                Utils.primaryButton(
                  context: context,
                  backgroundColor: AppColors.secondaryColor,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_outlined, color: AppColors.primaryColor),
                      SizedBox(width: 8.w),
                      Text(
                        'Save Instructions',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {},
                ),

                SizedBox(height: 10.h),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Obx(
                        () => Utils.customDropdownContainer(
                          selectedColor: AppColors.textColor,
                          context: context,
                          width: MediaQuery.of(context).size.width - 80,
                          value: instructionController.publishInstructionType.value,
                          items: instructionController.publishInstructionOptions,
                          onChanged: instructionController.publishInstructionFunction,
                        ),
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Expanded(
                      child: Utils.primaryButton(
                        context: context,
                        backgroundColor: AppColors.tertiaryColor,
                        child: Text(
                          'Publish Instructions',
                          style: TextStyle(
                            color: AppColors.textColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
