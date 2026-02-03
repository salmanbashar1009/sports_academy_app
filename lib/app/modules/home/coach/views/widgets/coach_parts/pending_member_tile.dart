import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/src/extensions/string_extensions.dart';
import '../../../../../profile_parts/player_request/controllers/player_request_controller.dart';

class PendingMemberTile extends StatelessWidget {
  final PlayerRequest member;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const PendingMemberTile({
    super.key,
    required this.member,
    required this.onApprove,
    required this.onReject,
  });

  String _getInitials(String name) {
    List<String> names = name.split(" ");
    if (names.length >= 2) {
      return "${names[0][0]}${names[1][0]}".toUpperCase();
    } else if (names.isNotEmpty && names[0].isNotEmpty) {
      return names[0][0].toUpperCase();
    }
    return "?";
  }

  String _getRoleDisplayName(String role) {
    switch (role.toLowerCase()) {
      case 'coach':
        return 'Management';
      case 'stat':
        return 'Stats';
      case 'selector':
        return 'Selector';
      case 'strengthcoach':
        return 'Strength Coach';
      case 'player':
        return 'Player';
      case 'parent':
        return 'Parent';
      default:
        return role.capitalizeFirst ?? role;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 335.w,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.00, 0.50),
          end: const Alignment(1.00, 0.50),
          colors: [const Color(0xFFFFF9F5), const Color(0x4CFFE5D9)],
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 1,
            color: Color(0x7FFFD6A7),
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar Section
          Container(
            width: 44.w,
            height: 44.w,
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                side: const BorderSide(width: 2, color: Colors.white),
                borderRadius: BorderRadius.circular(22.r),
              ),
              shadows: const [
                BoxShadow(
                  color: Color(0x19000000),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                  spreadRadius: -1,
                ),
                BoxShadow(
                  color: Color(0x19000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                  spreadRadius: 0,
                )
              ],
            ),
            child: Container(
              margin: EdgeInsets.all(2.w),
              decoration: ShapeDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFE5D9), Color(0xFFFFCDB2)],
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              child: Center(
                child: Text(
                  _getInitials(member.name),
                  style: TextStyle(
                    color: const Color(0xFF7E2A0B),
                    fontSize: 16.sp,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // Info Section
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF101727),
                          fontSize: 15.sp,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: ShapeDecoration(
                        color: const Color(0x192F7FA6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        _getRoleDisplayName(member.role),
                        style: TextStyle(
                          color: const Color(0xFF1C4D65),
                          fontSize: 10.sp,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  member.email,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF697282),
                    fontSize: 12.sp,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          // Buttons Section
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: onApprove,
                child: Container(
                  width: 90.w,
                  height: 34.h,
                  decoration: ShapeDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFA8D5B0), Color(0xFFD4EDDA)],
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    shadows: const [
                      BoxShadow(
                        color: Color(0x19000000),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                        spreadRadius: -1,
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline, color: const Color(0xFF0D532B), size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        'Approve',
                        style: TextStyle(
                          color: const Color(0xFF0D532B),
                          fontSize: 12.sp,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: onReject,
                child: Container(
                  width: 90.w,
                  height: 34.h,
                  decoration: ShapeDecoration(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 1, color: Color(0xFFFFC9C9)),
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cancel_outlined, color: const Color(0xFFE62644), size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        'Reject',
                        style: TextStyle(
                          color: const Color(0xFFE62644),
                          fontSize: 12.sp,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
