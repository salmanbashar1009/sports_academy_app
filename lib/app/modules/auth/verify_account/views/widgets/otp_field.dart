import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../controllers/verify_account_controller.dart';

class OtpField extends StatelessWidget {
  const OtpField({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VerifyAccountController>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: PinCodeTextField(
        length: 6,
        obscureText: false,
        animationType: AnimationType.fade,
        pinTheme: PinTheme(
          shape: PinCodeFieldShape.box,
          borderRadius: BorderRadius.circular(12.r),
          borderWidth: 0.5,
          fieldHeight: 50.h,
          fieldWidth: 40.w,
          activeFillColor: Colors.white,
          inactiveFillColor: Colors.white,
          selectedFillColor: Colors.white,
          activeColor: Colors.green,

          ///AppColors.secondaryColor,
          inactiveColor: Color(0xFFA1A1A1).withAlpha(100),
          selectedColor: Colors.green,
          fieldOuterPadding: EdgeInsets.symmetric(horizontal: 2),
        ),
        animationDuration: Duration(milliseconds: 300),
        backgroundColor: Colors.transparent,
        enableActiveFill: true,
        onCompleted: (value) {
          controller.otp.value = value;
          debugPrint("📝 OTP Completed: $value");
        },
        onChanged: (value) {
          controller.otp.value = value;
          debugPrint("🔄 OTP Changed: $value (Length: ${value.length})");
        },
        appContext: context,
      ),
    );
  }
}
