import 'package:bikelog_strive_app/app/modules/match_media/controllers/match_media_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/utils.dart';

class MatchMediaView extends GetView<MatchMediaController> {
  const MatchMediaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(context: context,title:  'Match Media Gallery',),
        ],
      ),
    );
  }
}
