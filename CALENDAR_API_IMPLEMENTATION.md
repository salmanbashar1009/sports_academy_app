# Calendar API Implementation Guide

## Overview
This implementation integrates the calendar API with dynamic parameters to fetch and display calendar sessions (Training, GYM, Match, Recovery) in the BikeLog Strive app.

## API Endpoint
```
GET http://206.162.244.175:5100/api/v1/calender/sessions
```

## Query Parameters (All Dynamic)
- `teamId` - Team identifier (required)
- `playerId` - Player identifier (optional)
- `view` - View type: "month" or "week"
- `year` - Current year (e.g., 2026)
- `month` - Current month (1-12)
- `week` - Current week number (1-5)

## Files Created/Modified

### 1. **Model** - `calendar_session_model.dart`
Location: `lib/app/modules/calender/calender/models/calendar_session_model.dart`

**Purpose**: Handles API response parsing and session data structure.

**Key Features**:
- Flexible session type detection (training, gym, match, recovery)
- Date parsing and validation
- Helper methods for UI display

**Usage**:
```dart
final response = CalendarSessionResponse.fromJson(apiResponse);
final sessions = response.data; // List<CalendarSession>
```

### 2. **URLs** - `urls.dart`
Location: `lib/app/core/urls/urls.dart`

**Added**:
```dart
static const String calendarSessions = '$baseUrl/calender/sessions';
```

### 3. **Storage Service** - `storage_service.dart`
Location: `lib/app/core/services/storage_service/storage_service.dart`

**Added**:
- `playerId` getter and setter
- `savePlayerId(String id)` method

**Usage**:
```dart
final storageService = StorageService();
await storageService.savePlayerId('6912c3b0beb0f2689dc8efe9');
await storageService.saveTeamId('6911ba5a8a8cdc09a7b98909');
```

### 4. **Controller** - `calender_controller.dart`
Location: `lib/app/modules/calender/calender/controllers/calender_controller.dart`

**Key Changes**:
- Added API integration with `ApiService`
- Dynamic query parameter building
- Loading state management
- Session filtering by day and type
- Auto-refresh on date/view changes

**New Observable Variables**:
```dart
final isLoading = false.obs;
final sessions = <CalendarSession>[].obs;
final teamId = RxnString();
final playerId = RxnString();
```

**Key Methods**:
- `fetchSessions()` - Fetches sessions from API with dynamic parameters
- `getSessionsForDay(int day)` - Returns sessions for a specific day
- `setPlayerId(String id)` - Updates playerId and refetches
- `setTeamId(String id)` - Updates teamId and refetches

### 5. **View** - `calender_view.dart`
Location: `lib/app/modules/calender/calender/views/calender_view.dart`

**Key Changes**:
- Added loading indicator
- Dynamic event card generation based on API data
- Session type-based icon and color selection
- Empty state handling

## How It Works

### 1. **Initialization**
When the calendar screen loads:
```dart
@override
void onInit() {
  super.onInit();
  _loadUserData(); // Loads teamId and playerId from storage
}
```

### 2. **Fetching Sessions**
The controller automatically fetches sessions with dynamic parameters:
```dart
final queryParams = {
  'teamId': teamId.value!,
  'view': isMonthView.value ? 'month' : 'week',
  'year': currentDate.value.year.toString(),
  'month': currentDate.value.month.toString(),
  'week': currentWeekNumber.toString(),
};

if (playerId.value != null) {
  queryParams['playerId'] = playerId.value!;
}
```

### 3. **Displaying Sessions**
The view dynamically renders event cards based on fetched sessions:
```dart
final sessionsToday = controller.getSessionsForDay(today.day);

// Maps each session to an EventCardWidget
sessionsToday.map((session) {
  // Determines icon and color based on session type
  // Creates EventCardWidget with session data
})
```

### 4. **Auto-Refresh**
Sessions are automatically refetched when:
- View mode changes (month ↔ week)
- Month changes (previous/next)
- Date is selected
- TeamId or PlayerId is updated

## Session Types & UI Mapping

| Type | Icon | Color | Modal |
|------|------|-------|-------|
| Training | `fitness_center` | Green (#4CAF50) | EventDetailsModal |
| GYM | `sports_soccer` | Amber (#FFC107) | GymCalendar |
| Match | `emoji_events` | Blue (#2196F3) | MatchCalendar |
| Recovery | `self_improvement` | Purple (#9C27B0) | - |

## API Response Expected Format

```json
{
  "success": true,
  "message": "Sessions fetched successfully",
  "data": [
    {
      "_id": "session_id_here",
      "type": "training",
      "date": "2026-01-15T00:00:00.000Z",
      "startTime": "6:00 PM",
      "endTime": "7:30 PM",
      "location": "Main Field",
      "notes": "Focus on stamina",
      "assignedPlayers": ["player_id_1", "player_id_2"],
      "teamId": "team_id_here",
      "playerId": "player_id_here"
    }
  ]
}
```

## Setting Up Team and Player IDs

### Option 1: From Login Response
Save IDs when user logs in:
```dart
// In your login controller
final storageService = StorageService();
await storageService.saveTeamId(loginResponse['teamId']);
await storageService.savePlayerId(loginResponse['playerId']);
```

### Option 2: Manual Update
Update IDs programmatically:
```dart
final calendarController = Get.find<CalenderController>();
calendarController.setTeamId('6911ba5a8a8cdc09a7b98909');
calendarController.setPlayerId('6912c3b0beb0f2689dc8efe9');
```

## Testing the Implementation

### 1. **Check Storage**
```dart
final storageService = StorageService();
print('Team ID: ${storageService.teamId}');
print('Player ID: ${storageService.playerId}');
```

### 2. **Monitor API Calls**
Look for debug prints in console:
```
📅 Fetching calendar sessions with params: {teamId: ..., view: month, ...}
✅ Fetched 3 sessions
```

### 3. **Test Different Views**
- Switch between month and week view
- Navigate to different months
- Check if sessions appear on correct dates

## Error Handling

### No TeamId
```
⚠️ TeamId is null, cannot fetch sessions
```
**Solution**: Ensure teamId is saved in storage

### API Error
```
❌ Error fetching calendar sessions: [error details]
```
**Solution**: Check network connection and API endpoint

### Empty Response
Shows: "No sessions scheduled for today"

## Troubleshooting

### Sessions Not Showing
1. Check if teamId is set in storage
2. Verify API endpoint is correct
3. Check console for API errors
4. Ensure date parameters are correct

### Loading Forever
1. Check network connection
2. Verify API is responding
3. Check for errors in console

### Wrong Sessions Displayed
1. Verify date parsing in model
2. Check session type detection logic
3. Ensure calendar grid is using correct month/year

## Future Enhancements

1. **Pull to Refresh**: Add swipe-down to refresh sessions
2. **Caching**: Cache sessions locally for offline viewing
3. **Real-time Updates**: Use WebSocket for live session updates
4. **Filtering**: Add filters for session types
5. **Search**: Search sessions by location or notes
6. **Week View Integration**: Extend API integration to weekly view

## Notes

- All parameters are dynamically generated based on current state
- The API is called automatically on initialization and state changes
- Sessions are filtered by day for display in the calendar
- Loading states prevent multiple simultaneous API calls
- Error handling shows user-friendly messages via snackbar
