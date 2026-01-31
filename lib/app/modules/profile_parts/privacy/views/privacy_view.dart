import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/privacy_controller.dart';

class PrivacyView extends GetView<PrivacyController> {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "Privacy policy",
          // iconPath: 'assets/icons/aboutus.png', // Keeping consistent with Terms of Service view or restoring if desired
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Padding(
          padding: EdgeInsets.all(20.r),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(13),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.r),
              child: HtmlWidget(
                controller.htmlContent,
                textStyle: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF757575),
                  height: 1.6,
                  fontFamily: 'Poppins',
                ),
                customStylesBuilder: (element) {
                  if (element.localName == 'h2') {
                    return {
                      'font-weight': 'bold',
                      'font-size': '16px',
                      'color': '#2F7FA6',
                      'margin-top': '24px',
                      'margin-bottom': '12px',
                    };
                  }
                  if (element.localName == 'h3') {
                    return {
                      'font-weight': '600',
                      'font-size': '14px',
                      'color': '#333333',
                      'margin-top': '16px',
                      'margin-bottom': '8px',
                    };
                  }
                  if (element.localName == 'p') {
                    return {
                      'margin-bottom': '12px',
                    };
                  }
                  if (element.localName == 'li') {
                    return {
                      'margin-bottom': '8px',
                    };
                  }
                  return null;
                },
              ),
            ),
          ),
        );
      }),
    );
  }
}
