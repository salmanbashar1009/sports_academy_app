# Event Details Screen API Integration

## Overview
The Event Details screen (Training/GYM/Match modal) now fetches data dynamically from the calendar API with the following features:
- ✅ Dynamic attendance list with names and status from API
- ✅ Location map showing coordinates from API
- ✅ Media/photos displayed from API (output field, not upload)
- ✅ Session notes from API
- ✅ All data fetched using same calendar API endpoint

## API Endpoint
```
GET http://206.162.244.175:5100/api/v1/calender/sessions
```

## Query Parameters
```dart
{
  'teamId': 'team_id_from_storage',
  'sessionId': 'session_id_from_calendar'
}
```

## Files Modified

### 1. **Controller** - `training_gym_matchController.dart`
**Key Changes:**
- Added API integration with `ApiService`
- Added `initializeWithSession(CalendarSession session)` method
- Fetches session details from API
- Parses attendance data from multiple possible field names
- Parses location coordinates (supports multiple formats)
- Parses media files from API
- Generates initials automatically from player names
- Flexible status parsing (attending/not attending/pending)

**New Observable Variables:**
```dart
final locationCoordinates = Rxn<LatLng>();  // For map display
final mediaFiles = <String>[].obs;          // Photos from API
String? sessionId;
CalendarSession? currentSession;
```

**Key Methods:**
- `initializeWithSession(CalendarSession session)` - Initialize with session data
- `loadEventDetails()` - Fetch details from API
- `_parseLocationCoordinates(data)` - Parse location in multiple formats
- `_parseAttendance(data)` - Parse attendance/player data
- `_parseMediaFiles(data)` - Parse media/photos/images

### 2. **View** - `evining_training.dart`
**Key Changes:**
- Accepts `CalendarSession? session` parameter
- Displays dynamic location map from API coordinates
- Shows media grid from API photos
- Removed file picker (now shows API media only)
- Uses `CachedNetworkImage` for efficient image loading

**New Widgets:**
- `_buildLocationCard(LatLng coordinates)` - Dynamic map with API coordinates
- `_buildMediaGrid()` - Grid of photos from API

### 3. **Calendar View** - `calender_view.dart`
**Updated:**
- Passes `session` data to `EventDetailsModal(session: session)`

## API Response Expected Format

### Session Details Response
```json
{
  "success": true,
  "message": "Session details fetched",
  "data": {
    "_id": "session_id",
    "type": "training",
    "date": "2026-01-15T00:00:00.000Z",
    "startTime": "6:00 PM",
    "endTime": "7:30 PM",
    "location": "Main Field",
    "notes": "Focus on stamina and endurance",
    
    // Location (supports multiple formats)
    "latitude": 37.755,
    "longitude": -122.447,
    // OR
    "locationCoordinates": {
      "latitude": 37.755,
      "longitude": -122.447
    },
    // OR
    "coordinates": [37.755, -122.447],
    
    // Attendance (supports multiple field names)
    "attendance": [
      {
        "_id": "player_id_1",
        "name": "John Doe",
        "status": "attending",
        "note": null
      },
      {
        "_id": "player_id_2",
        "name": "Jane Smith",
        "status": "not attending",
        "note": "injured"
      }
    ],
    // OR "assignedPlayers" or "players"
    
    // Media (supports multiple field names)
    "media": [
      "https://example.com/photo1.jpg",
      "https://example.com/photo2.jpg"
    ]
    // OR "photos", "images", or "attachments"
  }
}
```

## Attendance Data Parsing

### Flexible Field Names
The controller supports multiple field name variations:

**Player Name:**
- `name`
- `playerName`
- `userName`

**Player ID:**
- `_id`
- `id`
- `playerId`

**Status:**
- `status`
- `attendanceStatus`

**Note:**
- `note`
- `reason`

### Status Parsing
The controller intelligently parses status:
- **Attending**: "attending", "present", "true"
- **Not Attending**: "not attending", "absent", "false"
- **Pending**: anything else or null

### Initials Generation
Automatically generates initials from name:
- "John Doe" → "JD"
- "Alice" → "A"
- Empty → "??"

## Location Coordinates Parsing

Supports multiple formats:

### Format 1: Separate Fields
```json
{
  "latitude": 37.755,
  "longitude": -122.447
}
```

### Format 2: Nested Object
```json
{
  "locationCoordinates": {
    "latitude": 37.755,
    "longitude": -122.447
  }
}
```

### Format 3: Array
```json
{
  "coordinates": [37.755, -122.447]
}
```

**Default**: If no coordinates provided, uses `LatLng(37.755, -122.447)`

## Media Files Parsing

Supports multiple field names:
- `media`
- `photos`
- `images`
- `attachments`

All should be arrays of URL strings:
```json
{
  "media": [
    "https://example.com/photo1.jpg",
    "https://example.com/photo2.jpg"
  ]
}
```

## How It Works

### 1. User Clicks Event Card
```dart
// In calendar_view.dart
EventCardWidget(
  onTap: () {
    showModalBottomSheet(
      builder: (context) => EventDetailsModal(session: session),
    );
  },
)
```

### 2. Modal Initializes
```dart
// In evining_training.dart
EventDetailsModal({this.session});

@override
Widget build(BuildContext context) {
  if (session != null) {
    controller.initializeWithSession(session!);
  }
  // ...
}
```

### 3. Controller Fetches Data
```dart
// In training_gym_matchController.dart
void initializeWithSession(CalendarSession session) {
  currentSession = session;
  sessionId = session.id;
  loadEventDetails(); // Fetches from API
}
```

### 4. Data is Parsed and Displayed
- Attendance list populated
- Location map updated with coordinates
- Media grid shows photos
- Notes displayed

## UI Features

### Attendance Cards
- Shows player name with initials
- Color-coded by status:
  - 🟢 Green: Attending
  - 🔴 Red: Not Attending
  - 🟡 Orange: Pending
- Displays notes/reasons if available

### Location Map
- Interactive map with OpenStreetMap tiles
- Red marker at session location
- Zoom level: 15.5
- Disable rotation for better UX

### Media Grid
- 3 columns
- Cached images for performance
- Loading placeholder
- Error fallback icon
- Tap to view full size (can be added)

## Error Handling

### No Session ID
```
⚠️ Session ID is null
```

### No Team ID
```
⚠️ Team ID is null
```

### API Error
Shows snackbar: "Failed to load session details"

### Empty Data
- No attendance: Empty list (no error)
- No location: Uses default coordinates
- No media: Section hidden

## Debug Logging

The controller logs detailed information:
```
📅 Fetching session details with params: {teamId: ..., sessionId: ...}
📦 Session Details Response: {...}
✅ Parsed 5 attendance records
✅ Parsed 3 media files
```

## Testing

### Test with Sample Data
```dart
// Sample API response for testing
{
  "success": true,
  "data": {
    "_id": "session123",
    "type": "training",
    "date": "2026-01-15",
    "startTime": "6:00 PM",
    "endTime": "7:30 PM",
    "location": "Main Field",
    "notes": "Focus on stamina",
    "latitude": 23.8103,
    "longitude": 90.4125,
    "attendance": [
      {
        "_id": "player1",
        "name": "Salman Bashar",
        "status": "attending"
      },
      {
        "_id": "player2",
        "name": "John Doe",
        "status": "not attending",
        "note": "injured"
      }
    ],
    "media": [
      "https://picsum.photos/200/300",
      "https://picsum.photos/200/301"
    ]
  }
}
```

## Future Enhancements

1. **Tap to View Full Image**: Add photo viewer on media tap
2. **Update Attendance**: Allow coaches to update attendance status
3. **Add Notes**: Allow adding notes to attendance
4. **Share Location**: Add button to open in maps app
5. **Download Media**: Allow downloading photos
6. **Upload Media**: Add ability to upload new photos
7. **Real-time Updates**: WebSocket for live attendance updates

## Notes

- All parsing is flexible and handles missing/null data gracefully
- Initials are auto-generated from names
- Status parsing is case-insensitive and flexible
- Location defaults to San Francisco if not provided
- Media section is hidden if no photos available
- Uses `cached_network_image` for efficient image loading
