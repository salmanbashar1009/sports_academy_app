import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InjuriesSection extends StatelessWidget {
  final dynamic profile;
  final VoidCallback onAddInjury;

  const InjuriesSection({
    super.key,
    required this.profile,
    required this.onAddInjury,
  });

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
        if (profile.injuries != null && profile.injuries!.isNotEmpty)
          _buildInjuriesTable()
        else
          _buildEmptyState('No injuries recorded'),
        SizedBox(height: 12.h),
        _buildAddButton(onAddInjury),
      ],
    );
  }

  Widget _buildInjuriesTable() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            children: [
              _buildTableHeader(),
              Divider(height: 1, color: Colors.grey.shade300),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: profile.injuries!.length,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: Colors.grey.shade300),
                itemBuilder: (context, index) {
                  final injuryData = profile.injuries![index];
                  final injury = _parseInjuryData(injuryData);
                  return _buildInjuryRow(injury);
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Injury Type',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11.sp,
                color: Colors.red.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Date',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11.sp,
                color: Colors.red.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Return Date',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11.sp,
                color: Colors.red.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInjuryRow(Map<String, String> injury) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              injury['type'] ?? 'N/A',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.red.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              injury['date'] ?? 'N/A',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Text(
              injury['returnDate'] ?? 'N/A',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, String> _parseInjuryData(dynamic injuryData) {
    String type = 'N/A';
    String date = 'N/A';
    String returnDate = 'N/A';

    if (injuryData is Map<String, dynamic>) {
      type = injuryData['injuryName']?.toString() ?? 'N/A';
      date = _formatDate(injuryData['date']?.toString());
      returnDate = _formatDate(injuryData['returnDate']?.toString());
    }

    return {'type': type, 'date': date, 'returnDate': returnDate};
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr == 'N/A') return 'N/A';
    if (dateStr.contains('T')) {
      return dateStr.split('T').first;
    }
    return dateStr;
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8.r),
        color: Colors.grey.shade50,
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 13.sp,
          color: Colors.grey.shade600,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }

  Widget _buildAddButton(VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      height: 48.h,
      decoration: BoxDecoration(
        color: Colors.red.shade600,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: Colors.white, size: 24.r),
              SizedBox(width: 8.w),
              Text(
                'Add Injury',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
