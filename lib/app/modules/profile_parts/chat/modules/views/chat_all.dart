import 'package:bikelog_strive_app/app/modules/profile_parts/chat/modules/controllers/chat_modules_controller.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/chat/modules/views/widgets/ChatItemWidget.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/chat/modules/views/widgets/StartChatDialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ChatListScreen extends GetView<ChatModulesController> {
   ChatListScreen({Key? key}) : super(key: key);
  final ChatModulesController controller = Get.put(ChatModulesController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final chats = controller.filteredChats;

        if (chats.isEmpty) {
          return Center(
            child: Text(
              'No chats available',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.all(16.w),
          itemCount: chats.length,
          separatorBuilder: (context, index) => SizedBox(height: 16.h),
          itemBuilder: (context, index) {
            final chat = chats[index];
            return ChatItemWidget(
              initial: chat.initial,
              backgroundColor: chat.backgroundColor,
              title: chat.title,
              subtitle: chat.subtitle,
              unreadCount: chat.unreadCount,
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => controller.showStartChatDialog(context),
        backgroundColor: const Color(0xFF2E7D9C),
        child: const Icon(Icons.add, size: 32, color: Colors.white),
      ),
    );
  }
}