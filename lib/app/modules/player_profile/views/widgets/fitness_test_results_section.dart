import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:intl/intl.dart';

class FitnessTestResultsSection extends StatefulWidget {
  final dynamic profile;
  final VoidCallback onAddFitnessTest;

  const FitnessTestResultsSection({
    super.key,
    required this.profile,
    required this.onAddFitnessTest,
  });

  @override
  State<FitnessTestResultsSection> createState() =>
      _FitnessTestResultsSectionState();
}

class _FitnessTestResultsSectionState extends State<FitnessTestResultsSection> {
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
        if (widget.profile.fitnessTestResults != null &&
            widget.profile.fitnessTestResults!.isNotEmpty)
          _buildFitnessTestCards()
        else
          _buildEmptyState('No fitness test results yet'),
        SizedBox(height: 24.h),
        _buildAddButton(widget.onAddFitnessTest),
        SizedBox(height: 24.h),
      ],
    );
  }

  /// New card-based layout instead of table
  Widget _buildFitnessTestCards() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.profile.fitnessTestResults!.length,
      separatorBuilder: (context, index) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        final testData = widget.profile.fitnessTestResults![index];
        final test = _parseTestData(testData);
        final testId = testData['_id']?.toString() ?? '';
        return _buildTestCard(test, testId);
      },
    );
  }

  /// Enhanced card widget with better visual hierarchy
  Widget _buildTestCard(Map<String, String> test, String testId) {
    final isImproved = test['change']?.startsWith('+') ?? false;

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
          // Left: Test Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Discipline with dot indicator
                Row(
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.h,
                      decoration: BoxDecoration(
                        color: isImproved
                            ? Color(0xFF2E7D32)
                            : Color(0xFFC62828),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        test['discipline'] ?? 'N/A',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                // Test name and change
                Row(
                  children: [
                    Text(
                      test['testName'] ?? 'N/A',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF666666),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: isImproved
                            ? Color(0xFFE8F5E9)
                            : Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        test['change'] ?? '-',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: isImproved
                              ? Color(0xFF2E7D32)
                              : Color(0xFFC62828),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 8.w),
                // Scores and dates in compact format
                Text(
                  'Score: ${test['score'] ?? 'N/A'} | Best: ${test['bestScore'] ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF555555),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Date: ${test['date'] ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF666666),
                  ),
                ),
                if (test['notes'] != null &&
                    test['notes']!.isNotEmpty &&
                    test['notes'] != 'N/A') ...[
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
                      test['notes'] ?? '',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF555555),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                    color: Color(0xFF2E7D32),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF2E7D32).withOpacity(0.3),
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
                  _deleteFitnessTest(testId);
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

  Map<String, String> _parseTestData(dynamic testData) {
    String discipline = 'N/A';
    String testName = 'N/A';
    String score = 'N/A';
    String bestScore = 'N/A';
    String change = '-';
    String date = 'N/A';
    String notes = 'N/A';

    if (testData is Map<String, dynamic>) {
      discipline = testData['discipline']?.toString() ?? 'N/A';
      testName = testData['testName']?.toString() ?? 'N/A';
      score = testData['score']?.toString() ?? 'N/A';
      change = testData['change']?.toString() ?? '-';
      // Format the date from ISO 8601 to readable format
      date = _formatDate(testData['date']?.toString() ?? 'N/A');
      // API returns 'note' not 'notes'
      notes =
          testData['note']?.toString() ??
          testData['notes']?.toString() ??
          'N/A';

      // Calculate the best score across all tests of the same type
      bestScore = _calculateBestScoreForTestType(testName, score);
    }

    return {
      'discipline': discipline,
      'testName': testName,
      'score': score,
      'bestScore': bestScore,
      'change': change,
      'date': date,
      'notes': notes,
    };
  }

  String _calculateBestScoreForTestType(String testName, String currentScore) {
    if (testName == 'N/A' ||
        widget.profile.fitnessTestResults == null ||
        widget.profile.fitnessTestResults!.isEmpty) {
      return currentScore;
    }

    try {
      // Find all scores for this test type
      final scoresForTestType = <double>[];

      for (final test in widget.profile.fitnessTestResults!) {
        if (test is Map<String, dynamic>) {
          final testNameInList = test['testName']?.toString() ?? '';
          if (testNameInList == testName) {
            final scoreValue = double.tryParse(
              test['score']?.toString() ?? '0',
            );
            if (scoreValue != null) {
              scoresForTestType.add(scoreValue);
            }
          }
        }
      }

      // Return the maximum score, or current score if no valid scores found
      if (scoresForTestType.isEmpty) {
        return currentScore;
      }

      final maxScore = scoresForTestType.reduce((a, b) => a > b ? a : b);
      return maxScore.toStringAsFixed(
        maxScore.truncateToDouble() == maxScore ? 0 : 1,
      );
    } catch (e) {
      return currentScore;
    }
  }

  String _formatDate(String dateString) {
    try {
      if (dateString == 'N/A' || dateString.isEmpty) return 'N/A';
      final dateTime = DateTime.parse(dateString);
      return DateFormat('MMM dd, yyyy').format(dateTime);
    } catch (e) {
      return dateString;
    }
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
        gradient: LinearGradient(
          colors: [
            AppColors.secondaryColor,
            AppColors.secondaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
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
              Icon(Icons.add_circle_outline, color: Colors.white, size: 22.sp),
              SizedBox(width: 8.w),
              Text(
                'Add Fitness Test',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.sp,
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

  Future<void> _deleteFitnessTest(String testId) async {
    if (testId.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Error: Invalid test ID',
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
        'http://76.13.22.47:5100/api/v1/profile/$profileId/fitness-tests/$testId',
        options: Options(method: 'DELETE', headers: headers),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        // Remove test from list immediately
        if (widget.profile.fitnessTestResults != null) {
          widget.profile.fitnessTestResults!.removeWhere(
            (test) => test['_id']?.toString() == testId,
          );
        }

        // Trigger UI rebuild
        setState(() {});

        Fluttertoast.showToast(
          msg: 'Fitness test deleted successfully',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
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
