
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionTypeChip extends StatelessWidget {
  const SessionTypeChip({
    super.key, required this.type,

  });

  final String type;

  @override
  Widget build(BuildContext context) {

    final Color? textColor;
    final Color? chipColor;
    switch(type){
      case 'Training':
        textColor = Color(0xFF2F7FA6);
        chipColor = Color(0xFFDBEAFE);
        break;
      case 'Match':
        textColor = Color(0xFF008236);
        chipColor = Color(0xFF008236).withAlpha(51);
        break;
      case 'Match vs Rebels':
        textColor = Color(0xFFFF9800);
        chipColor = Color(0xFFFF9800).withAlpha(51);
        break;

      case 'Personal' :
        textColor = Color(0xFF7C186E);
        chipColor = Color(0xFF7C186E).withAlpha(26);
        break;
      default:
        textColor = Color(0xFF2F7FA6);
        chipColor = Color(0xFFDBEAFE);
    }

    return Container(
      alignment: Alignment.center,

      padding: EdgeInsets.symmetric(horizontal: 6.w,vertical: 3.h),
      decoration: BoxDecoration(
        color:chipColor,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Text(
        type,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 10.sp,
            color: textColor
        ),
      ),
    );
  }
}