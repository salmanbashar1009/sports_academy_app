import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';

class FitnessTestResultsSection extends StatelessWidget {
  final dynamic profile;
  final VoidCallback onAddFitnessTest;

  const FitnessTestResultsSection({
    super.key,
    required this.profile,
    required this.onAddFitnessTest,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fitness Test Results',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 12.h),
        if (profile.fitnessTestResults != null &&
            profile.fitnessTestResults!.isNotEmpty)
          _buildFitnessTestTable()
        else
          _buildEmptyState('No fitness test results yet'),
        SizedBox(height: 24.h),
        _buildAddButton(onAddFitnessTest),
        SizedBox(height: 24.h),
      ],
    );
  }

  Widget _buildFitnessTestTable() {
    return Container(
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
            itemCount: profile.fitnessTestResults!.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: Colors.grey.shade300),
            itemBuilder: (context, index) {
              final testData = profile.fitnessTestResults![index];
              final test = _parseTestData(testData);
              return _buildTestRow(test);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(flex: 2, child: _buildHeaderCell('Discipline')),
          Expanded(child: _buildHeaderCell('Test Name', center: true)),
          Expanded(child: _buildHeaderCell('Score', center: true)),
          Expanded(child: _buildHeaderCell('Best Score', center: true)),
          Expanded(child: _buildHeaderCell('Change', center: true)),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String label, {bool center = false}) {
    return Text(
      label,
      textAlign: center ? TextAlign.center : TextAlign.left,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 11.sp,
        color: AppColors.secondaryColor,
      ),
    );
  }

  Widget _buildTestRow(Map<String, String> test) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              test['discipline'] ?? 'N/A',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.secondaryColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              test['testName'] ?? 'N/A',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Text(
              test['score'] ?? 'N/A',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Text(
              test['bestScore'] ?? 'N/A',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    '-',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 2.w),
                Icon(
                  Icons.chevron_right,
                  size: 18.sp,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, String> _parseTestData(dynamic testData) {
    String discipline = 'N/A';
    String testName = 'N/A';
    String score = 'N/A';
    String bestScore = 'N/A';

    if (testData is Map<String, dynamic>) {
      discipline = testData['discipline']?.toString() ?? 'N/A';
      testName = testData['testName']?.toString() ?? 'N/A';
      score = testData['score']?.toString() ?? 'N/A';
      bestScore = testData['bestScore']?.toString() ?? score;
    }

    return {
      'discipline': discipline,
      'testName': testName,
      'score': score,
      'bestScore': bestScore,
    };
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
        color: AppColors.secondaryColor,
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
                'Add Fitness',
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
