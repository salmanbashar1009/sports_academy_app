import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/match_media/controllers/match_media_controller.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/player_selection_container.dart';
import 'package:bikelog_strive_app/app/shared_widgets/file_picker_conteiner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AddMediaScreen extends StatelessWidget {
   AddMediaScreen({super.key});
  
  final MatchMediaController controller = Get.put(MatchMediaController());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Utils.buildAppBarTitle(
          context: context,
          title: 'Match Media Gallery',
          onTap: controller.toggleAddMedia,
          icon: Icons.photo_library_outlined,
          iconColor: Color(0xFF1E546E),
        ),
        Padding(
          padding:  EdgeInsets.symmetric(horizontal: 20.h),
          child: Column(
            children: [
              SizedBox(height: 60.h),
              FilePickerContainer(onTap: () {}),
              SizedBox(height: 24.h),
              PlayerSelectionContainer()
            ],
          ),
        ),

      ],
    );
  }
}
