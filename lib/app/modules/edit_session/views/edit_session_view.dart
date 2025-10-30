import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../core/utils/utils.dart';
import '../../session_form/views/session_form_view.dart';
import '../controllers/edit_session_controller.dart';

class EditSessionView extends GetView<EditSessionController> {
  const EditSessionView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body:  Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: "Edit Session",
            icon: Icons.calendar_today_outlined,
          ),
      
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SessionFormView(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
