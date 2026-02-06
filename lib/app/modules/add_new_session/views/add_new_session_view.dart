import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:bikelog_strive_app/app/modules/add_new_session/views/widgets/upcoming_session_card.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/session_form_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/utils/utils.dart';
import '../controllers/add_new_session_controller.dart';

class AddNewSessionView extends GetView<AddNewSessionController> {
  const AddNewSessionView({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionFormController = Get.put(SessionFormController());
    final isMobile = MediaQuery.of(context).size.width < 800;

    // Check if in edit mode
    final arguments = Get.arguments;
    final isEditing =
        arguments != null &&
        arguments is Map &&
        (arguments['isEditing'] as bool? ?? false);
    final title = isEditing ? 'Edit Session' : 'Add New Session';

    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: title,
            icon: Icons.calendar_today_outlined,
          ),
          Expanded(
            child: isMobile
                ? // Mobile: Single column
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        SessionFormView(),
                        Obx(() {
                          final isGym =
                              sessionFormController.selectedSessionType.value ==
                                  'GYM' ||
                              sessionFormController.selectedMember.value ==
                                  'Strength & Conditioning coach';

                          if (isGym) return const SizedBox.shrink();

                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Upcoming Sessions',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: AppColors.greyColor,
                                          ),
                                    ),
                                    GestureDetector(
                                      child: Text(
                                        'Team',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: AppColors.secondaryColor,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                Obx(
                                  () => ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: controller.sessions.length,
                                    itemBuilder: (context, index) {
                                      final session =
                                          controller.sessions[index];
                                      return UpcomingSessionCard(
                                        session: session,
                                        onEdit: () =>
                                            controller.editSession(session.id),
                                        onDelete: () => controller
                                            .deleteSession(session.id),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: 30.h),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  )
                : // Tablet/Web: Two columns
                  Row(
                    children: [
                      // Left: Form (70%)
                      Expanded(
                        flex: 7,
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.only(right: 16.w),
                            child: SessionFormView(),
                          ),
                        ),
                      ),
                      // Right: Sidebar (30%)
                      Expanded(
                        flex: 3,
                        child: Container(
                          color: Colors.grey[100],
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: EdgeInsets.all(16.w),
                              child: Obx(
                                () => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 16.h,
                                  children: [
                                    /// MEMBERS Section
                                    _buildSidebarSection(
                                      context,
                                      title: 'Members',
                                      items: sessionFormController.members,
                                      selectedItem: sessionFormController
                                          .selectedMember
                                          .value,
                                      onSelect: (value) {
                                        sessionFormController
                                                .selectedMember
                                                .value =
                                            value;
                                      },
                                    ),

                                    /// SELECTOR Section
                                    _buildSidebarSection(
                                      context,
                                      title: 'Selector',
                                      items: [
                                        'Option 1',
                                        'Option 2',
                                        'Option 3',
                                      ],
                                      selectedItem: 'Option 1',
                                      onSelect: (_) {},
                                    ),

                                    /// STAT Section
                                    _buildSidebarSection(
                                      context,
                                      title: 'Stat',
                                      items: ['Stat 1', 'Stat 2', 'Stat 3'],
                                      selectedItem: 'Stat 1',
                                      onSelect: (_) {},
                                    ),

                                    /// KIT MANAGER Section
                                    _buildSidebarSection(
                                      context,
                                      title: 'Kit Manager',
                                      items: ['Kit 1', 'Kit 2', 'Kit 3'],
                                      selectedItem: 'Kit 1',
                                      onSelect: (_) {},
                                    ),

                                    /// GYM TYPE Section (for gym sessions)
                                    if (sessionFormController
                                            .selectedMember
                                            .value ==
                                        'Strength & Conditioning coach')
                                      _buildSidebarSection(
                                        context,
                                        title: 'Gym Type',
                                        items:
                                            sessionFormController.gymCategories,
                                        selectedItem: sessionFormController
                                            .strengthSessionType
                                            .value,
                                        onSelect: (value) {
                                          sessionFormController
                                                  .strengthSessionType
                                                  .value =
                                              value;
                                        },
                                      ),
                                  ],
                                ),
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
    );
  }

  /// Helper method to build sidebar sections
  Widget _buildSidebarSection(
    BuildContext context, {
    required String title,
    required List<String> items,
    required String selectedItem,
    required Function(String) onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.h,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.greyColor,
          ),
        ),
        ...items.map((item) {
          final isSelected = item == selectedItem;
          return GestureDetector(
            onTap: () => onSelect(item),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.secondaryColor : Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: isSelected
                      ? AppColors.secondaryColor
                      : AppColors.strokeColor,
                ),
              ),
              child: Text(
                item,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isSelected ? Colors.white : AppColors.greyColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
