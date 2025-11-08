import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/session_details/attendee_model.dart';
import '../../../data/models/session_details/media_item_model.dart';

class SessionDetailsController extends GetxController {
  //TODO: Implement SessionPageController
  final attendees = <Attendee>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAttendees();
    loadMediaItems();
  }

  void loadAttendees() {
    attendees.value = [
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=1',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'J. Lee',
        imageUrl: 'https://i.pravatar.cc/150?img=12',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'M. Khan',
        imageUrl: 'https://i.pravatar.cc/150?img=13',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'S. Chen',
        imageUrl: 'https://i.pravatar.cc/150?img=5',
        status: AttendeeStatus.confirmed,
      ),
      Attendee(
        name: 'S. Chen',
        imageUrl: 'https://i.pravatar.cc/150?img=9',
        status: AttendeeStatus.pending,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=10',
        status: AttendeeStatus.pending,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=2',
        status: AttendeeStatus.declined,
      ),
      Attendee(
        name: 'A. Smith',
        imageUrl: 'https://i.pravatar.cc/150?img=16',
        status: AttendeeStatus.declined,
      ),
    ];
  }

  void viewAllAttendees() {
    Get.snackbar(
      'View All',
      'Showing all attendees',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  int get confirmedCount =>
      attendees.where((a) => a.status == AttendeeStatus.confirmed).length;

  int get pendingCount =>
      attendees.where((a) => a.status == AttendeeStatus.pending).length;

  int get declinedCount =>
      attendees.where((a) => a.status == AttendeeStatus.declined).length;



  /// session details image section
  final RxList<MediaItem> mediaItems = <MediaItem>[].obs;
  final RxBool isLoading = false.obs;



  void loadMediaItems() {
    isLoading.value = true;

    // Dummy data with placeholder images
    mediaItems.value = [
      MediaItem(
        id: '1',
        imageUrl: 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=400',
        title: 'Soccer Match',
        uploadedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      MediaItem(
        id: '2',
        imageUrl: 'https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a?w=400',
        title: 'Training Session',
        uploadedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      MediaItem(
        id: '3',
        imageUrl: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=400',
        title: 'Track & Field',
        uploadedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      MediaItem(
        id: '4',
        imageUrl: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=400',
        title: 'Team Discussion',
        uploadedAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ];

    isLoading.value = false;
  }

  void addMediaItem(MediaItem item) {
    mediaItems.insert(0, item);
  }

  void removeMediaItem(String id) {
    mediaItems.removeWhere((item) => item.id == id);
  }

  void shareMedia() {
    Get.snackbar(
      'Share',
      'Media shared successfully!',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }


  /// Map location controller

}
