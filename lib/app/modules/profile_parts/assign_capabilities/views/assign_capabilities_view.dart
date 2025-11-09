import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/assign_capabilities_controller.dart';

class AssignCapabilitiesView extends GetView<AssignCapabilitiesController> {
  const AssignCapabilitiesView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AssignCapabilitiesView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'AssignCapabilitiesView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
