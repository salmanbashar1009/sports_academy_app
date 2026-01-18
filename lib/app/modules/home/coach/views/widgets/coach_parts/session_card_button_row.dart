import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/utils/utils.dart';
import '../../../controllers/home_controller.dart';

class SessionCardButtonRow extends StatelessWidget {
  const SessionCardButtonRow({
    super.key,
    required this.controller,
    required this.session,
    required this.sessionIndex,
  });

  final HomeController controller;
  final UpcomingSession session;
  final int sessionIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: List.generate(3, (index) {
        final buttons = [
          {'label': 'View', 'color': Colors.green},
          {'label': 'Edit', 'color': Colors.yellow},
          {'label': 'Cancel', 'color': Colors.red},
        ];

        final button = buttons[index];
        final color = button['color'] as MaterialColor;
        final label = button['label'] as String;

        return FittedBox(
          child: Padding(
            padding: EdgeInsets.only(
              right: index != buttons.length - 1 ? 14.w : 0,
            ),
            child: Utils.primaryButton(
              context: context,
              width: 80.w,
              height: 35.h,
              radius: 8.r,
              borderColor: color,
              textColor: label == 'Edit' ? Colors.black : color,
              fontSize: 14.sp,
              backgroundColor: color.shade100.withAlpha(100),
              title: button['label'] as String,
              onTap: () {
                switch (label) {
                  case 'View':
                    controller.viewSession(session); // Pass session object
                    break;
                  case 'Cancel':
                    controller.cancelSession(
                      sessionIndex,
                      session,
                    ); // Pass session with index
                    break;
                  case 'Edit':
                    controller.editSession(session); // Pass session object
                    break;
                }
              },
            ),
          ),
        );
      }),
    );
  }
}
