import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/match_log_details_modules_controller.dart';

class MatchLogDetailsModulesView
    extends GetView<MatchLogDetailsModulesController> {
  const MatchLogDetailsModulesView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MatchLogDetailsModulesView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'MatchLogDetailsModulesView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
