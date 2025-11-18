import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/setting_modules_controller.dart';

class SettingModulesView extends GetView<SettingModulesController> {
  const SettingModulesView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SettingModulesView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'SettingModulesView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
