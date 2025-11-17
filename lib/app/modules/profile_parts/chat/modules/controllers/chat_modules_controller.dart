import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../data/models/chat/caht_model.dart';
import '../views/widgets/StartChatDialog.dart';

class ChatItem {
  final String initial;
  final Color backgroundColor;
  final String title;
  final String subtitle;
  final int unreadCount;
  final String category; // "Team", "Management", "Direct"

  ChatItem({
    required this.initial,
    required this.backgroundColor,
    required this.title,
    required this.subtitle,
    required this.unreadCount,
    required this.category,
  });
}

class ChatModulesController extends GetxController {
  RxInt selectedIndex = 0.obs;

  final List<String> tabs = [
    "All",
    "Team",
    "Management",
    "Direct",
  ];

  // Chat data
  final RxList<ChatItem> _allChats = <ChatItem>[
    ChatItem(
      initial: 'T',
      backgroundColor: const Color(0xFF2E7D9C),
      title: 'Team Chats',
      subtitle: '"Let\'s meet 10 mins early!"',
      unreadCount: 3,
      category: 'Team',
    ),
    ChatItem(
      initial: 'M',
      backgroundColor: const Color(0xFFE63462),
      title: 'Management Chats',
      subtitle: '"Meeting tonight at 8 PM."',
      unreadCount: 0,
      category: 'Management',
    ),
    ChatItem(
      initial: 'D',
      backgroundColor: const Color(0xFF2E7D9C),
      title: 'Direct Chats',
      subtitle: '"Got it, thanks coach!"',
      unreadCount: 1,
      category: 'Direct',
    ),
  ].obs;

  // Message controller for Team Chat
  final TextEditingController messageController = TextEditingController();
  final RxList<Message> messages = <Message>[].obs;
  final RxBool isTyping = false.obs;

  @override
  void onInit() {
    super.onInit();
    messageController.addListener(_onTextChanged);
    _loadInitialMessages();
  }

  void _loadInitialMessages() {
    messages.addAll([
      Message(
        id: '1',
        senderName: 'Sarah',
        content: 'Hi everyone!\nTraining starts at 3PM today 🕒',
        timestamp: DateTime.now().subtract(const Duration(minutes: 7)),
        isCurrentUser: false,
      ),
      Message(
        id: '2',
        senderName: 'You',
        content: 'Got it, coach! 💪',
        timestamp: DateTime.now(),
        isCurrentUser: true,
      ),
    ]);
  }

  void _onTextChanged() {
    isTyping.value = messageController.text.trim().isNotEmpty;
  }

  void handleSendMessage() {
    if (messageController.text.trim().isEmpty) return;

    messages.add(
      Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderName: 'You',
        content: messageController.text.trim(),
        timestamp: DateTime.now(),
        isCurrentUser: true,
      ),
    );

    messageController.clear();
  }

  void handleAttachment() {
    // Handle attachment functionality
    print('Attachment button pressed');
  }

  void handleVoiceRecording() {
    // Handle voice recording functionality
    print('Voice recording started');
  }

  // Get filtered chats based on selected tab
  List<ChatItem> get filteredChats {
    if (selectedIndex.value == 0) {
      return _allChats; // Show all chats
    } else {
      String selectedCategory = tabs[selectedIndex.value];
      return _allChats.where((chat) => chat.category == selectedCategory).toList();
    }
  }

  // Method to show start chat dialog
  void showStartChatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const StartChatDialog(),
    );
  }

  // Method to add new chat (you can expand this later)
  void addChat(ChatItem chat) {
    _allChats.add(chat);
  }

  // Method to update unread count
  void updateUnreadCount(int index, int count) {
    _allChats[index] = ChatItem(
      initial: _allChats[index].initial,
      backgroundColor: _allChats[index].backgroundColor,
      title: _allChats[index].title,
      subtitle: _allChats[index].subtitle,
      unreadCount: count,
      category: _allChats[index].category,
    );
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }
}