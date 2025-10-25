import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/sign_up/views/widgets/sign_up_input_fields.dart';
import 'package:bikelog_strive_app/app/modules/sign_up/views/widgets/signup_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../controllers/sign_up_controller.dart';

class SignUpView extends GetView<SignUpController> {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          surfaceTintColor: Colors.transparent,
          leading: Utils.backButton(context: context)),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// sign up page header
              SignupPageHeader(),
              SignUpInputFields(controller: controller),
              SizedBox(height: 20.h,),
              SizedBox(height: 56.h,)

            ],
          ),
        ),
      ),
    );
  }
}
