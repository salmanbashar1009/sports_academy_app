import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/api_services/api_service.dart';
import '../models/notification_response_model.dart';
import '../../../routes/app_pages.dart';

class NotificationController extends GetxController {
  final ApiService _apiService = ApiService();

  final RxList<NotificationData> notifications = <NotificationData>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxBool isMarkingAllAsRead = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.fetchNotifications();

      if (response != null) {
        final notificationResponse = NotificationResponse.fromJson(response);

        if (notificationResponse.success) {
          notifications.value = notificationResponse.data;
        } else {
          errorMessage.value = notificationResponse.message;
        }
      }
    } catch (e) {
      errorMessage.value = 'Failed to load notifications: $e';
      Get.snackbar(
        'Error',
        'Failed to load notifications',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAllAsRead() async {
    try {
      isMarkingAllAsRead.value = true;
      final response = await _apiService.markNotificationsAsRead();

      if (response != null && response['success'] == true) {
        // Update local state
        for (var notification in notifications) {
          notification.isRead = true;
        }
        notifications.refresh();

        final modifiedCount = response['data']?['modifiedCount'] ?? 0;
        final message = modifiedCount > 0
            ? '$modifiedCount notifications marked as read'
            : 'All notifications are already read';

        Get.snackbar(
          'Success',
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.secondaryColor.withOpacity(0.1),
          colorText: AppColors.secondaryColor,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to mark notifications as read',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isMarkingAllAsRead.value = false;
    }
  }

  void markAsRead(String id) {
    // Currently API only supports marking all as read,
    // but we can optimistically update UI for single item
    final index = notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      notifications[index].isRead = true;
      notifications.refresh();
    }
  }

  void handleNotificationAction(NotificationData notification) {
    markAsRead(notification.id);

    final data = notification.data;
    if (data == null) return;

    if (data.sessionId != null) {
      Get.toNamed(
        Routes.PLAYER_SESSION_DETAILS,
        parameters: {'sessionId': data.sessionId!},
      );
    } else if (data.matchId != null) {
      Get.toNamed(Routes.MATCH, arguments: {'matchId': data.matchId});
    } else if (data.noticeId != null) {
      Get.toNamed(
        Routes.NOTICE_BOARD_MODULES,
        arguments: {'noticeId': data.noticeId},
      );
    } else if (data.link != null) {
      // Basic deep linking logic
      if (data.link == '/settings/profile') {
        Get.toNamed(Routes.editProfile);
      }
    } else if (data.teamId != null) {
      Get.toNamed(Routes.TEAM_MODULES_VIEW, arguments: {'teamId': data.teamId});
    } else {
      // Fallback
      Get.toNamed(Routes.NOTIFICATION_DETAILS, arguments: notification);
    }
  }

  void handleCalendarAction(NotificationData notification) {
    // Navigate to Calendar
    if (notification.data?.dateTime != null) {
      Get.toNamed(Routes.CALENDER, arguments: notification.data!.dateTime);
    } else {
      Get.toNamed(Routes.CALENDER);
    }
  }

  // Refresh notifications
  Future<void> refreshNotifications() async {
    await fetchNotifications();
  }
}
