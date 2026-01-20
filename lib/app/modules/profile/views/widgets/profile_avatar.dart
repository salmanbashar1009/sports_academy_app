import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;

  const ProfileAvatar({super.key, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primaryColor, width: 1.1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(28),
            blurRadius: 2,
            offset: const Offset(0, 1),
            spreadRadius: -1,
          ),
        ],
      ),
      child: _buildImageWidget(),
    );
  }

  Widget _buildImageWidget() {
    // If imageUrl is provided, valid, and not empty, load it from network
    if (imageUrl != null && Utils.isValidImageUrl(imageUrl)) {
      return ClipOval(
        child: Image.network(
          imageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Show icon if image fails to load
            return Container(
              color: AppColors.greyColor.withOpacity(0.2),
              child: Icon(
                Icons.person,
                size: 50,
                color: AppColors.greyColor,
              ),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
        ),
      );
    }

    // Fallback to icon if no image URL
    return Container(
      color: AppColors.greyColor.withOpacity(0.2),
      child: Icon(
        Icons.person,
        size: 50,
        color: AppColors.greyColor,
      ),
    );
  }
}
