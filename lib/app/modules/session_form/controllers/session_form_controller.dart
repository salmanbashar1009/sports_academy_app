import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';

import '../../../data/models/session_form/session_form_model.dart';

class SessionFormController extends GetxController {
    /// repeat session checkbox
    RxBool repeatSession = false.obs;
  // Add these for date and time selection
  Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  Rx<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);
  // Implement SessionFormController

  final form = SessionFormModel().obs;

  final locationController = TextEditingController().obs;
  final notesController = TextEditingController().obs;

  /// session type controller
  var selectedSessionType = 'Training'.obs;
  final List<String> sessionTypes = ['Training', 'Match', 'Recovery'];

  var strengthSessionType = 'GYM'.obs;
  final List<String> gymCategories = [
    'GYM',
    'Gym – Upper Body',
    'Gym – Lower Body',
    'Gym – Full Body',
    'Yoga',
    'Stretching',
    'Running',
    'Cardio',
    'Others',
  ];

  var selectedIntensity = 'Selected Intensity (optional)'.obs;
  final List<String> intensity = [
    'Selected Intensity (optional)',
    'Light',
    'Medium',
    'Hard',
  ];

  /// member type controller
  var selectedMember = 'Coach'.obs;
  final List<String> members = [
    'Coach',
    'Strength & Conditioning coach',
    'Selector',
    'Stat',
    'Kit Manager',
  ];

  /// competition type controller
  var selectedCompetition = 'League'.obs;
  final List<String> competitions = [
    'League',
    'Challenge game',
    'Championship',
    'Cup',
  ];

  /// players selection controller
  final RxList<String> players = <String>[].obs;
  final TextEditingController playerSelectionTextController =
      TextEditingController();

  void addPlayer(String name) {
    if (name.trim().isNotEmpty && !players.contains(name.trim())) {
      players.add(name.trim());
      playerSelectionTextController.clear();
    }
  }

  void removePlayer(String name) {
    players.remove(name);
  }

  // 🕒 Function to pick date & time
  Future<void> pickDateTime(BuildContext context) async {
    final initialDate = form.value.dateTime ?? DateTime.now();

    // Pick date
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null) return;

    if (!context.mounted) return;

    // Pick time
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (time == null) return;

    // Combine date + time
    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    form.update((f) => f?.dateTime = selected);
  }

  void loadData(SessionFormModel? data) {
    if (data == null) return;
    form.value = data;
    locationController.value.text = data.location ?? '';
    notesController.value.text = data.notes ?? '';
  }

  /// file picker method
  Future<void> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'mp4', 'mp3', 'pdf', 'docx'],
    );

    if (result != null) {
      final files = result.files;
      for (var file in files) {
        debugPrint('Picked: ${file.name} (${file.path})');
      }
    } else {
      debugPrint('User canceled');
    }
  }

  @override
  void onClose() {
    locationController.value.dispose();
    notesController.value.dispose();
    playerSelectionTextController.dispose();
    super.onClose();
  }
}
