import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/widgets/comments_widgets.dart';
import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/widgets/create_post_dialog.dart';
import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/widgets/post_card.dart';
import 'package:bikelog_strive_app/app/modules/notice_board/modules/views/widgets/searchbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/services/storage_service/storage_service.dart';
import '../controllers/notice_board_modules_controller.dart';

class NoticeBoardModulesView extends GetView<NoticeBoardModulesController> {
  NoticeBoardModulesView({super.key});

  @override
  final NoticeBoardModulesController controller = Get.put(
    NoticeBoardModulesController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Fixed App Bar
            Builder(
              builder: (context) {
                final role = StorageService().userRole.toLowerCase();
                final bool isPlayerOrParent =
                    role == 'player' || role == 'parent';

                return Utils.buildAppBarTitle(
                  context: context,
                  title: 'Notice Board',
                  textColor: AppColors.secondaryColor,
                  backgroundColor: AppColors.primaryColor,
                  // iconPath: AppIcons.noticeIcon,
                  elevation: 0,
                  showBackButton: !isPlayerOrParent,
                );
              },
            ),

            // The rest of the page is now scrollable
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Header (search + create) - now scrolls
                    _buildHeader(context),

                    // New posts banner - now scrolls
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: Obx(
                        () => controller.hasNewPosts.value
                            ? GestureDetector(
                                onTap: () => controller.refreshPosts(),
                                child: _buildNewPostsBanner(),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    SizedBox(height: 12.h),

                    // Posts list
                    Obx(
                      () => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            // Render all posts
                            ...controller.posts.asMap().entries.map((entry) {
                              int index = entry.key;
                              var post = entry.value;
                              return PostCard(
                                post: post,
                                onLike: () => controller.likePost(index),
                                onComment: () => _showCommentDialog(index),
                                onTap: () =>
                                    _showCommentsBottomSheet(context, post.id),
                                controller: controller,
                              );
                            }),

                            // Pinned Section at the bottom
                            _buildPinnedSection(),

                            // Bottom padding for breathing room
                            SizedBox(height: 20.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            SearchBarWidget(),
            const SizedBox(height: 12),
            Utils.primaryButton(
              context: context,
              title: '+ Create Post',
              backgroundColor: AppColors.secondaryColor,
              height: 48.h,
              width: double.infinity,
              radius: 16.sp,
              onTap: _showCreatePostDialog,
            ),
          ],
        ),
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
          Icon(Icons.warning_amber_rounded, color: Colors.amber[700], size: 18),
          const SizedBox(width: 8),
          Text(
            'New posts available – ',
            style: TextStyle(color: Colors.grey[700], fontSize: 14),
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
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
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
        onPostCreated: (title, content) async {
          await controller.createPost(title, content);
        },
      ),
    );
  }

  void _showCommentDialog(int index) {
    Get.dialog(
      CommentDialog(
        onCommentPosted: (comment) async {
          // Post comment to API
          final postId = controller.posts[index].id;
          final success = await controller.postComment(postId, comment);

          if (success) {
            // Update local comment count
            controller.addComment(index);
          }
        },
      ),
    );
  }

  Future<void> _showCommentsBottomSheet(
    BuildContext context,
    String postId,
  ) async {
    final postDetail = await controller.fetchPostDetails(postId);

    if (context.mounted && postDetail != null) {
      showModalBottomSheet(
        context: context,
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Comments (${postDetail.comments.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: postDetail.comments.isEmpty
                      ? const Center(child: Text('No comments yet'))
                      : ListView.builder(
                          itemCount: postDetail.comments.length,
                          itemBuilder: (context, index) {
                            final comment = postDetail.comments[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundImage:
                                            comment.authorImageUrl != null
                                            ? NetworkImage(
                                                comment.authorImageUrl!,
                                              )
                                            : null,
                                        child: comment.authorImageUrl == null
                                            ? const Icon(Icons.person, size: 16)
                                            : null,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              comment.authorName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                            Text(
                                              comment.text,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (index < postDetail.comments.length - 1)
                                    const Divider(height: 12),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      );
    }
  }

  // Future<void> _openPostDetails(BuildContext context, String postId) async {
  //   final detail = await controller.fetchPostDetails(postId);
  //   if (detail == null) {
  //     Get.snackbar('Error', 'Unable to load post details');
  //     return;
  //   }
  //   final post = detail.post;
  //   Get.dialog(
  //     Dialog(
  //       backgroundColor: Colors.white,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  //       child: SingleChildScrollView(
  //         child: Container(
  //           width: MediaQuery.of(context).size.width * 0.9,
  //           padding: const EdgeInsets.all(16),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   Expanded(
  //                     child: Text(
  //                       post.title.isNotEmpty ? post.title : 'Notice',
  //                       style: const TextStyle(
  //                         fontSize: 18,
  //                         fontWeight: FontWeight.w600,
  //                       ),
  //                     ),
  //                   ),
  //                   InkWell(
  //                     onTap: () => Get.back(),
  //                     child: const Icon(Icons.close),
  //                   ),
  //                 ],
  //               ),
  //               const SizedBox(height: 12),
  //               Row(
  //                 children: [
  //                   CircleAvatar(
  //                     radius: 18,
  //                     backgroundColor: Colors.grey[200],
  //                     child: Text(
  //                       post.author.isNotEmpty
  //                           ? post.author[0].toUpperCase()
  //                           : '?',
  //                     ),
  //                   ),
  //                   const SizedBox(width: 8),
  //                   Expanded(
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           post.author,
  //                           style: const TextStyle(fontWeight: FontWeight.w600),
  //                         ),
  //                         Text(
  //                           post.time.isNotEmpty
  //                               ? post.time
  //                               : (post.dateTime?.toLocal().toString() ?? ''),
  //                           style: TextStyle(
  //                             color: Colors.grey[600],
  //                             fontSize: 12,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               const SizedBox(height: 12),
  //               if (post.imageUrl != null) ...[
  //                 ClipRRect(
  //                   borderRadius: BorderRadius.circular(8),
  //                   child: Image.network(post.imageUrl!, fit: BoxFit.cover),
  //                 ),
  //                 const SizedBox(height: 12),
  //               ],
  //               Text(
  //                 post.content,
  //                 style: TextStyle(color: Colors.grey[800], height: 1.4),
  //               ),
  //               const SizedBox(height: 12),
  //               Row(
  //                 children: [
  //                   Icon(Icons.favorite, color: Colors.red, size: 18),
  //                   const SizedBox(width: 6),
  //                   Text('${post.likes}'),
  //                   const SizedBox(width: 16),
  //                   Icon(
  //                     Icons.chat_bubble_outline,
  //                     color: Colors.grey,
  //                     size: 18,
  //                   ),
  //                   const SizedBox(width: 6),
  //                   Text('${post.comments}'),
  //                 ],
  //               ),
  //               const SizedBox(height: 16),
  //               const Divider(),
  //               const SizedBox(height: 8),
  //               const Text(
  //                 'Comments',
  //                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  //               ),
  //               const SizedBox(height: 8),
  //               ...detail.comments.map(
  //                 (c) => Padding(
  //                   padding: const EdgeInsets.symmetric(vertical: 6),
  //                   child: Row(
  //                     children: [
  //                       CircleAvatar(
  //                         radius: 16,
  //                         backgroundColor: Colors.grey[200],
  //                         backgroundImage: c.authorImageUrl != null
  //                             ? NetworkImage(c.authorImageUrl!)
  //                             : null,
  //                         child: c.authorImageUrl == null
  //                             ? Text(
  //                                 c.authorName.isNotEmpty
  //                                     ? c.authorName[0].toUpperCase()
  //                                     : '?',
  //                               )
  //                             : null,
  //                       ),
  //                       const SizedBox(width: 8),
  //                       Expanded(
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             Text(
  //                               c.authorName,
  //                               style: const TextStyle(
  //                                 fontWeight: FontWeight.w600,
  //                               ),
  //                             ),
  //                             const SizedBox(height: 4),
  //                             Text(c.text),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
}
