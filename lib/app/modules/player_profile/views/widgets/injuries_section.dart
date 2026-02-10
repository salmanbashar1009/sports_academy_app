import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../controllers/player_profile_controller.dart';
import '../../../../data/models/injury_model.dart';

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
  late PlayerProfileController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<PlayerProfileController>();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final injuryData = _controller.injuries.value;
      final hasData = injuryData != null && injuryData.data.isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Injuries',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (hasData)
                TextButton(
                  onPressed: () {
                    // Navigate to full injuries history
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('All Injuries'),
                            leading: IconButton(
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Color(0xFF2F7FA6),
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          body: _buildInjuriesHistoryContent(injuryData),
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'View all',
                    style: TextStyle(color: Color(0xFF2F7FA6), fontSize: 14.sp),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          if (_controller.isLoadingInjuries.value)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: const CircularProgressIndicator(),
            )
          else if (hasData)
            _buildInjuriesCards(injuryData)
          else
            _buildEmptyState('No injuries recorded'),
          SizedBox(height: 12.h),
          _buildAddButton(widget.onAddInjury),
        ],
      );
    });
  }

  Widget _buildInjuriesCards(InjuryResponse injuryData) {
    // Show only first 2 injuries in profile view
    final displayInjuries = injuryData.data.take(2).toList();

    return Column(
      children: List.generate(displayInjuries.length, (index) {
        final injury = displayInjuries[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < displayInjuries.length - 1 ? 12.h : 0,
          ),
          child: _buildInjuryCard(injury),
        );
      }),
    );
  }

  Widget _buildInjuryCard(Injury injury) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Color(0xFFFFF4EC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Color(0xFFFFE5D9), width: 1),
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
                // Injury Name
                Text(
                  injury.injuryName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2F7FA6),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                // Dates and Return Status
                Text(
                  '${injury.formattedDate} → ${injury.formattedReturnDate}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF666666),
                  ),
                ),
                SizedBox(height: 4.h),
                // Return Status
                Text(
                  injury.returnStatus,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    color: injury.daysUntilReturn < 0
                        ? Color(0xFF4CAF50) // Green if healed
                        : Color(0xFFF57C00), // Orange if pending
                    fontStyle: FontStyle.italic,
                  ),
                ),
                if (injury.note != null && injury.note!.isNotEmpty) ...[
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
                      'Note: ${injury.note}',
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
                onTap: () => _showDeleteConfirmation(injury),
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(Icons.delete, color: Colors.white, size: 16.sp),
                ),
              ),
            ],
          ),
        ],
      ),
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

  void _showDeleteConfirmation(Injury injury) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Injury'),
        content: Text(
          'Are you sure you want to delete "${injury.injuryName}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteInjury(injury.id);
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteInjury(String injuryId) async {
    final controller = Get.find<PlayerProfileController>();
    final success = await controller.deleteInjury(injuryId);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Injury deleted successfully'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage.value),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildInjuriesHistoryContent(InjuryResponse injuryData) {
    if (injuryData.data.isEmpty) {
      return Center(child: _buildEmptyState('No injuries recorded'));
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: injuryData.data.length,
            separatorBuilder: (context, index) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final injury = injuryData.data[index];
              return _buildInjuryCard(injury);
            },
          ),
        ],
      ),
    );
  }
}
