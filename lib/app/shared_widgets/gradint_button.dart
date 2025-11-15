import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GradientButton extends StatelessWidget {
  final String buttonText;
  final IconData buttonIcon;
  final VoidCallback onButtonPressed;
  final Color gradientStart;
  final Color gradientEnd;
  final double? borderRadius;
  final double? horizontalPadding;
  final double? verticalPadding;
  final double? iconSize;
  final double? fontSize;
  final FontWeight fontWeight;
  final double? minimumWidth;
  final double? minimumHeight;

  const GradientButton({
    Key? key,
    required this.buttonText,
    required this.buttonIcon,
    required this.onButtonPressed,
    required this.gradientStart,
    required this.gradientEnd,
    this.borderRadius,
    this.horizontalPadding,
    this.verticalPadding,
    this.iconSize,
    this.fontSize,
    this.fontWeight = FontWeight.bold,
    this.minimumWidth,
    this.minimumHeight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius ?? 14.r),
        gradient: LinearGradient(
          colors: [gradientStart, gradientEnd],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: onButtonPressed,
        icon: Icon(
          buttonIcon,
          color: Colors.white,
          size: iconSize ?? 18.sp,
        ),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            buttonText,
            style: TextStyle(
              fontSize: fontSize ?? 13.sp,
              color: Colors.white,
              fontWeight: fontWeight,
            ),
          ),
        ),
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding ?? 12.w,
            vertical: verticalPadding ?? 10.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 14.r),
          ),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          minimumSize: Size(
            minimumWidth ?? 60.w,
            minimumHeight ?? 40.h,
          ),
        ),
      ),
    );
  }
}