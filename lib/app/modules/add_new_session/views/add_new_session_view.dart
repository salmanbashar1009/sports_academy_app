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
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Add New Session',
            icon: Icons.calendar_today_outlined,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SessionFormView(),
                  Obx(() {
                    final isGym = sessionFormController.selectedSessionType.value == 'GYM' ||
                        sessionFormController.selectedMember.value == 'Strength & Conditioning coach';

                    if (isGym) return const SizedBox.shrink();

                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Upcoming Sessions',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.greyColor
                                ),
                              ),
                              GestureDetector(
                                child: Text(
                                  'Team',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: AppColors.secondaryColor
                                  ),
                                ),
                              )
                            ],
                          ),
                          // SizedBox(height: 30.h),
                          Obx(() => ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),

                            itemCount: controller.sessions.length,
                            itemBuilder: (context, index) {
                              final session = controller.sessions[index];
                              return UpcomingSessionCard(
                                session: session,
                                onEdit: () => controller.editSession(session.id),
                                onDelete: () => controller.deleteSession(session.id),
                              );
                            },
                          )),
                          SizedBox(height: 30.h),
                        ],
                      ),
                    );
                  })
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
