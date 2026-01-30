# API Endpoints Summary

**Base URL:** `http://76.13.22.47:5000/api/v1`

## Centralized Endpoints (Using Urls Class)

### Authentication Endpoints
- ✅ `POST /auth/login` → `Urls.userLogin`
- ✅ `POST /auth/send-otp` → `Urls.sendOtp`
- ✅ `POST /auth/verify-otp` → `Urls.verifyOtp`
- ✅ `POST /auth/reset-password` → `Urls.resetPassword`
- ✅ `POST /auth/signin` → `Urls.signUp`

### User Management
- ✅ `POST /user` → `Urls.createAccount` (sign up)
- ✅ `GET /user/{userId}` → `Urls.getUserById(userId)`
- ✅ `PUT /user/{userId}` → `Urls.editProfile(userId)`

### Match Sessions
- ✅ `GET /matchSession/{matchId}` → `Urls.getMatchById(matchId)`
- ✅ `POST /matchSession/` → `Urls.matchSession`
- ✅ `PUT /matchSession/{matchId}` → Uses `Urls.baseUrl`

### Training Sessions
- ✅ `GET /trainingSession/team/{teamId}` → Uses `Urls.baseUrl`
- ✅ `POST /trainingSession/` → `Urls.trainingSession`

### Gym Sessions
- ✅ `GET /gymSession/byTeamId/{teamId}` → Uses `Urls.baseUrl`
- ✅ `POST /gymSession/` → `Urls.gymSession`

### Recovery Sessions
- ✅ `GET /recoverySession/{sessionId}` → Uses `Urls.baseUrl`
- ✅ `POST /recoverySession/` → `Urls.recoverySession`

### Analytics
- ✅ `GET /analytics/team/{teamId}/attendance` → Uses `Urls.baseUrl`
- ✅ `GET /analytics/team/{teamId}/player-list` → Uses `Urls.baseUrl`
- ✅ `GET /analytics/team/{teamId}/player-fitness-analytics` → Uses `Urls.baseUrl`
- ✅ `GET /analytics/player/{playerId}/player-analytics` → Uses `Urls.baseUrl`
- ✅ `GET /analytics/player/{playerId}/match/{matchId}/stats` → Uses `Urls.baseUrl`

### Calendar
- ✅ `GET /calender/sessions` → `Urls.calendarSessions`

### Team
- ✅ `GET /team/{teamId}` → Uses `Urls.baseUrl`

### Notifications
- ✅ `GET /notifications` → `Urls.notifications`
- ✅ `POST /notifications/marked-as-read` → `Urls.markNotificationsRead`

### Profile/Fitness/Injuries
- ✅ `GET /profile/{profileId}/fitness-tests` → Uses `Urls.baseUrl`
- ✅ `DELETE /profile/{profileId}/fitness-tests/{testId}` → Uses `Urls.baseUrl`
- ✅ `GET /profile/{profileId}/injuries` → Uses `Urls.baseUrl`
- ✅ `DELETE /profile/{profileId}/injuries/{injuryId}` → Uses `Urls.baseUrl`

## Files Modified for API Centralization

### Auth Module
1. ✅ `lib/app/modules/auth/forget_password/controllers/forget_password_controller.dart` - Uses `Urls.sendOtp`
2. ✅ `lib/app/modules/auth/verify_account/controllers/verify_account_controller.dart` - Uses `Urls.verifyOtp` & `Urls.sendOtp`
3. ✅ `lib/app/modules/auth/reset_password/controllers/reset_password_controller.dart` - Uses `Urls.resetPassword`
4. ✅ `lib/app/modules/auth/sign_in/repository/repository.dart` - Uses `Urls.userLogin`

### Model Updates
5. ✅ `lib/app/modules/auth/sign_in/views/models/login_response_model.dart` - Updated to match new API response with Team object
6. ✅ `lib/app/modules/auth/sign_in/controllers/sign_in_controller.dart` - Updated to extract teamId from user.team

### Core
7. ✅ `lib/app/core/urls/urls.dart` - Comprehensive centralized endpoint configuration

## Status: ✅ ALL AUTH ENDPOINTS UPDATED

All authentication and core API endpoints now use the centralized `Urls` class. This ensures:
- Single point of configuration for API base URL
- Easy maintenance and updates
- Consistent API call patterns
- No scattered hardcoded URLs in the codebase

## Configuration
- Base URL: `http://76.13.22.47:5000/api/v1`
- Port: 5000 (updated from 5100)
- All endpoints derived from baseUrl constant
