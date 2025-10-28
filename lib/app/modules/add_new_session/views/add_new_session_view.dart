import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/add_new_session_controller.dart';

class AddNewSessionView extends GetView<AddNewSessionController> {
  const AddNewSessionView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Utils.backButton(context: context),
        title: Row(
          children: [

          ],
        ),
      ),
      body: const Center(
        child: Text(
          'AddNewSessionView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
