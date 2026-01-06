# Match Session Implementation Guide

## ✅ What Was Updated

### 1. **Session Form Controller** (`lib/app/modules/session_form/controllers/session_form_controller.dart`)

#### New Field Added:
```dart
final opponentTeamController = TextEditingController();
```

#### New Method: `createMatchSession()`
- Handles POST request to `/matchSession/` endpoint
- Required fields:
  - `teamId` - from secure storage
  - `dateTime` - ISO 8601 format
  - `location` - JSON object `{"lat": 10, "lng": 11}`
  - `locationName` - user input
  - `opponentTeamName` - from opponent team field
  - `competition` - mapped from dropdown (league, challengeGame, championship, cup)
  - `note` - optional notes
  - `files` - optional media attachment

#### Updated: `submitTrainingSession()`
- Now routes to `createMatchSession()` when `selectedSessionType.value == 'Match'`
- Maintains loading state and error handling

#### New Helper: `_mapCompetitionValue()`
- Converts UI values to API format:
  - "League" → "league"
  - "Challenge game" → "challengeGame"
  - "Championship" → "championship"
  - "Cup" → "cup"

#### Updated: `onClose()`
- Added disposal for `opponentTeamController`

---

### 2. **Match Section Widget** (`lib/app/modules/session_form/views/widgets/match_section.dart`)

#### Updated to use controller's opponent field:
```dart
Utils.customTextFieldWithLabel(
  controller: controller.opponentTeamController,  // ← Now uses controller field
  context: context,
  title: 'Opponent',
  hintText: 'Enter opponent team name'
)
```

---

## 🔄 How It Works

### Flow Diagram:
```
User selects "Match" from session type dropdown
            ↓
Session form displays Match-specific fields:
  - Opponent team name
  - Competition dropdown (League, Challenge game, etc.)
  - Date/Time picker
  - Location name
  - Optional notes & media
            ↓
User fills form and clicks "Create" or "Submit"
            ↓
submitTrainingSession() is called
            ↓
Detects selectedSessionType == 'Match'
            ↓
Calls createMatchSession()
            ↓
Validates required fields:
  - teamId ✓
  - dateTime ✓
  - opponentTeamName ✓
            ↓
Maps competition value to API format
            ↓
Builds FormData with all fields
            ↓
POSTs to /matchSession/ endpoint
            ↓
Handles response:
  - Success: Shows snackbar & navigates back
  - Error: Shows error message
```

---

## 📋 API Request Format

```dart
POST /api/v1/matchSession

Headers:
- Authorization: Bearer {token}

FormData:
{
  teamId: "oejXFJUmYqHk4jFgk0Pr",
  dateTime: "2025-10-08T15:00:00Z",
  location: "{\"lat\": 10, \"lng\": 11}",
  locationName: "Stadium A",
  opponentTeamName: "Real Madrid",
  competition: "challengeGame",
  note: "Important league match",
  files: [optional media file]
}
```

---

## 🎯 Session Type Routing

The `submitTrainingSession()` method now intelligently routes based on session type:

```dart
if (selectedSessionType.value == 'Match') {
  await createMatchSession();  // ← NEW
  return;
}

if (selectedSessionType.value == 'GYM' || 
    selectedMember.value == 'Strength & Conditioning coach') {
  await createGymSession();    // ← EXISTING
  return;
}

// Default: Training Session
await _createTrainingSessionLogic();
```

---

## 🛡️ Error Handling

All error scenarios are handled:
- ❌ Missing authentication token
- ❌ Missing team ID
- ❌ Missing date/time selection
- ❌ Empty opponent team name
- ❌ API validation errors
- ❌ Network exceptions

Each error shows a user-friendly SnackBar message.

---

## 🔧 Testing

To test the match session creation:

1. Navigate to Add New Session
2. Select **"Match"** from session type dropdown
3. Enter opponent team name: "Real Madrid"
4. Select date & time
5. Select competition: "Challenge game"
6. Enter location name: "Stadium A"
7. Add optional notes
8. Upload optional media file
9. Click "Create" / "Submit"

Expected behavior:
- Form validates all required fields
- Loading spinner appears
- Request is sent to `/matchSession/` endpoint
- Success message shows and page navigates back
- Match session appears in match list

---

## 📦 Dependencies

All required dependencies already exist:
- ✅ GetX (state management)
- ✅ Dio (HTTP client)
- ✅ flutter_secure_storage (token storage)
- ✅ file_picker (media selection)

---

## 🚀 Next Steps (Optional Enhancements)

1. **Add live match tracking**
   - Real-time score updates
   - Player substitutions
   - Match event logging

2. **Add match statistics**
   - Player performance metrics
   - Team statistics
   - Match summary

3. **Add match gallery**
   - Multiple media uploads
   - Match highlights

4. **Add match notifications**
   - Match start reminder
   - Match result notifications

---

## 📝 Notes

- The location is hardcoded as `{"lat": 10, "lng": 11}` (update this to use real GPS if needed)
- Competition values are mapped to snake_case for API consistency
- Media files are optional
- All timestamps use UTC ISO 8601 format
