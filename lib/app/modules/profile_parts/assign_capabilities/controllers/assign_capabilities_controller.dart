import 'package:get/get.dart';

class AssignCapabilitiesController extends GetxController {
  // Map to hold the state of permissions. This is now an RxMap.
  final permissions = <String, bool>{
    'createEditSessions': true,
    'manageAttendance': true,
    'approvePlayers': false,
    'selectTeam': true,
    'inputMatchStats': true,
    'viewAnalytics': true,
    'postAnnouncements': true,
    'logInjuries': false,
    'viewPlayerProfiles': false,
  }.obs;

  // Map to display proper labels
  final Map<String, String> permissionLabels = {
    'createEditSessions': 'Create/Edit Sessions',
    'manageAttendance': 'Manage Attendance',
    'approvePlayers': 'Approve Players',
    'selectTeam': 'Select Team',
    'inputMatchStats': 'Input Match Stats',
    'viewAnalytics': 'View Analytics',
    'postAnnouncements': 'Post Announcements',
    'logInjuries': 'Log Injuries',
    'viewPlayerProfiles': 'View Player Profiles',
  };

  void selectAll() {
    // For RxMap, we update values like this
    permissions.updateAll((key, value) => true);
  }

  void resetToDefaults() {
    // Or update keys individually
    permissions['createEditSessions'] = true;
    permissions['manageAttendance'] = true;
    permissions['approvePlayers'] = false;
    permissions['selectTeam'] = true;
    permissions['inputMatchStats'] = true;
    permissions['viewAnalytics'] = true;
    permissions['postAnnouncements'] = true;
    permissions['logInjuries'] = false;
    permissions['viewPlayerProfiles'] = false;
  }

  List<String> getEnabledPermissions() {
    return permissions.entries
        .where((entry) => entry.value == true)
        .map((entry) => permissionLabels[entry.key]!)
        .toList();
  }
}
