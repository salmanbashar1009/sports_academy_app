import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../dialogs/edit_fitness_test_dialog.dart';
import '../../controllers/player_profile_controller.dart';
import '../../../../data/models/fitness_test_result_model.dart';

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
  late PlayerProfileController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<PlayerProfileController>();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final fitnessTestData = _controller.fitnessTestResults.value;
      final hasData =
          fitnessTestData != null && fitnessTestData.data.isNotEmpty;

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
              if (hasData)
                TextButton(
                  onPressed: () {
                    // Navigate to full fitness test history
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
          if (_controller.isLoadingFitnessTests.value)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: const CircularProgressIndicator(),
            )
          else if (hasData)
            _buildFitnessTestCards(fitnessTestData)
          else
            _buildEmptyState('No fitness test results yet'),
          SizedBox(height: 24.h),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: _buildAddButton(widget.onAddFitnessTest),
              ),
              SizedBox(width: 12.w),
              Expanded(flex: 1, child: _buildViewAnalyticsButton()),
            ],
          ),
          SizedBox(height: 24.h),
        ],
      );
    });
  }

  /// Build fitness test cards from the new API response structure - showing only latest test per discipline
  Widget _buildFitnessTestCards(FitnessTestResultResponse fitnessTestData) {
    if (fitnessTestData.data.isEmpty) {
      return _buildEmptyState('No fitness test results yet');
    }

    // Get only the latest test for each discipline
    final latestTestsByDiscipline = <FitnessDiscipline>[];
    for (final discipline in fitnessTestData.data) {
      if (discipline.tests.isNotEmpty) {
        // Sort by date descending and take the first (most recent)
        final sortedTests = List<FitnessTest>.from(discipline.tests);
        sortedTests.sort((a, b) => b.date.compareTo(a.date));

        latestTestsByDiscipline.add(
          FitnessDiscipline(
            discipline: discipline.discipline,
            tests: [sortedTests.first], // Only keep the latest
          ),
        );
      }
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
                        'Discipline',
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
              // Data Rows - only latest tests
              ..._buildTestRows(
                FitnessTestResultResponse(
                  success: fitnessTestData.success,
                  message: fitnessTestData.message,
                  data: latestTestsByDiscipline,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  /// Build individual test rows from the new API response structure
  List<Widget> _buildTestRows(FitnessTestResultResponse fitnessTestData) {
    final List<Widget> rows = [];
    int testCounter = 1;

    for (final discipline in fitnessTestData.data) {
      for (final test in discipline.tests) {
        rows.add(
          Column(
            children: [
              if (testCounter > 1)
                Divider(height: 1, color: Colors.grey.shade300),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Test $testCounter',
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
                            child: _getTestIcon(test.testName),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  test.testName,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textColor,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  discipline.discipline,
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        test.score.toString(),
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
                        test.changePercentage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: _getChangeColor(test.change),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
        testCounter++;
      }
    }

    return rows;
  }

  /// Get color based on performance change
  Color _getChangeColor(double? change) {
    if (change == null) return Colors.grey;
    if (change < 0 && change != 0) {
      return const Color(0xFFC62828); // Red for negative
    }
    if (change == 0) return Colors.grey; // Grey for no change
    return const Color(0xFF2E7D32); // Green for positive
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
    } else if (nameLower.contains('agility')) {
      icon = Icons.flash_on;
      color = Color(0xFFFF6F00);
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
                'Add Test',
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

  Widget _buildViewAnalyticsButton() {
    return Container(
      width: double.infinity,
      height: 50.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade600, Colors.blue.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade400.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navigate to analytics with fitness tab selected
            Get.back();
            Future.delayed(Duration(milliseconds: 200), () {
              Get.toNamed(
                '/analytics',
                arguments: {'selectedTab': 1}, // 1 = Fitness Analytics tab
              );
            });
          },
          borderRadius: BorderRadius.circular(14.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.analytics_outlined, color: Colors.white, size: 22.sp),
              SizedBox(width: 8.w),
              Text(
                'Analytics',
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
    final controller = Get.find<PlayerProfileController>();
    final fitnessTestData = controller.fitnessTestResults.value;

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
              24.verticalSpace,
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(Get.context!),
                    child: Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Spacer(),
                  Text(
                    'Fitness Test History',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Spacer(),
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
                if (fitnessTestData != null && fitnessTestData.data.isNotEmpty)
                  Column(
                    children: [
                      for (final discipline in fitnessTestData.data)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              discipline.discipline,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            for (final test in discipline.tests)
                              Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _buildHistoryTestCard(
                                  test,
                                  discipline.discipline,
                                ),
                              ),
                            SizedBox(height: 16.h),
                          ],
                        ),
                    ],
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

  /// Build individual test card for history view with edit/delete buttons
  Widget _buildHistoryTestCard(FitnessTest test, String discipline) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFFFE5D9), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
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
                  '${test.testName} - ${test.formattedDate}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryColor,
                  ),
                ),
                SizedBox(height: 6.h),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontFamily: 'Poppins',
                      color: Colors.grey.shade700,
                    ),
                    children: [
                      TextSpan(text: 'Score: ${test.score} | '),
                      const TextSpan(text: 'Change: '),
                      TextSpan(
                        text: test.changePercentage,
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (test.note != null && test.note!.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Text(
                      'Note: ${test.note}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          // Edit and Delete buttons
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Edit button
              GestureDetector(
                onTap: () => _showEditDialog(test, discipline),
                child: Container(
                  padding: EdgeInsets.all(8.w),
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
              SizedBox(height: 8.h),
              // Delete button
              GestureDetector(
                onTap: () => _showDeleteConfirmation(test),
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    size: 16.sp,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Show edit dialog for fitness test
  void _showEditDialog(FitnessTest test, String discipline) {
    final profileId = widget.profile.id?.toString() ?? '';

    // Create a map with test data for the edit dialog
    final testData = {
      'id': test.id,
      '_id': test.id,
      'testName': test.testName,
      'score': test.score,
      'date': test.date.toIso8601String(),
      'note': test.note ?? '',
      'discipline': discipline,
    };

    showDialog(
      context: context,
      builder: (context) => EditFitnessTestDialog(
        controller: _controller,
        testData: testData,
        profileId: profileId,
        onSuccess: () {
          widget.onRefresh?.call();
        },
      ),
    );
  }

  /// Show delete confirmation dialog
  void _showDeleteConfirmation(FitnessTest test) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Test'),
        content: Text('Are you sure you want to delete "${test.testName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await _controller.deleteFitnessTestResult(
                test.id,
              );

              if (success) {
                Fluttertoast.showToast(
                  msg: 'Fitness test deleted successfully',
                  backgroundColor: Colors.green,
                );
                widget.onRefresh?.call();
              } else {
                Fluttertoast.showToast(
                  msg: _controller.errorMessage.value.isNotEmpty
                      ? _controller.errorMessage.value
                      : 'Failed to delete fitness test',
                  backgroundColor: Colors.red,
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
