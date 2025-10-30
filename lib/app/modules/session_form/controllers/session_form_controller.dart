import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/session_form/session_form_model.dart';

class SessionFormController extends GetxController {
  //TODO: Implement SessionFormController

  final form = SessionFormModel().obs;

  final locationController = TextEditingController();
  final notesController = TextEditingController();


  var selectedSessionType = 'Training'.obs;
  final List<String> sessionTypes = [
    'Training',
    'Match',
    'Recovery',
    'GYM'
  ];

  var selectedIntensity = 'Selected Intensity (optional)'.obs;
  final List<String> intensity = ['Selected Intensity (optional)','Light','Medium','Hard'];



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
    locationController.text = data.location ?? '';
    notesController.text = data.notes ?? '';
  }


  @override
  void onClose() {
    locationController.dispose();
    notesController.dispose();
    super.onClose();
  }



}
