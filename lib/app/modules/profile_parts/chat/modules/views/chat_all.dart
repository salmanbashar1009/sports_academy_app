import 'package:bikelog_strive_app/app/modules/profile_parts/chat/modules/views/widgets/ChatItemWidget.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/chat/modules/views/widgets/StartChatDialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class ChatListScreen extends StatelessWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          ChatItemWidget(
            initial: 'T',
            backgroundColor: const Color(0xFF2E7D9C),
            title: 'Team Chats',
            subtitle: '"Let\'s meet 10 mins early!"',
            unreadCount: 3,
          ),
          SizedBox(height: 16.h),
          ChatItemWidget(
            initial: 'M',
            backgroundColor: const Color(0xFFE63462),
            title: 'Management Chats',
            subtitle: '"Meeting tonight at 8 PM."',
            unreadCount: 0,
          ),
          SizedBox(height: 16.h),
          ChatItemWidget(
            initial: 'T',
            backgroundColor: const Color(0xFF2E7D9C),
            title: 'Direct Chats',
            subtitle: '"Got it, thanks coach!"',
            unreadCount: 1,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const StartChatDialog(),
          );
        },
        backgroundColor: const Color(0xFF2E7D9C),
        child: const Icon(Icons.add, size: 32, color: Colors.white),
      ),
    );
  }
}