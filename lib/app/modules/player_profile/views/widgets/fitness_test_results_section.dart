import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../dialogs/edit_fitness_test_dialog.dart';
import '../../controllers/player_profile_controller.dart';

class FitnessTestResultsSection extends StatefulWidget {
  final dynamic profile;
  final VoidCallback onAddFitnessTest;
  final VoidCallback? onRefresh;

  const FitnessTestResultsSection({
    super.key,
    required this.profile,
    required this.onAddFitnessTest,
    this.onRefresh,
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Fitness Test Results',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (widget.profile.fitnessTestResults != null &&
                widget.profile.fitnessTestResults!.isNotEmpty)
              TextButton(
                onPressed: () {
                  // Navigate using Navigator.push to fitness test history
                  Navigator.push(
                    Get.context!,
                    MaterialPageRoute(
                      builder: (context) =>
                          Scaffold(body: _buildFitnessTestHistoryContent()),
                    ),
                  );
                },
                child: Text(
                  'View all',
                  style: TextStyle(
                    color: AppColors.secondaryColor,
                    fontSize: 14.sp,
                  ),
                ),
              ),
          ],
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

  /// New table layout: Test | Discipline | Result with chart and action buttons
  Widget _buildFitnessTestCards() {
    if (widget.profile.fitnessTestResults == null ||
        widget.profile.fitnessTestResults!.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        // Table Section
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            children: [
              // Header Row
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.r),
                    topRight: Radius.circular(12.r),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Test',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Test Type',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Result',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Changes',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Data Rows
              ..._buildTestRows(),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        // Chart Section
        _buildTrendChart(),
      ],
    );
  }

  /// Build individual test rows - showing only best result per test type
  List<Widget> _buildTestRows() {
    final tests = widget.profile.fitnessTestResults ?? [];
    if (tests.isEmpty) return [];

    // Group tests by test name and keep only the best score for each
    final Map<String, Map<String, dynamic>> bestTestsByName = {};

    for (final test in tests) {
      final testName = test['testName']?.toString() ?? 'N/A';
      final score = double.tryParse(test['score']?.toString() ?? '0') ?? 0;

      if (!bestTestsByName.containsKey(testName)) {
        bestTestsByName[testName] = test;
      } else {
        final existingScore =
            double.tryParse(
              bestTestsByName[testName]!['score']?.toString() ?? '0',
            ) ??
            0;
        if (score > existingScore) {
          bestTestsByName[testName] = test;
        }
      }
    }

    // Convert to list for display
    final uniqueTests = bestTestsByName.values.toList();

    return List.generate(uniqueTests.length, (index) {
      final test = uniqueTests[index];
      final testName = test['testName']?.toString() ?? 'N/A';
      final score = test['score']?.toString() ?? '-';
      final testLabel = 'Test ${index + 1}';

      // Calculate improvement percentage (difference between latest and previous)
      final improvementPercentage = _calculateImprovementPercentage(testName);

      return Column(
        children: [
          if (index > 0) Divider(height: 1, color: Colors.grey.shade300),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    testLabel,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textColor,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 2.h),
                        child: _getTestIcon(testName),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          testName,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    score,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    improvementPercentage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color:
                          improvementPercentage.startsWith('-') &&
                              !improvementPercentage.startsWith('-0.0')
                          ? Color(0xFFC62828)
                          : improvementPercentage.startsWith('-0.0')
                          ? Colors.grey
                          : Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }).toList();
  }

  /// Get icon based on test name
  Widget _getTestIcon(String testName) {
    IconData icon;
    Color color;

    final nameLower = testName.toLowerCase();
    if (nameLower.contains('sprint')) {
      icon = Icons.directions_run;
      color = Color(0xFF42A5F5);
    } else if (nameLower.contains('beep')) {
      icon = Icons.music_note;
      color = Color(0xFFFFA726);
    } else if (nameLower.contains('endurance')) {
      icon = Icons.favorite;
      color = Color(0xFF42A5F5);
    } else if (nameLower.contains('strength')) {
      icon = Icons.fitness_center;
      color = AppColors.secondaryColor;
    } else if (nameLower.contains('speed')) {
      icon = Icons.speed;
      color = Color(0xFF42A5F5);
    } else {
      icon = Icons.fitness_center;
      color = AppColors.secondaryColor;
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 14.sp, color: color),
    );
  }

  /// Calculate improvement percentage between latest and previous result
  String _calculateImprovementPercentage(String testName) {
    final tests = widget.profile.fitnessTestResults ?? [];
    if (tests.isEmpty) return '-';

    try {
      // Get all tests of this type
      final testsOfType = <Map<String, dynamic>>[];
      for (final test in tests) {
        if (test['testName']?.toString() == testName) {
          testsOfType.add(test);
        }
      }

      if (testsOfType.length < 2) return '-';

      // Sort by date (assuming latest first or we take the most recent)
      testsOfType.sort((a, b) {
        try {
          final dateA = DateTime.parse(a['date']?.toString() ?? '');
          final dateB = DateTime.parse(b['date']?.toString() ?? '');
          return dateB.compareTo(dateA); // Latest first
        } catch (e) {
          return 0;
        }
      });

      // Get latest and previous scores
      final latestScore =
          double.tryParse(testsOfType[0]['score']?.toString() ?? '0') ?? 0;
      final previousScore =
          double.tryParse(testsOfType[1]['score']?.toString() ?? '0') ?? 0;

      if (previousScore == 0) return '-';

      // Calculate improvement percentage
      final improvement = ((latestScore - previousScore) / previousScore) * 100;

      // Clamp improvement to range -100 to 100
      final clampedImprovement = improvement.clamp(-100.0, 100.0);

      // Format with sign
      final sign = clampedImprovement > 0 ? '+' : '';
      return '$sign${clampedImprovement.toStringAsFixed(1)}%';
    } catch (e) {
      return '-';
    }
  }

  /// Build trend chart showing test progression
  Widget _buildTrendChart() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Simple line chart using FL Chart
          SizedBox(
            height: 100.h,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}',
                          style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                        );
                      },
                      reservedSize: 40.w,
                    ),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1.0,
                      getTitlesWidget: (value, meta) {
                        // Show only integer values
                        if (value % 1 != 0) return SizedBox.shrink();
                        return Text(
                          '${value.toInt()}',
                          style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _getChartSpots(),
                    isCurved: true,
                    gradient: LinearGradient(
                      colors: [Color(0xFF42A5F5), Color(0xFF26A69A)],
                    ),
                    barWidth: 2.w,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4.r,
                          color: Color(0xFF42A5F5),
                          strokeWidth: 0,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // SizedBox(height: 12.h),
          // Chart Label
          Text(
            'Overall',
            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  /// Get chart data points from test results
  List<FlSpot> _getChartSpots() {
    final tests = widget.profile.fitnessTestResults ?? [];
    if (tests.isEmpty) return [FlSpot(0, 0)];

    return List.generate(tests.length, (index) {
      final score =
          double.tryParse(tests[index]['score']?.toString() ?? '0') ?? 0;
      return FlSpot(index.toDouble(), score);
    });
  }

  /// Parse test data into a readable Map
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

  /// Build fitness test history content for full page view
  Widget _buildFitnessTestHistoryContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          padding: EdgeInsets.all(16.w),
          color: AppColors.secondaryColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(Get.context!),
                    child: Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Fitness Test History',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Content
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Player Fitness Overview',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryColor,
                  ),
                ),
                SizedBox(height: 16.h),
                if (widget.profile.fitnessTestResults != null)
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.profile.fitnessTestResults!.length,
                    separatorBuilder: (context, index) =>
                        SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      final testData =
                          widget.profile.fitnessTestResults![index];
                      final test = _parseTestData(testData);
                      final testId = testData['_id']?.toString() ?? '';
                      return _buildHistoryTestCard(test, testId, testData);
                    },
                  )
                else
                  Text(
                    'No fitness test results',
                    style: TextStyle(fontSize: 14.sp),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Build individual test card for history view
  Widget _buildHistoryTestCard(
    Map<String, String> test,
    String testId,
    dynamic testData,
  ) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Color(0xFFFFF4EC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Color(0xFFFFE5D9), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon placeholder
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: Color(0xFFFFE5D9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Center(
              child: Icon(
                Icons.fitness_center,
                color: AppColors.secondaryColor,
                size: 24.sp,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // Test info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${test['testName'] ?? 'N/A'} - ${test['date'] ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Score: ${test['score'] ?? 'N/A'} | Best: ${test['bestScore'] ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          // Edit and Delete buttons
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  _showEditFitnessTestDialog(testData);
                },
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit,
                    size: 16.sp,
                    color: AppColors.secondaryColor,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              GestureDetector(
                onTap: () {
                  _deleteFitnessTest(testId, test['testName'] ?? 'Test');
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
                    size: 16.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Show edit fitness test dialog
  void _showEditFitnessTestDialog(dynamic testData) {
    final controller = Get.find<PlayerProfileController>();
    final profileId = widget.profile.id?.toString() ?? '';

    showDialog(
      context: context,
      builder: (context) => EditFitnessTestDialog(
        controller: controller,
        testData: testData,
        profileId: profileId,
        onSuccess: () {
          widget.onRefresh?.call();
        },
      ),
    );
  }

  /// Delete fitness test via API
  Future<void> _deleteFitnessTest(String testId, String testName) async {
    try {
      const storage = FlutterSecureStorage();
      final token = await storage.read(key: 'auth_token');
      final profileId = widget.profile.id?.toString() ?? '';

      if (token == null || token.isEmpty) {
        if (!mounted) return;
        Fluttertoast.showToast(
          msg: 'Error: Authorization token not found',
          backgroundColor: Colors.red,
        );
        return;
      }

      if (profileId.isEmpty) {
        if (!mounted) return;
        Fluttertoast.showToast(
          msg: 'Error: Profile ID not found',
          backgroundColor: Colors.red,
        );
        return;
      }

      final dio = Dio();
      final response = await dio.delete(
        'http://76.13.22.47:5100/api/v1/profile/$profileId/fitness-tests/$testId',
        options: Options(headers: {'Authorization': token}),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        Fluttertoast.showToast(
          msg: '$testName deleted successfully',
          backgroundColor: Colors.green,
        );
        // Refresh the profile to update the UI
        widget.onRefresh?.call();
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      Fluttertoast.showToast(
        msg: 'Failed to delete test: ${e.toString()}',
        backgroundColor: Colors.red,
      );
      print('Delete error: $e');
    }
  }
}
