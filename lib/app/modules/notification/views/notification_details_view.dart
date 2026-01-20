import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../models/notification_response_model.dart';
import '../controllers/notification_controller.dart';

class NotificationDetailsView extends GetView<NotificationController> {
  const NotificationDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    // Get arguments passed from navigation
    final NotificationData? notification = Get.arguments as NotificationData?;

    if (notification == null) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: const Center(child: Text("Notification not found")),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: _buildAppBar(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTypeBadge(notification.getNotificationType()),
            const SizedBox(height: 20),
            _buildDetailsCard(context, notification),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(70),
      child: Container(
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
      child: const Icon(
        Icons.notifications,
        color: Colors.white,
        size: 22,
      ),
    );
  }

  Widget _buildTypeBadge(NotificationType type) {
    // Determine badge color and label based on type
    Color bgColor;
    Color iconColor;
    String label;
    IconData icon;

    switch (type) {
      case NotificationType.training:
        bgColor = const Color(0xFFE8F5E9); // Light Green
        iconColor = const Color(0xFF43A047); // Green
        label = 'Training';
        icon = Icons.stop; // Using square as in image, or maybe fitness_center
        break;
      case NotificationType.match:
        bgColor = const Color(0xFFE3F2FD); // Light Blue
        iconColor = const Color(0xFF1E88E5); // Blue
        label = 'Match';
        icon = Icons.sports_soccer;
        break;
      case NotificationType.gym:
        bgColor = const Color(0xFFF3E5F5); // Light Purple
        iconColor = const Color(0xFF8E24AA); // Purple
        label = 'Gym';
        icon = Icons.fitness_center;
        break;
      default:
        bgColor = Colors.grey.withOpacity(0.1);
        iconColor = Colors.grey;
        label = 'Notification';
        icon = Icons.notifications;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: iconColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context, NotificationData notification) {
    // Format date if possible
    String dateStr = notification.data?.dateTime != null 
        ? DateFormat('d MMM yyyy, h:mm a').format(notification.data!.dateTime!)
        : 'N/A';
    
    String notifiedOnStr = DateFormat('d MMM yyyy, h:mm a').format(notification.createdAt);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.secondaryColor, // Assuming blue/secondary color
            ),
          ),
          const SizedBox(height: 20),
          
          // Details rows
          // Assuming coach name is not directly available in standard NotificationData yet, 
          // but if it was, we'd display it. Sample image shows "Coach: John Williams".
          // We'll skip Coach if not available or show placeholder if needed.
          // Since data from API might not have coach name, we can omit or add if user requests.
          // Image shows "Coach: John Williams". Let's see if we have that info. 
          // The API response model only has sessionId, dateTime, location, note.
          // We can't show Coach name accurately without fetching session details.
          // We'll omit Coach for now or put generic if necessary. 
          // Image shows Coach, Date & Time, Location, Message.
          
          _buildDetailRow('Date & Time:', dateStr),
          const SizedBox(height: 12),
          _buildDetailRow('Location:', notification.data?.locationName ?? 'N/A'),
          
          const SizedBox(height: 24),
          
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Message: ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 15,
                  ),
                ),
                TextSpan(
                  text: notification.data?.note ?? notification.content,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                'Notified on: $notifiedOnStr',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 30),
          
          Center(
            child: SizedBox(
               width: 200,
               height: 45,
               child: ElevatedButton(
                onPressed: () {
                   // Handle viewing in calendar or opening session details
                   if (notification.data?.sessionId != null) {
                     controller.handleCalendarAction(notification);
                   }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'View in calendar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              fontSize: 15,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}
