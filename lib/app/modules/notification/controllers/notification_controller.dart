import 'package:get/get.dart';
import '../../../core/services/api_services/api_service.dart';
import '../models/notification_response_model.dart';
import '../../../routes/app_pages.dart';

class NotificationController extends GetxController {
  final ApiService _apiService = ApiService();
  
  final RxList<NotificationData> notifications = <NotificationData>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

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
    final success = await _apiService.markNotificationsAsRead();
    if (success) {
      for (var notification in notifications) {
        notification.isRead = true;
      }
      notifications.refresh();
      Get.snackbar(
        'Success',
        'All notifications marked as read',
        snackPosition: SnackPosition.BOTTOM,
      );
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
    // Navigate to notification details view
    Get.toNamed(Routes.NOTIFICATION_DETAILS, arguments: notification);
  }

  void handleCalendarAction(NotificationData notification) {
    // Navigate to Calendar
    // We can pass the date if the calendar supports it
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

