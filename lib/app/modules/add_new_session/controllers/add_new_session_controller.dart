import 'package:get/get.dart';

class AddNewSessionController extends GetxController {
  //TODO: Implement AddNewSessionController

 var selectedSessionType = 'Training'.obs;
  final List<String> sessionTypes = [
    'Training',
    'Match',
    'Recovery',
    'GYM'
  ];

  var selectedIntensity = 'Selected Intensity (optional)'.obs;
  final List<String> intensity = ['Selected Intensity (optional)','Light','Medium','Hard'];
}
