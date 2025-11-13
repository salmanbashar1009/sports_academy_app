import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/noticeboard_controller.dart';

class NoticeboardView extends GetView<NoticeboardController> {
  const NoticeboardView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NoticeboardView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'NoticeboardView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
