// ignore_for_file: use_super_parameters

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';

class PlayerWidget extends StatelessWidget {
  /// Position from top
  final double top;

  /// Position from left (optional)
  final double? left;

  /// Position from right (optional)
  final double? right;

  /// Player number to display
  final String? number;

  /// Image URL or asset path
  final String? imageUrl;

  /// Set to true if imageUrl is an asset path, false for network URL
  final bool isAsset;

  /// Container width
  final double? width;

  /// Container height
  final double? height;

  /// Avatar image width
  final double? avatarWidth;

  /// Avatar image height
  final double? avatarHeight;

  /// Badge size
  final double? badgeSize;

  /// Border color
  final Color? borderColor;

  /// Border width
  final double? borderWidth;

  /// Badge background color
  final Color? badgeColor;

  /// Placeholder background color
  final Color? placeholderColor;

  /// Text style for number in placeholder
  final TextStyle? numberTextStyle;

  /// Text style for number in badge
  final TextStyle? badgeTextStyle;

  const PlayerWidget({
    Key? key,
    required this.top,
    this.left,
    this.right,
    this.number,
    this.imageUrl,
    this.isAsset = false,
    this.width,
    this.height,
    this.avatarWidth,
    this.avatarHeight,
    this.badgeSize,
    this.borderColor,
    this.borderWidth,
    this.badgeColor,
    this.placeholderColor,
    this.numberTextStyle,
    this.badgeTextStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final containerWidth = width ?? 50.w;
    final containerHeight = height ?? 50.h;
    final imgWidth = avatarWidth ?? 40.w;
    final imgHeight = avatarHeight ?? 37.h;
    final badge = badgeSize ?? 20.w;
    final border = borderColor ?? Colors.white;
    final bWidth = borderWidth ?? 2;
    final badgeCol = badgeColor ?? Colors.red;
    final placeholder = placeholderColor ?? Colors.grey[400];

    return Positioned(
      top: top,
      left: left,
      right: right,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Player circle background
            Container(
              width: containerWidth,
              height: containerHeight,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: border, width: bWidth),
              ),
            ),
            // Player avatar
            if (imageUrl != null && Utils.isValidImageUrl(imageUrl))
              ClipRRect(
                borderRadius: BorderRadius.circular(50.r),
                child: isAsset
                    ? Image.asset(
                        imageUrl!,
                        width: imgWidth,
                        height: imgHeight,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholder(
                            imgWidth,
                            imgHeight,
                            placeholder,
                          );
                        },
                      )
                    : Image.network(
                        imageUrl!,
                        width: imgWidth,
                        height: imgHeight,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholder(
                            imgWidth,
                            imgHeight,
                            placeholder,
                          );
                        },
                      ),
              )
            else
              _buildPlaceholder(imgWidth, imgHeight, placeholder),
            // Player number badge
            if (number != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: badge,
                  height: badge,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: badgeCol,
                    border: Border.all(color: border, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      number!,
                      style:
                          badgeTextStyle ??
                          TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.sp,
                          ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(double width, double height, Color? color) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Center(
        child: Icon(Icons.person, color: Colors.white, size: width * 0.6),
      ),
    );
  }
}
