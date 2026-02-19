import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/my_children_controller.dart';
import 'widgets/add_child_dialog.dart';
import 'widgets/edit_child_dialog.dart';

class MyChildrenView extends GetView<MyChildrenController> {
  const MyChildrenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: const Color(0xFF5B8DBE),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.shield, color: Colors.white, size: 20.r),
            ),
            SizedBox(width: 12.w),
            Text(
              'My Children',
              style: TextStyle(
                color: Colors.black,
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Description text
              Text(
                'Add or manage children on your account. You can link each child to a team using an invite code.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13.sp,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 24.h),

              // Two tabs/buttons
              Row(
                children: [
                  Expanded(
                    child: Obx(() {
                      final isLinkedSelected =
                          controller.selectedTab.value == 'linked';
                      return GestureDetector(
                        onTap: () => controller.switchTab('linked'),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: isLinkedSelected
                                ? const Color(0xFFE8D5F7)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Center(
                            child: Text(
                              'Linked Children',
                              style: TextStyle(
                                color: isLinkedSelected
                                    ? const Color(0xFF7B3FF2)
                                    : Colors.grey.shade700,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Obx(() {
                      final isAddSelected =
                          controller.selectedTab.value == 'add';
                      return GestureDetector(
                        onTap: () {
                          controller.clearDialogFields();
                          Get.dialog(const AddChildDialog());
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: isAddSelected
                                ? const Color(0xFFD4EDD8)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add,
                                color: isAddSelected
                                    ? const Color(0xFF4CAF50)
                                    : Colors.grey.shade700,
                                size: 18.r,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                'Add Child',
                                style: TextStyle(
                                  color: isAddSelected
                                      ? const Color(0xFF4CAF50)
                                      : Colors.grey.shade700,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
              SizedBox(height: 32.h),

              // Manage Children Title
              Text(
                'Manage Children',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 16.h),

              // Content Area
              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.children.isEmpty) {
                  return Container(
                    padding: EdgeInsets.all(20.r),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'You have no children yet. Click ',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: 'Poppins',
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text: 'Add Child',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: 'Poppins',
                                  color: const Color(0xFF4CAF50),
                                  fontWeight: FontWeight.bold,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    controller.clearDialogFields();
                                    Get.dialog(const AddChildDialog());
                                  },
                              ),
                              TextSpan(
                                text: ' to get started.',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: 'Poppins',
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.children.length,
                  itemBuilder: (context, index) {
                    final child = controller.children[index];
                    final isApproved =
                        child.status?.toLowerCase() == 'approved';
                    final isPending = child.status?.toLowerCase() == 'pending';

                    return Container(
                      margin: EdgeInsets.only(bottom: 16.h),
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Section
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20.r,
                                backgroundImage: NetworkImage(
                                  "https://ui-avatars.com/api/?name=${child.name?.replaceAll(' ', '+') ?? 'Child'}&background=random",
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      child.name ?? "Child",
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF1A4D6D),
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    Text(
                                      "${child.position ?? 'Player'} • ${child.age ?? 'N/A'} yrs",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.grey.shade600,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 8.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isApproved
                                      ? const Color(0xFFE8F9EE)
                                      : (isPending
                                            ? const Color(0xFFFFF7E6)
                                            : Colors.grey.shade100),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  (child.status ?? "ACTIVE").toUpperCase(),
                                  style: TextStyle(
                                    color: isApproved
                                        ? const Color(0xFF2E7D32)
                                        : (isPending
                                              ? const Color(0xFFD48806)
                                              : Colors.grey.shade700),
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),

                          // Team Badge
                          if (child.teamName != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9EEF2),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                child.teamName!,
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          if (child.teamName != null) SizedBox(height: 16.h),

                          // Details Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: Colors.black87,
                                    fontFamily: 'Poppins',
                                  ),
                                  children: [
                                    const TextSpan(text: 'Joined: '),
                                    TextSpan(
                                      text: child.joinedAt != null
                                          ? DateFormat(
                                              'dd/MM/yyyy',
                                            ).format(child.joinedAt!)
                                          : 'N/A',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: Colors.black87,
                                    fontFamily: 'Poppins',
                                  ),
                                  children: [
                                    const TextSpan(text: 'Team: '),
                                    TextSpan(
                                      text: child.teamName ?? 'N/A',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),

                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Container(
                                  height: 40.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3282B8),
                                    borderRadius: BorderRadius.circular(10.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF3282B8,
                                        ).withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      "View Profile",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    controller.prepopulateFields(child);
                                    Get.dialog(
                                      EditChildDialog(
                                        childId: child.childId ?? '',
                                      ),
                                    );
                                  },
                                  child: Container(
                                    height: 40.h,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE9EEF2),
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "Edit",
                                        style: TextStyle(
                                          color: Colors.black87,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    Get.dialog(
                                      AlertDialog(
                                        title: const Text('Remove Child'),
                                        content: const Text(
                                          'Are you sure you want to remove this child?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Get.back(),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Get.back();
                                              controller.deleteChild(
                                                child.childId ?? '',
                                              );
                                            },
                                            child: const Text(
                                              'Remove',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  child: Container(
                                    height: 40.h,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDE7E7),
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "Remove",
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
              SizedBox(height: 32.h),

              // Safeguarding note
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Safeguarding note: ',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                          color: Colors.black,
                        ),
                      ),
                      TextSpan(
                        text:
                            'Parents must only add children they are legal guardians for. Team approvals are required for membership.',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontFamily: 'Poppins',
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
