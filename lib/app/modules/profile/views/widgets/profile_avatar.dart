import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const ProfileAvatar({super.key, this.imageUrl, this.size = 100});

  bool get _hasImage => imageUrl != null && Utils.isValidImageUrl(imageUrl);

  BoxDecoration get _decoration => BoxDecoration(
    border: Border.all(color: AppColors.secondaryColor, width: 3.w),
    shape: BoxShape.circle,
    color: Colors.grey.shade200,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: _decoration,
      child: ClipOval(child: _hasImage ? _networkImage() : _fallback()),
    );
  }

  Widget _networkImage() {
    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(child: CircularProgressIndicator());
      },
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.greyColor.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        size: size * 0.5,
        color: Colors.white70,
      ),
    );
  }
}
