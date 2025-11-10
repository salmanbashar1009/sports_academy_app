import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/archive_season_controller.dart';

class ArchiveSeasonView extends GetView<ArchiveSeasonController> {
  const ArchiveSeasonView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ArchiveSeasonView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'ArchiveSeasonView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
