import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';


class PrivacyAndPolicySection extends StatefulWidget {
  const PrivacyAndPolicySection({super.key});

  @override
  State<PrivacyAndPolicySection> createState() =>
      _PrivacyAndPolicySectionState();
}

class _PrivacyAndPolicySectionState extends State<PrivacyAndPolicySection> {
  bool _isAgree = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6.w,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isAgree = !_isAgree;
            });
          },
          child: Icon(
            _isAgree ? Icons.check_box : Icons.check_box_outline_blank,
            size: 16.r,
            color: _isAgree ? Colors.green : Color(0xFF2F2F2F),
          ),
        ),
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textColor.withAlpha(150),
              fontWeight: FontWeight.w500,
            ),
            children: <TextSpan>[
              TextSpan(text: 'I Agree with '),
              TextSpan(
                text: 'Privacy and Policy',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Color(0xFF050F0C),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
