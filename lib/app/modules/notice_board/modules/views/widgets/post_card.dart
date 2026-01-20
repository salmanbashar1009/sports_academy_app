// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';

import '../../controllers/notice_board_modules_controller.dart';
import 'edit_post_dialog.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback? onTap;
  final NoticeBoardModulesController controller;

  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onComment,
    this.onTap,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final String avatarLetter = (post.author.isNotEmpty)
        ? post.author[0].toUpperCase()
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x0ff5d94d), // Keep your original background
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6A780), width: 1),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: CircleAvatar(
                    backgroundColor: Colors.grey[300],
                    radius: 20,
                    backgroundImage: post.authorImageUrl != null
                        ? NetworkImage(post.authorImageUrl!)
                        : null,
                    child: post.authorImageUrl == null
                        ? Icon(Icons.person, color: Colors.grey[700], size: 20)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            post.author,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: post.role == 'Admin'
                                  ? Colors.blue[50]
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              post.role,
                              style: TextStyle(
                                fontSize: 12,
                                color: post.role == 'Admin'
                                    ? Colors.blue[700]
                                    : Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '• ${post.time}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                          const Spacer(),
                          // Edit and Delete buttons - only show if user is the owner
                          FutureBuilder<String?>(
                            future: _getUserId(),
                            builder: (context, snapshot) {
                              // Check if current user is the post creator
                              final isOwner =
                                  snapshot.hasData &&
                                  snapshot.data == post.creatorId;

                              if (!isOwner) {
                                return const SizedBox.shrink();
                              }

                              return GestureDetector(
                                onTap: () => _showEditPostDialog(context),
                                child: const Icon(Icons.edit, size: 20),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Title
            if (post.title.isNotEmpty)
              Text(
                post.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            if (post.title.isNotEmpty) const SizedBox(height: 8),

            // Content
            Text(
              post.content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[800],
                height: 1.4,
              ),
            ),

            // Images if available
            if (post.media.isNotEmpty) ...[
              const SizedBox(height: 12),
              if (post.media.length == 1)
                // Single image - show full width
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Utils.isValidImageUrl(post.media[0])
                      ? Image.network(
                          post.media[0],
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 250,
                              color: Colors.grey.shade300,
                              child: Icon(Icons.person, size: 60),
                            );
                          },
                        )
                      : Container(
                          width: double.infinity,
                          height: 250,
                          color: Colors.grey.shade300,
                          child: Icon(Icons.person, size: 60),
                        ),
                )
              else
                // Multiple images - show horizontal scrollable list
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: post.media.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index == post.media.length - 1 ? 0 : 8,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Utils.isValidImageUrl(post.media[index])
                              ? Image.network(
                                  post.media[index],
                                  width: 200,
                                  height: 200,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 200,
                                      height: 200,
                                      color: Colors.grey.shade300,
                                      child: Icon(Icons.person, size: 50),
                                    );
                                  },
                                )
                              : Container(
                                  width: 200,
                                  height: 200,
                                  color: Colors.grey.shade300,
                                  child: Icon(Icons.person, size: 50),
                                ),
                        ),
                      );
                    },
                  ),
                ),
            ],

            const SizedBox(height: 12),

            // Actions
            Row(
              children: [
                FutureBuilder<String?>(
                  future: _getUserId(),
                  builder: (context, snapshot) {
                    final currentUserId = snapshot.data;
                    final hasLiked =
                        currentUserId != null &&
                        post.likedBy.contains(currentUserId);

                    return _ActionButton(
                      icon: hasLiked ? Icons.favorite : Icons.favorite_border,
                      label: post.likes.toString(),
                      color: hasLiked ? Colors.red : Colors.grey,
                      onTap: hasLiked ? null : onLike,
                      enabled: !hasLiked,
                    );
                  },
                ),
                const SizedBox(width: 16),
                _ActionButton(
                  icon: Icons.chat_bubble_outline,
                  label: post.comments.toString(),
                  color: Colors.grey,
                  onTap: onComment,
                  enabled: true,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _sharePost(context),
                  child: _ShareButton(icon: Icons.share, label: 'Share'),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    _showDeleteConfirmation(context);
                  },
                  child: _ShareButton(
                    icon: Icons.delete,
                    label: 'Delete',
                    isDelete: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _getUserId() async {
    const storage = FlutterSecureStorage();
    return await storage.read(key: 'userId');
  }

  void _showEditPostDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => EditPostDialog(
        post: post,
        controller: controller,
        onPostUpdated: () {
          // Post has been updated, trigger refresh
          // The dialog will have called controller.fetchPosts()
        },
      ),
    );
  }

  Future<void> _sharePost(BuildContext context) async {
    final success = await controller.sharePost(post.id);
    if (success) {
      Fluttertoast.showToast(
        msg: 'Post shared successfully',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } else {
      Fluttertoast.showToast(
        msg: 'Failed to share post',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text(
          'Are you sure you want to delete this post? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              // Call delete API
              final success = await controller.deletePost(post.id);

              if (success) {
                Fluttertoast.showToast(
                  msg: 'Post deleted successfully',
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                  backgroundColor: Colors.green,
                  textColor: Colors.white,
                  fontSize: 16.0,
                );
              } else {
                Fluttertoast.showToast(
                  msg: 'Failed to delete post',
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                  backgroundColor: Colors.red,
                  textColor: Colors.white,
                  fontSize: 16.0,
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool enabled;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDelete;
  const _ShareButton({
    required this.icon,
    required this.label,
    this.isDelete = false,
  });
  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isDelete
        ? const Color(0xFFD73956) // Semi-transparent red
        : const Color(0xFF2F7FA6); // Solid turquoise
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
