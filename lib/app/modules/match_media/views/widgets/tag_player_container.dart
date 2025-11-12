import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/match_media/controllers/match_media_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class TagPlayerContainer extends StatelessWidget {
  const TagPlayerContainer({super.key, required this.controller});

  final MatchMediaController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4.h,
      children: [
        // Title
         Text(
          "Tag Player (Tag someone with you)",
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.greyColor,
          ),
        ),

        // Input Field with Chips
       Obx(()=>Container(
         padding:  EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
         decoration: BoxDecoration(
           color: Colors.white,
           borderRadius: BorderRadius.circular(10.r),
           border: Border.all(color: AppColors.strokeColor),

         ),
         child: Row(
           crossAxisAlignment: CrossAxisAlignment.center,
           children: [
             // Dynamic Tags
             Expanded(
               child: Wrap(
                 spacing: 8,
                 runSpacing: 4,
                 children: [
                   // Render tagged players
                   ...controller.taggedPlayers.map((name) => Chip(
                     label: Text(
                       '@$name',
                       style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w400,color: Color(0xFF010101).withAlpha(128)),
                     ),
                     backgroundColor: AppColors.primaryColor,
                     deleteIcon:  Icon(Icons.close, size: 16.r),
                     onDeleted: () => controller.removeTag(name),
                     shape: RoundedRectangleBorder(
                       borderRadius: BorderRadius.circular(20.r),
                       side: BorderSide(color: AppColors.strokeColor.withAlpha(125)),
                     ),
                   )),

                   // Input Field (inline)
                   IntrinsicWidth(
                     child: TextField(
                       controller:controller.textController,
                       focusNode: controller.focusNode,
                       decoration: const InputDecoration(
                         hintText: 'Type name...',
                         hintStyle: TextStyle(color: Colors.grey),
                         border: InputBorder.none,
                         isDense: false,
                         contentPadding: EdgeInsets.zero,
                       ),
                       style:  Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w400,color: Color(0xFF010101).withAlpha(128)),
                       onSubmitted: (value) {
                         if (value.trim().isNotEmpty) {
                           final cleanName = value.trim()[0].toUpperCase() +
                               value.trim().substring(1).toLowerCase();
                           controller.addTag(cleanName);
                           controller.focusNode.requestFocus();
                         }
                       },
                       inputFormatters: [
                         FilteringTextInputFormatter.allow(
                             RegExp(r'[a-zA-Z\s]')),
                       ],
                     ),
                   ),
                 ],
               ),
             ),
           ],
         ),
       ))
      ],
    );
  }
}
