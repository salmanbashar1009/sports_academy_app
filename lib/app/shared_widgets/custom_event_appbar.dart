// ignore_for_file: deprecated_member_use, use_super_parameters
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomEventAppbar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onBackPressed;
  final String title;
  final bool showCheckmark;
  final String? category;
  final String? matchType;
  final String? status;
  final DateTime? dateTime;
  final String? location;
  final Color primaryColor;
  final Color textColor;
  final Color subtleColor;

  const CustomEventAppbar({
    Key? key,
    required this.onBackPressed,
    required this.title,
    this.showCheckmark = false,
    this.category,
    this.matchType,
    this.status,
    this.dateTime,
    this.location,
    this.primaryColor = AppColors.secondaryColor,
    this.textColor = AppColors.textColor,
    this.subtleColor = AppColors.greyColor,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(
      (category == null && matchType == null && status == null && dateTime == null && location == null)
          ? kToolbarHeight * 1.5
          : kToolbarHeight * 3.5);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Material(
        elevation: 2,
        color: AppColors.primaryColor,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: onBackPressed,
                      child: Icon(Icons.arrow_back, color: textColor, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.sports_soccer, size: 20, color: primaryColor),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                  softWrap: true,
                                ),
                              ),
                            ],
                          ),
                          if (category != null || matchType != null || status != null) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                if (category != null)
                                  Text(category!, style: TextStyle(fontSize: 14, color: subtleColor)),
                                if (category != null && matchType != null)
                                  Text('•', style: TextStyle(color: subtleColor)),
                                if (matchType != null)
                                  Text(matchType!, style: TextStyle(fontSize: 14, color: subtleColor)),
                                if (status != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      status!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          if (dateTime != null) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.calendar_today, size: 16, color: subtleColor),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _formatDateTime(dateTime!),
                                    style: TextStyle(fontSize: 14, color: textColor),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (location != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.location_on, size: 16, color: subtleColor),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    location!,
                                    style: TextStyle(fontSize: 14, color: textColor),
                                    softWrap: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  static String _formatDateTime(DateTime dateTime) {
    final formatter = DateFormat('EEEE, MMMM d, yyyy \'at\' HH:mm');
    return formatter.format(dateTime);
  }
}
