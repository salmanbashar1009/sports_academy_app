import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/widgets/comments_widgets.dart';
import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/widgets/create_post_dialog.dart';
import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/widgets/post_card.dart';
import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/widgets/searchbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/notice_board_modules_controller.dart';

class NoticeBoardModulesView extends GetView<NoticeBoardModulesController> {
  NoticeBoardModulesView({super.key});
  @override
  final NoticeBoardModulesController controller = Get.put(NoticeBoardModulesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Utils.buildAppBarTitle(
              context: context,
              title: 'Notice Board',
              textColor: AppColors.secondaryColor,
              backgroundColor: AppColors.primaryColor,
              iconPath: AppIcons.Noticeicon,
              elevation: 0,
            ),

            // Header (search + create)
            _buildHeader(context),

            // New posts banner
            _buildNewPostsBanner(),

            // Posts list
            Expanded(
              child: Obx(
                    () => ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.posts.length + 1,
                  itemBuilder: (context, index) {
                    if (index == controller.posts.length) {
                      return _buildPinnedSection();
                    }
                    return PostCard(
                      post: controller.posts[index],
                      onLike: () => controller.likePost(index),
                      onComment: () => _showCommentDialog(index),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 122),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: SearchBarWidget(),
          ),
          const SizedBox(width: 12),
          Utils.primaryButton(
            context: context,
            title: '+ Create Post',
            backgroundColor: AppColors.secondaryColor,
            height: 48.h,
            width: 130.h,
            radius: 16.sp,
            onTap: _showCreatePostDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildNewPostsBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.amber[300]!, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded,
              color: Colors.amber[700], size: 18),
          const SizedBox(width: 8),
          Text(
            'New posts available – ',
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
            ),
          ),
          Text(
            'Tap to refresh',
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinnedSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      constraints: const BoxConstraints(
        maxWidth: 350,
        minHeight: 119,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x1A2A80A9), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Pinned',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0x1A2F7FA6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Season Kicks Off - Apr 12',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2F7FA6),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Check kickoff meeting notes.',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showCreatePostDialog() {
    Get.dialog(
      CreatePostDialog(
        onPostCreated: (title, content) {
          controller.createPost(title, content);
        },
      ),
    );
  }

  void _showCommentDialog(int index) {
    Get.dialog(
      CommentDialog(
        onCommentPosted: (comment) {
          controller.addComment(index);
        },
      ),
    );
  }
}