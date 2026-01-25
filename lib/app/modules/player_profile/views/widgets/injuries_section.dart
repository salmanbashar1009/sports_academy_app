import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../core/constants/app_colors.dart';

class InjuriesSection extends StatefulWidget {
  final dynamic profile;
  final VoidCallback onAddInjury;
  final VoidCallback? onRefresh;

  const InjuriesSection({
    super.key,
    required this.profile,
    required this.onAddInjury,
    this.onRefresh,
  });

  @override
  State<InjuriesSection> createState() => _InjuriesSectionState();
}

class _InjuriesSectionState extends State<InjuriesSection> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Injuries',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 12.h),
        if (widget.profile.injuries != null &&
            widget.profile.injuries!.isNotEmpty)
          _buildInjuriesCards()
        else
          _buildEmptyState('No injuries recorded'),
        SizedBox(height: 12.h),
        _buildAddButton(widget.onAddInjury),
      ],
    );
  }

  Widget _buildInjuriesCards() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.profile.injuries!.length,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final injuryData = widget.profile.injuries![index];
        final injury = _parseInjuryData(injuryData);
        final injuryId = injuryData['_id']?.toString() ?? '';
        return _buildInjuryCard(injury, injuryId);
      },
    );
  }

  Widget _buildInjuryCard(Map<String, String> injury, String injuryId) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Color(0xFFFFE8E8),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Color(0xFFFFD4D4), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Injury Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Injury Type with red dot
                Row(
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.h,
                      decoration: BoxDecoration(
                        color: Color(0xFFE62644),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        injury['type'] ?? 'N/A',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF2F7FA6),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                // Compact Single Line Dates
                Text(
                  '${_formatDateCompact(injury['date'] ?? 'N/A')} → ${_formatDateCompact(injury['returnDate'] ?? 'N/A')}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF666666),
                  ),
                ),
                if (injury['notes'] != null && injury['notes']!.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(color: Color(0xFFFFBFBF), width: 1),
                    ),
                    child: Text(
                      injury['notes'] ?? '',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF555555),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 12.w),
          // Right: Action Buttons
          Column(
            spacing: 8.w,
            children: [
              GestureDetector(
                onTap: () {
                  // Handle edit action
                },
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: AppColors.statWinsText,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.statWinsText.withOpacity(0.3),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(Icons.edit, color: Colors.white, size: 16.sp),
                ),
              ),
              GestureDetector(
                onTap: () {
                  _deleteInjury(injuryId);
                },
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.secondaryColor.withOpacity(0.3),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                    size: 16.sp,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Map<String, String> _parseInjuryData(dynamic injuryData) {
    String type = 'N/A';
    String date = 'N/A';
    String returnDate = 'N/A';
    String notes = '';

    if (injuryData is Map<String, dynamic>) {
      type = injuryData['injuryName']?.toString() ?? 'N/A';
      date = _formatDate(injuryData['date']?.toString());
      returnDate = _formatDate(injuryData['returnDate']?.toString());
      notes = injuryData['note']?.toString() ?? '';
    }

    return {
      'type': type,
      'date': date,
      'returnDate': returnDate,
      'notes': notes,
    };
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr == 'N/A') return 'N/A';
    if (dateStr.contains('T')) {
      return dateStr.split('T').first;
    }
    return dateStr;
  }

  String _formatDateCompact(String dateStr) {
    if (dateStr == 'N/A' || dateStr.isEmpty) return 'N/A';

    try {
      // Try to parse the date string
      final dateParts = dateStr.split('-');
      if (dateParts.length == 3) {
        final year = dateParts[0];
        final month = dateParts[1];
        final day = dateParts[2];

        // Format as "02 Jan '26" (single line format with year)
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];

        final monthIndex = int.tryParse(month) ?? 1;
        final monthName = monthIndex >= 1 && monthIndex <= 12
            ? months[monthIndex - 1]
            : month;
        final shortYear = year.substring(2);

        return '${day.padLeft(2, '0')} $monthName \'$shortYear';
      }
    } catch (e) {
      return dateStr;
    }

    return dateStr;
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12.r),
        color: Colors.grey.shade50,
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.grey.shade500, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey.shade600,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      height: 50.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Color(0xFF2F7FA6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: Color(0xFF2F7FA6), size: 22.sp),
              SizedBox(width: 8.w),
              Text(
                'Add Injury',
                style: TextStyle(
                  color: Color(0xFF2F7FA6),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteInjury(String injuryId) async {
    if (injuryId.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Error: Invalid injury ID',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    try {
      // Get token from secure storage
      const storage = FlutterSecureStorage();
      final token = await storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        if (!mounted) return;
        Fluttertoast.showToast(
          msg: 'Error: Authorization token not found',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return;
      }

      // Get profile ID
      final profileId = widget.profile.id?.toString() ?? '';
      if (profileId.isEmpty) {
        if (!mounted) return;
        Fluttertoast.showToast(
          msg: 'Error: Profile ID not found',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return;
      }

      // Make delete request
      var headers = {'Authorization': token};

      var dio = Dio();
      var response = await dio.request(
        'http://76.13.22.47:5100/api/v1/profile/$profileId/injuries/$injuryId',
        options: Options(method: 'DELETE', headers: headers),
        data: '',
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        // Remove injury from list immediately
        if (widget.profile.injuries != null) {
          widget.profile.injuries!.removeWhere(
            (injury) => injury['_id']?.toString() == injuryId,
          );
        }

        // Trigger UI rebuild
        setState(() {});

        Fluttertoast.showToast(
          msg: 'Injury deleted successfully',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );

        // Call refresh callback if provided
        widget.onRefresh?.call();
      } else {
        if (!mounted) return;
        Fluttertoast.showToast(
          msg: 'Error: ${response.statusMessage}',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      if (!mounted) return;
      Fluttertoast.showToast(
        msg: 'Error: ${e.toString()}',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }
}
