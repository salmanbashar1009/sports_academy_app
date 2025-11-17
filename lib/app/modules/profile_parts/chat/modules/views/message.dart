import 'package:bikelog_strive_app/app/modules/profile_parts/chat/modules/views/widgets/ChatHeader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_modules_controller.dart';

class TeamChatScreen extends StatelessWidget {
   TeamChatScreen({super.key});
  final ChatModulesController controller = Get.put(ChatModulesController());
  @override
  Widget build(BuildContext context) {
    final ChatModulesController controller = Get.find<ChatModulesController>();

    return Scaffold(
      body: Column(
        children: [
          const ChatHeader(),
          Expanded(
            child: MessagesList(messages: controller.messages)
          ),
          Obx(
                () => ChatInputBar(
              controller: controller.messageController,
              isTyping: controller.isTyping.value,
              onSend: controller.handleSendMessage,
              onAttachment: controller.handleAttachment,
              onVoice: controller.handleVoiceRecording,
            ),
          ),
        ],
      ),
    );
  }
}