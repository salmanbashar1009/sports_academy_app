import 'package:bikelog_strive_app/app/modules/profile_parts/chat/modules/views/widgets/dynamic_tab_barforchat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/utils/utils.dart';
import '../../../../../shared_widgets/dynamic_tab_bar.dart';
import '../controllers/chat_modules_controller.dart';
import 'chat_all.dart';
import 'message.dart';

class ChatModulesView extends GetView<ChatModulesController> {
   ChatModulesView({super.key});
final ChatModulesController controller = Get.put(ChatModulesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header with Title
          Padding(
            padding: const EdgeInsets.only(top: 0),
            child: Utils.buildAppBarTitle(
              context: context,
              title: 'Sports Chat',
              icon: Icons.sports_soccer,
              iconColor: Color(0xFF1E546E),
              elevation: 0
            ),
          ),

          const SizedBox(height: 12),

          // Dynamic TabBar
          Obx(() => Padding(
            padding:  EdgeInsets.symmetric(horizontal: 20.r),
            child: DynamicTabBarChat(
              height: 40.h,
              tabs: controller.tabs,
              selectedIndex: controller.selectedIndex.value,
              onTabChanged: (index) {
                controller.selectedIndex.value = index;
              },
            ),
          )),

          const SizedBox(height: 20),

          // Body Content According to Selected Tab
          Expanded(
            child: Obx(() {
              final index = controller.selectedIndex.value;

              switch (index) {
                case 0:
                  return Center(
                    child: ChatListScreen(),
                  );
                case 1:
                  return Center(
                    child: TeamChatScreen(),
                  );
                case 2:
                  return Center(
                    child: Text(
                      "Basketball Chat Screen",
                      style: TextStyle(fontSize: 18),
                    ),
                  );
                case 3:
                  return Center(
                    child: Text(
                      "chat",
                      style: TextStyle(fontSize: 18),
                    ),
                  );
                default:
                  return SizedBox.shrink();
              }
            }),
          ),
        ],
      ),
    );
  }
}
