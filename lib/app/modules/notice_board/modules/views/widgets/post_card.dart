// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';

import '../../controllers/notice_board_modules_controller.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback? onTap;

  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onComment,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String avatarLetter = (post.author.isNotEmpty)
        ? post.author[0].toUpperCase()
        : '?';

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0x0ff5d94d), // Keep your original background
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD6A780), width: 1),
        ),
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
                    radius: 20,
                    backgroundColor: Colors.grey.shade200,
                    child: post.author.isNotEmpty
                        ? Image.asset(
                            'assets/avatars/.png',
                            fit: BoxFit.cover,
                          )
                        : Icon(Icons.person, color: Colors.grey),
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
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Content
            Text(
              post.content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[800],
                height: 1.4,
              ),
            ),

            // Image if available
            if (post.imageUrl != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  post.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Actions
            Row(
              children: [
                _ActionButton(
                  icon: Icons.favorite,
                  label: post.likes.toString(),
                  color: Colors.red,
                  onTap: onLike,
                ),
                const SizedBox(width: 16),
                _ActionButton(
                  icon: Icons.chat_bubble_outline,
                  label: post.comments.toString(),
                  color: Colors.grey,
                  onTap: onComment,
                ),
                // const Spacer(),
                // _ShareButton(
                //   icon: Icons.share,
                //   label: 'Share'
                //   ),
                // const SizedBox(width: 8),
                // _ShareButton(
                //   icon: Icons.delete_outline,
                //   label: 'Delete',
                //   isDelete: true,
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
        ],
      ),
    );
  }
}

// class _ShareButton extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final bool isDelete;
//   const _ShareButton({
//     required this.icon,
//     required this.label,
//     this.isDelete = false,
//   });
//   @override
//   Widget build(BuildContext context) {
//     final Color backgroundColor = isDelete
//         ? const Color(0xFFD73956) // Semi-transparent red
//         : const Color(0xFF2F7FA6); // Solid turquoise
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: backgroundColor,
//         borderRadius: BorderRadius.circular(6),
//       ),
//       child: Row(
//         children: [
//           Icon(icon, color: Colors.white, size: 16),
//           const SizedBox(width: 6),
//           Text(
//             label,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
