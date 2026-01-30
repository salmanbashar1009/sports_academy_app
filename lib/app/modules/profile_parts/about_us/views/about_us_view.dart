import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/about_us_controller.dart';

class AboutUsView extends GetView<AboutUsController> {
  const AboutUsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "About us",
          // iconPath: 'assets/icons/aboutus.png',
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
                      'font-size': '18px',
                      'color': '#2F7FA6',
                      'margin-top': '20px',
                      'margin-bottom': '12px',
                    };
                  }
                  if (element.localName == 'p') {
                    return {
                      'margin-bottom': '16px',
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
