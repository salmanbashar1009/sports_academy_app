import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/notification_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../models/notification_response_model.dart';

class NotificationView extends GetView<NotificationController> {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: _buildAppBar(),
      ),
      body: Column(
        children: [
          _buildMarkAllAsReadButton(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.secondaryColor,
                  ),
                );
              }

              if (controller.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.greyColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.errorMessage.value,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.greyColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => controller.fetchNotifications(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.refreshNotifications(),
                color: AppColors.secondaryColor,
                child: _buildNotificationList(),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildNotificationIcon(),
          const SizedBox(width: 12),
          const Text(
            'Notifications',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationIcon() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.secondaryColor.withOpacity(0.8),
            AppColors.secondaryColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.notifications, color: Colors.white, size: 22),
    );
  }

  Widget _buildMarkAllAsReadButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      alignment: Alignment.centerRight,
      child: Obx(() {
        final isMarking = controller.isMarkingAllAsRead.value;
        return ElevatedButton(
          onPressed: isMarking ? null : () => controller.markAllAsRead(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 2,
          ),
          child: isMarking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Mark All as Read',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
        );
      }),
    );
  }

  Widget _buildNotificationList() {
    if (controller.notifications.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: AppColors.greyColor,
            ),
            SizedBox(height: 16),
            Text(
              'No notifications',
              style: TextStyle(fontSize: 16, color: AppColors.greyColor),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: controller.notifications.length,
      itemBuilder: (context, index) {
        final notification = controller.notifications[index];
        return _buildNotificationItem(notification);
      },
    );
  }

  Widget _buildNotificationItem(NotificationData notification) {
    final bool isUnread = !notification.isRead;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread
            ? AppColors.secondaryColor.withOpacity(0.05)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnread
              ? AppColors.secondaryColor.withOpacity(0.2)
              : AppColors.strokeColor.withOpacity(0.5),
          width: isUnread ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isUnread ? 0.05 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReadIndicator(notification.isRead),
          const SizedBox(width: 12),
          _buildNotificationTypeIcon(notification.getNotificationType()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  notification.content,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  notification.getTimeAgo(),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.greyColor.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          if (notification.data?.sessionId != null) ...[
            const SizedBox(width: 12),
            _buildActionButton(notification),
          ],
        ],
      ),
    );
  }

  Widget _buildReadIndicator(bool isRead) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isRead ? Colors.transparent : AppColors.secondaryColor,
      ),
    );
  }

  Widget _buildNotificationTypeIcon(NotificationType type) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.secondaryColor.withOpacity(0.1),
      ),
      child: Icon(
        _getIconForType(type),
        color: AppColors.secondaryColor,
        size: 20,
      ),
    );
  }

  IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.training:
        return Icons.fitness_center;
      case NotificationType.match:
        return Icons.sports_soccer;
      case NotificationType.comment:
        return Icons.comment;
      case NotificationType.session:
        return Icons.check_circle;
      case NotificationType.gym:
        return Icons.sports_gymnastics;
      case NotificationType.recovery:
        return Icons.spa;
      case NotificationType.notice:
        return Icons.campaign;
      case NotificationType.profile:
        return Icons.person;
      case NotificationType.rosterUpdate:
        return Icons.group_add;
      case NotificationType.teamJoin:
        return Icons.group_add;
    }
  }

  Widget _buildActionButton(NotificationData notification) {
    // Show action button for notifications with identifiable landing spots
    final hasAction =
        notification.data?.sessionId != null ||
        notification.data?.matchId != null ||
        notification.data?.noticeId != null ||
        notification.data?.link != null ||
        notification.data?.teamId != null;

    if (!hasAction) return const SizedBox.shrink();

    return ElevatedButton(
      onPressed: () => controller.handleNotificationAction(notification),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: const Text(
        'View',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
