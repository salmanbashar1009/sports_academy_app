import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

class AppTextTheme {
  static TextTheme get light => TextTheme(
    /// heading text
    headlineLarge: GoogleFonts.poppins(
      fontSize: 30.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textColor,
    ),
    headlineMedium: GoogleFonts.poppins(
      fontSize: 26.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textColor,
    ),
    headlineSmall: GoogleFonts.poppins(
      fontSize: 24.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textColor,
    ),

    /// title text
    titleLarge: GoogleFonts.leagueSpartan(
      fontSize: 22.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.textColor,
    ),
    titleMedium: GoogleFonts.leagueSpartan(
      fontSize: 20.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.textColor,
    ),

    titleSmall: GoogleFonts.poppins(
      fontSize: 18.sp,
      fontWeight: FontWeight.w500,
      color: AppColors.textColor,
    ),

    bodyLarge: GoogleFonts.leagueSpartan(
      fontSize: 16.sp,
      fontWeight: FontWeight.w500,
      color: AppColors.textColor,
    ),

    bodyMedium: GoogleFonts.poppins(
      fontSize: 14.sp,
      fontWeight: FontWeight.w400,
      color: AppColors.greyColor,
    ),

    /// regular body text
    bodySmall: GoogleFonts.poppins(
      fontSize: 12.sp,
      fontWeight: FontWeight.w400,
      color: AppColors.textColor,
    ),
  );
}
