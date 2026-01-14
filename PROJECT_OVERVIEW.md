# 🚴 BikeLog Strive App - Complete Project Overview

## 📋 Project Information

**Name:** BikeLog Strive App  
**Framework:** Flutter (Dart 3.9.2+)  
**State Management:** GetX  
**Architecture:** MVC (Model-View-Controller) with GetX bindings  
**API Base URL:** http://206.162.244.175:5100/api/v1  

---

## 🎯 Project Purpose

BikeLog Strive is a comprehensive **sports team management application** designed for coaches and players to:
- Create and manage sports sessions (Training, Match, GYM, Recovery)
- Track team member attendance and performance
- Manage match schedules and results
- Monitor player statistics and leaderboards
- Handle team communications and notifications
- Archive seasons and maintain historical data

---

## 📁 Project Structure

```
bikelog_strive_app/
├── lib/
│   ├── app/
│   │   ├── core/                      # Core utilities and services
│   │   │   ├── constants/             # App-wide constants (colors, images)
│   │   │   ├── services/              # Core services
│   │   │   │   ├── api_services/      # API integration
│   │   │   │   └── storage_service/   # Local storage (GetStorage, SecureStorage)
│   │   │   ├── theme/                 # App theming
│   │   │   ├── urls/                  # API endpoints
│   │   │   └── utils/                 # Utility functions
│   │   │
│   │   ├── data/                      # Data layer
│   │   │   └── models/                # Data models (JSON serializable)
│   │   │
│   │   ├── modules/                   # Feature modules
│   │   │   ├── auth/                  # Authentication flows
│   │   │   │   ├── sign_in/
│   │   │   │   ├── sign_up/
│   │   │   │   ├── forget_password/
│   │   │   │   ├── verify_account/
│   │   │   │   └── reset_password/
│   │   │   │
│   │   │   ├── splash/                # Splash screen
│   │   │   ├── onboarding/            # Onboarding screens
│   │   │   │
│   │   │   ├── home/                  # Main dashboards
│   │   │   │   ├── coach/             # Coach dashboard
│   │   │   │   └── player/            # Player dashboard
│   │   │   │
│   │   │   ├── session_form/          # Create sessions
│   │   │   ├── edit_session/          # Edit existing sessions
│   │   │   ├── session_details/       # View session details
│   │   │   ├── add_new_session/       # Session type selector
│   │   │   │
│   │   │   ├── sports/                # Sports-related features
│   │   │   │   ├── match/             # Match management
│   │   │   │   ├── upcoming_match_view/
│   │   │   │   └── completed_match/
│   │   │   │
│   │   │   ├── team/                  # Team management
│   │   │   │   ├── team_player_&_profile/
│   │   │   │   ├── leader_board/
│   │   │   │   ├── match_log/
│   │   │   │   ├── match_log_details/
│   │   │   │   ├── personal_season/
│   │   │   │   ├── personal_season_details/
│   │   │   │   ├── trainig_log/
│   │   │   │   └── training_details/
│   │   │   │
│   │   │   ├── team_management_dashboard/
│   │   │   ├── profile/               # User profile
│   │   │   ├── profile_details/
│   │   │   ├── edit_profile/
│   │   │   │
│   │   │   ├── profile_parts/         # Profile-related features
│   │   │   │   ├── about_us/
│   │   │   │   ├── archive_season/
│   │   │   │   ├── chat/
│   │   │   │   ├── player_request/
│   │   │   │   ├── privacy/
│   │   │   │   └── terms_of_service/
│   │   │   │
│   │   │   ├── analytics/             # Analytics and statistics
│   │   │   ├── calender/              # Calendar view
│   │   │   ├── notice_board/          # Team notices
│   │   │   ├── invite_members/        # Invite team members
│   │   │   ├── attendees_details/     # Attendance tracking
│   │   │   └── setting/               # App settings
│   │   │
│   │   ├── routes/                    # App routing (GetX)
│   │   │   ├── app_pages.dart         # Route definitions
│   │   │   └── app_routes.dart        # Route paths
│   │   │
│   │   └── shared_widgets/            # Reusable widgets
│   │
│   ├── main.dart                      # App entry point
│   └── my_app.dart                    # App configuration
│
├── assets/                            # Static assets
│   ├── fonts/                         # Poppins font family
│   ├── icons/                         # App icons
│   ├── images/                        # Images
│   │   ├── splash/
│   │   ├── onboarding/
│   │   ├── dashboard/
│   │   └── profile/
│   └── game_pitch/                    # Game field images
│
├── android/                           # Android platform
├── ios/                               # iOS platform
├── web/                               # Web platform
├── windows/                           # Windows platform
├── linux/                             # Linux platform
├── macos/                             # macOS platform
│
└── Documentation/                     # Project documentation
    ├── README.md
    ├── DOCUMENTATION_INDEX.md
    ├── ARCHITECTURE_DIAGRAM.md
    ├── IMPLEMENTATION_COMPLETE.md
    ├── CHANGES_SUMMARY.md
    └── DEPLOYMENT_CHECKLIST.md
```

---

## 🔑 Key Technologies & Dependencies

### Core Flutter Dependencies
- **flutter_screenutil** (5.9.3) - Responsive UI
- **get** (4.7.2) - State management & routing
- **dio** (5.9.0) - HTTP client for API calls
- **flutter_secure_storage** (9.2.4) - Secure token storage
- **get_storage** (2.1.1) - Local storage
- **json_annotation** (4.9.0) - JSON serialization

### UI & Widgets
- **pin_code_fields** (8.0.1) - OTP input
- **intl_phone_number_field** (0.2.1) - Phone number input
- **file_picker** (10.3.3) - File selection
- **cached_network_image** (3.4.1) - Image caching
- **flutter_svg** (2.2.1) - SVG support
- **font_awesome_flutter** (10.3.0) - Icons
- **auto_size_text** (3.0.0) - Auto-sizing text
- **badges** (3.1.2) - Badge widgets
- **dotted_border** (3.1.0) - Dotted borders

### Charts & Visualization
- **fl_chart** (1.1.1) - Charts
- **percent_indicator** (4.2.2) - Progress indicators
- **step_progress_indicator** (1.0.2) - Step progress

### Calendar & Timeline
- **table_calendar** (3.0.11) - Calendar widget
- **timeline_tile** (2.0.0) - Timeline UI
- **intl** (0.20.2) - Date/time formatting

### Map & Location
- **flutter_map** (8.2.2) - Map integration
- **latlong2** (0.9.1) - Latitude/longitude
- **flutter_map_tile_caching** (10.1.1) - Map caching

### Media
- **video_player** (2.10.0) - Video playback
- **chewie** (1.13.0) - Video player UI
- **image_picker** (1.2.1) - Image selection
- **photo_view** (0.14.0) - Image zoom
- **signature** (5.2.0) - Signature pad
- **carousel_slider** (4.2.1) - Image carousel

### UI Utilities
- **flutter_staggered_grid_view** (0.7.0) - Staggered grids
- **sticky_headers** (0.2.0) - Sticky headers
- **animated_text_kit** (4.2.2) - Text animations
- **skeletonizer** (2.1.2) - Skeleton loaders
- **fluttertoast** (9.0.0) - Toast messages

### Development
- **build_runner** (2.10.4) - Code generation
- **json_serializable** (6.11.3) - JSON code generation
- **flutter_lints** (5.0.0) - Linting

---

## 🎨 Design System

### Colors (AppColors)
- **Primary**: White (#FFFFFF)
- **Secondary**: Blue (#2F7FA6)
- **Text**: Dark Gray (#222222)
- **Tertiary**: Gold (#FFD700)
- **Gradient**: Blue gradient (72, 194, 255) → (47, 132, 163)

### Typography
- **Font Family**: Poppins (Regular, Medium, SemiBold, Bold)
- **Theme**: Custom AppTextTheme with Poppins

### Spacing & Layout
- **Design Size**: 360 x 690 (ScreenUtil)
- All sizes are responsive using `flutter_screenutil`

---

## 🔐 Authentication & Security

### Authentication Flow
1. **Splash Screen** → Check if user logged in
2. **Onboarding** → First-time user experience
3. **Sign In** → Email/password login
4. **Sign Up** → Create account with email verification
5. **Forget Password** → Password recovery flow
6. **Verify Account** → OTP verification
7. **Reset Password** → Set new password

### Token Management
- **Access Token**: Stored in `FlutterSecureStorage`
- **Refresh Token**: Stored in `FlutterSecureStorage`
- **Team ID**: Stored for team context
- **User Role**: Coach, Player, or Admin

### API Authentication
- Uses **Bearer token** in Authorization header
- Automatic token refresh via Dio interceptor
- Token validation before API calls
- Auto-logout on 401 Unauthorized

---

## 📡 API Integration

### API Service (`ApiService`)
Centralized API client with:
- **Base URL**: http://206.162.244.175:5100/api/v1
- **HTTP Methods**: GET, POST, PATCH
- **Authentication**: Automatic token injection
- **Error Handling**: Centralized error management
- **Interceptors**: Request/Response/Error logging
- **Multipart Upload**: File upload support

### Key API Endpoints
```dart
POST /api/v1/auth/login           // User login
POST /api/v1/user                 // Create account
GET  /api/v1/user/:userId         // Get user profile
PATCH /api/v1/user/:userId        // Update profile

POST /api/v1/trainingSession      // Create training session
POST /api/v1/matchSession         // Create match session
POST /api/v1/gymSession           // Create GYM session
POST /api/v1/recoverySession      // Create recovery session

GET  /api/v1/matchSession         // Get match sessions
GET  /api/v1/gymSession           // Get GYM sessions
GET  /api/v1/recoverySession      // Get recovery sessions
GET  /api/v1/trainingSession      // Get training sessions

PATCH /api/v1/matchSession/:id    // Update match session
PATCH /api/v1/gymSession/:id      // Update GYM session
PATCH /api/v1/recoverySession/:id // Update recovery session
PATCH /api/v1/trainingSession/:id // Update training session

GET  /api/v1/team/:teamId/members // Get team members
```

---

## 🏋️ Session Management

### Session Types
The app supports **4 types of sessions**:

#### 1. **Training Session**
- **Fields**: Date, time, location, intensity, notes, media
- **Intensity Levels**: Low, Medium, High
- **Players**: Select team members
- **API Endpoint**: `/trainingSession`

#### 2. **Match Session**
- **Fields**: Date, time, location, opponent team, competition, notes, media
- **Competition Types**: League, Cup, Challenge Game, Friendly
- **API Endpoint**: `/matchSession`
- **Special**: Tracks opponent team name

#### 3. **GYM Session**
- **Fields**: Date, time, location, exercises, player assignments
- **Exercises**: Push-ups, Pull-ups, Squats, Bench Press, Deadlifts, etc.
- **Assignment**: Assign specific exercises to players
- **API Endpoint**: `/gymSession`

#### 4. **Recovery Session**
- **Fields**: Date, time, location, intensity, notes
- **Focus**: Recovery and rest activities
- **API Endpoint**: `/recoverySession`

### Session Creation Flow
```
1. Navigate to "Add New Session"
2. Select session type (Training/Match/GYM/Recovery)
3. Fill required fields (date, time, location)
4. Add type-specific details
5. Optional: Add notes and media
6. Submit → API call → Success/Error feedback
7. Navigate back to home dashboard
```

### Session Editing Flow
```
1. View session details
2. Click "Edit" button
3. Pre-populated form with existing data
4. Modify fields as needed
5. Save changes → PATCH API call
6. Success feedback → Updated session
```

---

## 👥 User Roles

### 1. **Coach**
- Create and manage sessions
- Invite team members
- Track attendance
- View analytics
- Manage team roster
- Access to coach dashboard

### 2. **Player**
- View assigned sessions
- Check personal statistics
- View team calendar
- Access player dashboard
- Limited editing permissions

### 3. **Admin** (implied)
- Full system access
- Manage multiple teams
- System configuration

---

## 🏠 Dashboard Features

### Coach Dashboard (`HomeController`)
- **Upcoming Sessions**: List of scheduled sessions
- **Session Stats**: Training, matches, GYM sessions count
- **Approvals**: Player requests, session changes
- **Quick Actions**: Create session, invite members
- **Team Members**: View and manage roster
- **Recent Activity**: Latest team activities

### Player Dashboard
- **My Sessions**: Assigned sessions
- **Personal Stats**: Individual performance metrics
- **Team Calendar**: Upcoming events
- **Training Log**: Personal training history
- **Match Log**: Match participation

---

## 📊 Key Features

### 1. **Session Management**
- ✅ Create multiple session types
- ✅ Edit existing sessions
- ✅ View session details
- ✅ Cancel sessions
- ✅ Add media (images/videos)
- ✅ Location tagging
- ✅ Player assignment

### 2. **Team Management**
- ✅ Team member list
- ✅ Player profiles
- ✅ Invite members
- ✅ Player requests approval
- ✅ Team statistics
- ✅ Leaderboard

### 3. **Match Tracking**
- ✅ Upcoming matches
- ✅ Completed matches
- ✅ Match details (opponent, competition)
- ✅ Match media (photos/videos)
- ✅ Match results
- ✅ Match statistics

### 4. **Analytics**
- ✅ Performance charts
- ✅ Session history
- ✅ Player statistics
- ✅ Team progress
- ✅ Win/loss tracking
- ✅ Attendance tracking

### 5. **Calendar**
- ✅ Session calendar view
- ✅ Event scheduling
- ✅ Date filtering
- ✅ Month/week/day views

### 6. **Communication**
- ✅ Notice board
- ✅ Team chat
- ✅ Notifications
- ✅ Player requests

### 7. **Profile Management**
- ✅ User profile
- ✅ Edit profile
- ✅ Profile photos
- ✅ Settings
- ✅ About/Terms/Privacy

### 8. **Season Management**
- ✅ Archive seasons
- ✅ Season statistics
- ✅ Historical data
- ✅ Season comparison

---

## 🔄 State Management (GetX)

### Controllers
Each module has its own controller:
- **SessionFormController**: Manages session creation
- **EditSessionController**: Manages session editing
- **HomeController**: Manages dashboard state
- **SignInController**: Manages authentication
- **ProfileController**: Manages user profile
- etc.

### Reactive State
```dart
// Example from SessionFormController
var selectedSessionType = 'Training'.obs;
var isLoading = false.obs;
var selectedPlayers = <String>[].obs;
```

### Bindings
Each route has a binding for dependency injection:
```dart
GetPage(
  name: Routes.sessionForm,
  page: () => SessionFormView(),
  binding: SessionFormBinding(),
)
```

---

## 🗺️ Navigation (GetX Routes)

### Main Routes
```dart
Routes.splash                    // /splash
Routes.onboarding                // /onboarding
Routes.signIn                    // /sign-in
Routes.signUp                    // /sign-up
Routes.home                      // /coach
Routes.PLAYER                    // /player
Routes.teamManagementDashboard   // /team-management-dashboard
Routes.addNewSession             // /add-new-session
Routes.editSession               // /edit-session
Routes.sessionDetails            // /session-page
Routes.profile                   // /profile
Routes.MATCH                     // /match
Routes.ANALYTICS                 // /analytics
Routes.CALENDER                  // /calender
// ... and many more
```

---

## 📱 Responsive Design

### ScreenUtil Configuration
```dart
ScreenUtilInit(
  designSize: const Size(360, 690),
  minTextAdapt: true,
  splitScreenMode: true,
)
```

Usage:
```dart
16.w  // Adaptive width
16.h  // Adaptive height
16.sp // Adaptive font size
```

---

## 🎯 Current Implementation Status

### ✅ Completed Features
- Authentication flow (Sign In, Sign Up, Password Recovery)
- Session creation (Training, Match, GYM, Recovery)
- Session editing (all types)
- Session viewing
- Team member management
- Coach dashboard
- Player dashboard
- Profile management
- Calendar view
- Analytics
- Leaderboard
- Match tracking
- Media uploads

### 🚧 Known Areas for Enhancement
- Push notifications
- Real-time chat
- Advanced analytics
- Offline mode
- Performance optimization
- Unit tests
- Integration tests

---

## 🛠️ Development Setup

### Prerequisites
- Flutter SDK 3.9.2+
- Dart SDK 3.9.2+
- Android Studio / VS Code
- iOS development tools (for Mac)

### Installation
```bash
# Clone repository
git clone <repository-url>

# Navigate to project
cd bikelog_strive_app

# Install dependencies
flutter pub get

# Run build_runner for JSON serialization
flutter pub run build_runner build --delete-conflicting-outputs

# Run app
flutter run
```

### Build Commands
```bash
# Debug build
flutter run

# Release build (Android)
flutter build apk --release

# Release build (iOS)
flutter build ios --release

# Web build
flutter build web
```

---

## 📝 Code Conventions

### File Naming
- **Views**: `*_view.dart`
- **Controllers**: `*_controller.dart`
- **Bindings**: `*_binding.dart`
- **Models**: `*_model.dart`
- **Widgets**: descriptive names in `snake_case`

### Folder Structure (Each Module)
```
module_name/
├── bindings/
│   └── module_name_binding.dart
├── controllers/
│   └── module_name_controller.dart
└── views/
    ├── module_name_view.dart
    └── widgets/
        └── custom_widgets.dart
```

---

## 🐛 Debugging & Logging

### Debug Prints
The app uses extensive debug logging:
```dart
debugPrint('✅ Success message');
debugPrint('❌ Error message');
debugPrint('🔍 Debug info');
debugPrint('📋 Data: $data');
```

### API Logging
- Request URL
- Request headers
- Request body
- Response status
- Response data
- Error details

---

## 📚 Documentation Files

The project includes comprehensive documentation:

1. **README.md** - Basic project info
2. **DOCUMENTATION_INDEX.md** - Documentation navigation
3. **ARCHITECTURE_DIAGRAM.md** - System architecture diagrams
4. **IMPLEMENTATION_COMPLETE.md** - Implementation details
5. **CHANGES_SUMMARY.md** - Change logs
6. **DEPLOYMENT_CHECKLIST.md** - Deployment guide
7. **MATCH_SESSION_QUICK_REFERENCE.md** - Match session reference
8. **MATCH_SESSION_IMPLEMENTATION.md** - Match implementation

---

## 🚀 Next Steps

### For New Developers
1. Read this PROJECT_OVERVIEW.md
2. Review ARCHITECTURE_DIAGRAM.md
3. Explore the code starting from `main.dart`
4. Run the app and test features
5. Review existing controllers and views
6. Start contributing!

### For Feature Development
1. Identify the module to modify
2. Review the controller logic
3. Update the view if needed
4. Test thoroughly
5. Follow the existing code patterns
6. Document changes

---

## 💡 Tips & Best Practices

1. **Always use GetX** for state management
2. **Use ScreenUtil** for responsive sizing
3. **Secure tokens** with FlutterSecureStorage
4. **Validate inputs** before API calls
5. **Handle errors** gracefully
6. **Log appropriately** for debugging
7. **Follow the existing** folder structure
8. **Reuse widgets** from shared_widgets
9. **Test on multiple** screen sizes
10. **Keep controllers** focused and simple

---

## 🔗 Important Links

- **Flutter Docs**: https://docs.flutter.dev/
- **GetX Docs**: https://pub.dev/packages/get
- **Dio Docs**: https://pub.dev/packages/dio
- **ScreenUtil**: https://pub.dev/packages/flutter_screenutil

---

## 📞 Support

For questions or issues:
1. Check existing documentation
2. Review code comments
3. Check debug logs
4. Consult team members

---

**Last Updated**: January 13, 2026  
**Version**: 1.0.0  
**Author**: Development Team

---

*This comprehensive overview provides everything you need to understand and work with the BikeLog Strive application. Happy coding! 🚀*
