import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.size = 100,
  });

  bool get _hasImage => imageUrl?.isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: _decoration,
      child: ClipOval(
        child: _hasImage ? _networkImage() : _fallback(),
      ),
    );
  }

  BoxDecoration get _decoration => BoxDecoration(
    shape: BoxShape.circle,
    color: Colors.transparent,
    border: Border.all(
      color: AppColors.primaryColor,
      width: 1.1.w,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withAlpha(28),
        blurRadius: 2,
        offset: const Offset(0, 1),
        spreadRadius: -1,
      ),
    ],
  );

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
      color: AppColors.greyColor.withOpacity(0.2),
      child: Icon(
        Icons.person,
        size: size * 0.5,
        color: Colors.white70,
      ),
    );
  }
}
