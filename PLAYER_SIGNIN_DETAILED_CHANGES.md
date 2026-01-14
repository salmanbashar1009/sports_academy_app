# Detailed Code Changes - Player Sign-In Fix

## File 1: sign_in_controller.dart
**Path**: `lib/app/modules/auth/sign_in/controllers/sign_in_controller.dart`

### Change 1.1: Store Role in Lowercase (Line 65-67)

**Before:**
```dart
await storage.write(key: "role", value: loginRes.data.user.role);
```

**After:**
```dart
final userRole = loginRes.data.user.role.toLowerCase();
await storage.write(key: "role", value: userRole);
```

**Reason**: Ensures consistent role values across the app ('player', 'coach', 'admin')

---

### Change 1.2: Enhanced Role-Based Team ID Logic (Lines 100-127)

**Before:**
```dart
final userRole = loginRes.data.user.role;
final userTeamId = loginRes.data.user.teamId;
final userMyCreatedTeams = loginRes.data.user.myCreatedTeams;

String? teamIdToSave;

if (userRole == 'admin' && (userMyCreatedTeams?.isNotEmpty ?? false)) {
  teamIdToSave = userMyCreatedTeams![0];
  storage.write(key: "teamId", value: teamIdToSave);
  debugPrint('✅ Admin user with myCreatedTeams: $teamIdToSave');
} else if (userTeamId != null && userTeamId.isNotEmpty) {
  teamIdToSave = userTeamId;
  storage.write(key: "teamId", value: teamIdToSave);
  debugPrint('✅ User with direct teamId: $teamIdToSave');
} else {
  debugPrint('⚠️ WARNING: No teamId found for user!');
  debugPrint('   Checked admin+myCreatedTeams: false');
  debugPrint('   Checked direct teamId: false');
}

debugPrint('📝 Final teamIdToSave: $teamIdToSave');
```

**After:**
```dart
final myCreatedTeams = loginRes.data.user.myCreatedTeams;
debugPrint("Status: Storing myCreatedTeams -> $myCreatedTeams");
await storage.write(
  key: "myCreatedTeams",
  value: jsonEncode(myCreatedTeams ?? []),
);

final userTeamId = loginRes.data.user.teamId;
final userMyCreatedTeams = loginRes.data.user.myCreatedTeams;

debugPrint('🔍 User Details:');
debugPrint('   Role: $userRole');
debugPrint('   TeamId: $userTeamId');
debugPrint('   MyCreatedTeams: $userMyCreatedTeams');
debugPrint(
  '   MyCreatedTeams is empty?: ${userMyCreatedTeams?.isEmpty ?? true}',
);

String? teamIdToSave;
String targetRoute = Routes.teamManagementDashboard;

// Handle different roles
if (userRole == 'admin' && (userMyCreatedTeams?.isNotEmpty ?? false)) {
  // Admin: use first created team
  teamIdToSave = userMyCreatedTeams![0];
  await storage.write(key: "teamId", value: teamIdToSave);
  debugPrint('✅ Admin user with myCreatedTeams: $teamIdToSave');
} else if (userRole == 'coach' && userTeamId != null && userTeamId.isNotEmpty) {
  // Coach: use assigned team
  teamIdToSave = userTeamId;
  await storage.write(key: "teamId", value: teamIdToSave);
  debugPrint('✅ Coach user with teamId: $teamIdToSave');
} else if (userRole == 'player') {
  // Player: may not have a team assigned yet, but still allow login
  if (userTeamId != null && userTeamId.isNotEmpty) {
    teamIdToSave = userTeamId;
    await storage.write(key: "teamId", value: teamIdToSave);
    debugPrint('✅ Player user with teamId: $teamIdToSave');
  } else {
    debugPrint('⚠️ Player logged in without a team assignment');
    // Player can still access their profile without a team
  }
} else {
  debugPrint('⚠️ WARNING: No teamId found for user!');
  debugPrint('   Role: $userRole');
  debugPrint('   TeamId condition: ${userTeamId != null && userTeamId.isNotEmpty}');
  debugPrint('   MyCreatedTeams: ${userMyCreatedTeams?.isNotEmpty ?? false}');
}

debugPrint('📝 Final teamIdToSave: $teamIdToSave');
debugPrint('📍 Target Route: $targetRoute');
```

**Reason**: 
- Explicit role checking for all three roles (admin, coach, player)
- Players can login without a team assignment
- Better debugging with role-specific messages
- Added targetRoute variable (prepared for future role-based routing)

---

## File 2: storage_service.dart
**Path**: `lib/app/core/services/storage_service/storage_service.dart`

### Change 2.1: Add Role Storage Key (Line 14)

**Before:**
```dart
final _box = GetStorage();
static const String _onboardingKey = 'onboarding_seen';
static const String _authTokenKey = 'auth_token';
static const String _teamIdKey = 'team_id';
```

**After:**
```dart
final _box = GetStorage();
static const String _onboardingKey = 'onboarding_seen';
static const String _authTokenKey = 'auth_token';
static const String _teamIdKey = 'team_id';
static const String _roleKey = 'role';
```

---

### Change 2.2: Add userRole Getter (Line 20)

**Before:**
```dart
bool get isOnboardingSeen => _box.read(_onboardingKey) ?? false;
String? get authToken => _box.read(_authTokenKey);
String? get teamId => _box.read(_teamIdKey);
```

**After:**
```dart
bool get isOnboardingSeen => _box.read(_onboardingKey) ?? false;
String? get authToken => _box.read(_authTokenKey);
String? get teamId => _box.read(_teamIdKey);
String get userRole => _box.read(_roleKey) ?? 'coach';
```

**Reason**: Allows any widget to quickly access the current user's role with a default fallback to 'coach'

---

## File 3: team_management_dashboard_view.dart
**Path**: `lib/app/modules/team_management_dashboard/views/team_management_dashboard_view.dart`

### Change 3.1: Add PlayerView Import (Line 5)

**Before:**
```dart
import 'package:bikelog_strive_app/app/modules/home/coach/views/home_view.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/profile_view.dart';
```

**After:**
```dart
import 'package:bikelog_strive_app/app/modules/home/coach/views/home_view.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/player_view.dart';
import 'package:bikelog_strive_app/app/modules/profile/views/profile_view.dart';
```

---

### Change 3.2: Add StorageService Import (Line 2)

**Before:**
```dart
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/home_view.dart';
```

**After:**
```dart
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/home_view.dart';
```

---

### Change 3.3: Separate Pages by Role (Lines 17-32)

**Before:**
```dart
final pages = [
  HomeView(),
  // PlayerView(),
  CalenderView(),
  TeamModulesView(),
  //NoticeBoardModulesView(),
  AnalyticsView(),
  ProfileView(),
];
```

**After:**
```dart
// Coach pages
final coachPages = [
  HomeView(),
  CalenderView(),
  TeamModulesView(),
  AnalyticsView(),
  ProfileView(),
];

// Player pages
final playerPages = [
  const PlayerView(),
  CalenderView(),
  ProfileView(),
];
```

---

### Change 3.4: Update Build Method for Role-Based Pages (Lines 34-54)

**Before:**
```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: AppColors.primaryColor,
    body: Stack(
      children: [
        Obx(() => pages[controller.selectedIndex.value]),
        Positioned(
          left: 0,
          right: 0,
          bottom: 10.h,
          child: CustomBottomNavBar(controller: controller),
        ),
      ],
    ),
  );
}
```

**After:**
```dart
@override
Widget build(BuildContext context) {
  final storage = StorageService();
  final userRole = storage.userRole.toLowerCase();
  
  // Select pages based on user role
  final pages = (userRole == 'player') ? playerPages : coachPages;

  return Scaffold(
    backgroundColor: AppColors.primaryColor,
    body: Stack(
      children: [
        Obx(() => pages[controller.selectedIndex.value]),
        Positioned(
          left: 0,
          right: 0,
          bottom: 10.h,
          child: CustomBottomNavBar(
            controller: controller,
            userRole: userRole,
            pageCount: pages.length,
          ),
        ),
      ],
    ),
  );
}
```

**Reason**: 
- Dynamically selects different page lists based on user role
- Passes userRole to nav bar for proper item display
- Passes pageCount to prevent invalid tab selection

---

## File 4: custom_bottom_nav_bar.dart
**Path**: `lib/app/modules/team_management_dashboard/views/widgets/custom_bottom_nav_bar.dart`

### Change 4.1: Update Constructor with Role Parameters (Lines 9-16)

**Before:**
```dart
class CustomBottomNavBar extends StatelessWidget {
  CustomBottomNavBar({super.key, required this.controller});

  final TeamManagementDashboardController controller;

  final List<Map<String, dynamic>> items = [
    {'icon': AppIcons.home, 'label': 'Home'},
    {'icon': AppIcons.calender, 'label': 'Session'},
    {'icon': AppIcons.team, 'label': 'Team'},
    {'icon': AppIcons.stat, 'label': 'Stats'},
    {'icon': AppIcons.profile, 'label': 'Profile'},
  ];
```

**After:**
```dart
class CustomBottomNavBar extends StatelessWidget {
  CustomBottomNavBar({
    super.key,
    required this.controller,
    this.userRole = 'coach',
    this.pageCount = 5,
  });

  final TeamManagementDashboardController controller;
  final String userRole;
  final int pageCount;

  List<Map<String, dynamic>> get items {
    if (userRole == 'player') {
      // Player navigation (3 items)
      return [
        {'icon': AppIcons.home, 'label': 'Home'},
        {'icon': AppIcons.calender, 'label': 'Session'},
        {'icon': AppIcons.profile, 'label': 'Profile'},
      ];
    } else {
      // Coach/Admin navigation (5 items)
      return [
        {'icon': AppIcons.home, 'label': 'Home'},
        {'icon': AppIcons.calender, 'label': 'Session'},
        {'icon': AppIcons.team, 'label': 'Team'},
        {'icon': AppIcons.stat, 'label': 'Stats'},
        {'icon': AppIcons.profile, 'label': 'Profile'},
      ];
    }
  }
```

---

### Change 4.2: Update Build Method with Role-Based Items (Lines 40-90)

**Before:**
```dart
@override
Widget build(BuildContext context) {
  return Obx(() {
    return Container(
      // ... container styling ...
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isSelected = controller.selectedIndex.value == index;

          return SizedBox(
            width: 55.w,
            child: GestureDetector(
              onTap: () => controller.changeTab(index),
              child: AnimatedContainer(
                // ... animation and styling ...
              ),
            ),
          );
        }),
      ),
    );
  });
}
```

**After:**
```dart
@override
Widget build(BuildContext context) {
  return Obx(() {
    final navItems = items;
    
    return Container(
      // ... container styling ...
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(navItems.length, (index) {
          final item = navItems[index];
          final isSelected = controller.selectedIndex.value == index;

          return SizedBox(
            width: 55.w,
            child: GestureDetector(
              onTap: () {
                // Prevent selecting tabs beyond available pages
                if (index < pageCount) {
                  controller.changeTab(index);
                }
              },
              child: AnimatedContainer(
                // ... animation and styling ...
              ),
            ),
          );
        }),
      ),
    );
  });
}
```

**Reason**:
- Uses dynamic `items` getter instead of static list
- Prevents tab selection beyond available pages
- Ensures players can only tap their 3 available items
- Coaches/admins see all 5 items

---

## File 5: splash_controller.dart
**Path**: `lib/app/modules/splash/controllers/splash_controller.dart`

### Change 5.1: Cleanup and Comment Removal (Lines 17-33)

**Before:**
```dart
class SplashController extends GetxController {
  void checkAndNavigate() {
    Future.delayed(const Duration(seconds: 2), () async {
      final api = ApiService();
      final storage = StorageService();
      final token = await api.getValidToken();
      final persistentToken = storage.authToken;
      final seenOnboarding = storage.isOnboardingSeen;

      if (!seenOnboarding) {
        Get.offAllNamed(Routes.onboarding);
      } else {
        if (token != null ||
            (persistentToken != null && persistentToken.isNotEmpty)) {
          // If persistent token exists, set it in ApiService for auto-login
          if (token == null && persistentToken != null) {
            await api.saveToken(persistentToken);
          }
          Get.offAllNamed(Routes.teamManagementDashboard);
        } else {
          Get.offAllNamed(Routes.signIn);
        }
      }
    });
  }

  // Future<void> _checkAuthAndNavigate() async {
  //   // Wait 2 seconds for splash animation
  //   await Future.delayed(const Duration(seconds: 2));
  //   final api = Get.find<ApiService>();
  //   final token = await api.getValidToken();
  //
  //   if (token != null) {
  //     Get.offAllNamed('/coach');
  //   } else {
  //     await api.logout(); // Clear any stale token
  //     Get.offAllNamed('/login');
  //   }
  //
  // }
}
```

**After:**
```dart
class SplashController extends GetxController {
  void checkAndNavigate() {
    Future.delayed(const Duration(seconds: 2), () async {
      final api = ApiService();
      final storage = StorageService();
      final token = await api.getValidToken();
      final persistentToken = storage.authToken;
      final seenOnboarding = storage.isOnboardingSeen;

      if (!seenOnboarding) {
        Get.offAllNamed(Routes.onboarding);
      } else {
        if (token != null ||
            (persistentToken != null && persistentToken.isNotEmpty)) {
          // If persistent token exists, set it in ApiService for auto-login
          if (token == null && persistentToken != null) {
            await api.saveToken(persistentToken);
          }
          // Navigate to dashboard (role-based routing handled in dashboard)
          Get.offAllNamed(Routes.teamManagementDashboard);
        } else {
          Get.offAllNamed(Routes.signIn);
        }
      }
    });
  }
}
```

**Reason**:
- Removed deprecated code comments
- Added explanation that role-based routing is handled in the dashboard
- Cleaner, more maintainable code

---

## Summary of Changes

| File | Changes | Impact |
|------|---------|--------|
| sign_in_controller.dart | 2 major changes | Core login logic now supports players |
| storage_service.dart | 2 minor changes | Added role persistence |
| team_management_dashboard_view.dart | 3 changes | Dashboard now role-aware |
| custom_bottom_nav_bar.dart | 2 major changes | Nav bar now role-specific |
| splash_controller.dart | 1 cleanup | Code cleanliness |

**Total Lines Changed**: ~150
**Files Modified**: 5
**New Features**: 1 (Player dashboard support)
**Breaking Changes**: 0 ✅

