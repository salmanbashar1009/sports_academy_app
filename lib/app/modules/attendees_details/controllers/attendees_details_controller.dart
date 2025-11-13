import 'package:get/get.dart';

class AttendeesDetailsController extends GetxController {
  //TODO: Implement AttendeesDetailsController

  var selectedAttendanceTab = 0.obs;
  final List<String> tabs = ['All','Attend', 'Not Attend', 'Pending'];

  void changeAttendacneTab(int index){
    selectedAttendanceTab.value = index;
  }
}
