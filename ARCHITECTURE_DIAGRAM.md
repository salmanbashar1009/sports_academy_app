# Match Session Architecture Diagram

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        USER INTERFACE LAYER                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  Session Form View                                               │
│  ├─ Common Input Section (Date, Time, Location)                │
│  └─ Conditional Section (based on session type)                │
│     ├─ Training Section                                        │
│     │   ├─ Intensity dropdown                                 │
│     │   └─ Member dropdown                                    │
│     │                                                          │
│     ├─ Match Section (NEW)                ← IMPLEMENTATION    │
│     │   ├─ Opponent team name input                           │
│     │   └─ Competition dropdown                               │
│     │                                                          │
│     └─ Gym Section                                            │
│         ├─ Exercise selection                                 │
│         └─ Player assignment                                  │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                     CONTROLLER LAYER (GetX)                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  SessionFormController                                           │
│  ├─ State Management                                            │
│  │  ├─ selectedSessionType (String)                           │
│  │  ├─ selectedCompetition (String)                           │
│  │  ├─ form (SessionFormModel)                                │
│  │  └─ isLoading (RxBool)                                     │
│  │                                                              │
│  ├─ Controllers (TextEditingController)                        │
│  │  ├─ locationController                                     │
│  │  ├─ notesController                                        │
│  │  └─ opponentTeamController (NEW) ← ADDED                   │
│  │                                                              │
│  ├─ Main Methods                                               │
│  │  ├─ submitTrainingSession()                                │
│  │  │  ├─ Detects session type                               │
│  │  │  └─ Routes to appropriate creation method              │
│  │  │                                                          │
│  │  ├─ createTrainingSession()                               │
│  │  │  └─ POST /trainingSession/                             │
│  │  │                                                          │
│  │  ├─ createGymSession()                                    │
│  │  │  └─ POST /gymSession/                                  │
│  │  │                                                          │
│  │  └─ createMatchSession() (NEW) ← KEY METHOD                │
│  │     ├─ Validates required fields                          │
│  │     ├─ Builds FormData                                    │
│  │     └─ POST /matchSession/                                │
│  │                                                              │
│  └─ Helper Methods                                             │
│     ├─ pickDateTime()                                         │
│     ├─ pickFiles()                                            │
│     └─ _mapCompetitionValue() (NEW) ← HELPER                  │
│        └─ Converts "League" → "league"                        │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                       API SERVICE LAYER                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ApiService                                                      │
│  ├─ createTrainingSession()  (Generic method)                  │
│  │  ├─ Builds headers with token                              │
│  │  ├─ Sends FormData as multipart                           │
│  │  └─ Returns response                                       │
│  │                                                              │
│  └─ Dio HTTP Client                                            │
│     └─ Handles all HTTP operations                            │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    BACKEND API ENDPOINTS                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  POST /api/v1/matchSession (NEW)                                │
│  ├─ Required Fields:                                           │
│  │  ├─ teamId (String)                                        │
│  │  ├─ dateTime (ISO-8601)                                    │
│  │  ├─ location (JSON: {lat, lng})                            │
│  │  ├─ locationName (String)                                  │
│  │  ├─ opponentTeamName (String) ← NEW FIELD                 │
│  │  └─ competition (String: league|challengeGame|etc)         │
│  │                                                              │
│  ├─ Optional Fields:                                           │
│  │  ├─ note (String)                                          │
│  │  └─ files (MultipartFile)                                  │
│  │                                                              │
│  └─ Response:                                                   │
│     ├─ 200 OK: {success: true, data: {...}}                  │
│     └─ Error: {success: false, message: "..."}               │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Request Flow Diagram

```
User Interface
     │
     ↓
[User selects "Match" from dropdown]
     │
     ↓
MatchSection widget displays:
  • Opponent team input (controller.opponentTeamController)
  • Competition dropdown (controller.selectedCompetition)
     │
     ↓
[User fills all required fields and clicks "Create"]
     │
     ↓
submitTrainingSession() is called
     │
     ├─→ Check: selectedSessionType == 'Match' ?
     │
     ↓
[YES] → createMatchSession() is called
     │
     ├─→ Retrieve secure storage data:
     │   • token (accessToken)
     │   • teamId
     │
     ├─→ Validate:
     │   ✓ token != null
     │   ✓ teamId != null
     │   ✓ dateTime != null
     │   ✓ opponentTeamName.isNotEmpty
     │
     ├─→ Map competition value:
     │   "League" → "league"
     │   "Challenge game" → "challengeGame"
     │   etc.
     │
     ├─→ Build FormData:
     │   • teamId
     │   • dateTime (ISO-8601)
     │   • location (hardcoded: {lat:10, lng:11})
     │   • locationName
     │   • opponentTeamName ← NEW
     │   • competition
     │   • note (optional)
     │   • files (optional media)
     │
     ├─→ API Call:
     │   POST /api/v1/matchSession
     │   Headers: {Authorization: Bearer {token}}
     │   Body: FormData
     │
     ├─→ Response Handler:
     │   ├─ if (success == true) {
     │   │    Show success message
     │   │    Navigate back
     │   │  }
     │   │
     │   └─ else {
     │      Show error message
     │      Stay on form (allow retry)
     │    }
```

---

## 📊 Data Flow Diagram

```
                    ┌─────────────────────┐
                    │  Session Form View  │
                    └──────────┬──────────┘
                               │
                    ┌──────────┴──────────┐
                    │                     │
            (Training Type)      (Match Type) ← NEW
                    │                     │
                    ↓                     ↓
          ┌──────────────┐      ┌─────────────────────┐
          │ Training UI  │      │   Match Section UI  │
          │              │      │                     │
          │ • Intensity  │      │ • Opponent Name  ← │
          │ • Member     │      │ • Competition    ← │
          └──────┬───────┘      └────────┬────────────┘
                 │                       │
                 └───────────┬───────────┘
                             │
                    ┌────────▼────────┐
                    │ All Common Form │
                    │                 │
                    │ • Date & Time   │
                    │ • Location      │
                    │ • Notes         │
                    │ • Media         │
                    └────────┬────────┘
                             │
                    ┌────────▼──────────────┐
                    │ SessionFormController │
                    │                       │
                    │ - opponentTeamCtrl ← │
                    │ - locationCtrl       │
                    │ - notesCtrl          │
                    │ - selectedCompeti... │
                    └────────┬──────────────┘
                             │
                    ┌────────▼──────────────┐
                    │ submitTrainingSession │
                    │ (Routes by type)      │
                    └────────┬──────────────┘
                             │
                    ┌────────▼──────────────┐
                    │ createMatchSession    │
                    │                       │
                    │ 1. Validate           │
                    │ 2. Map values         │
                    │ 3. Build FormData     │
                    │ 4. API Call           │
                    │ 5. Handle response    │
                    └────────┬──────────────┘
                             │
                    ┌────────▼──────────────┐
                    │   ApiService.post()   │
                    │                       │
                    │ POST /matchSession/   │
                    └────────┬──────────────┘
                             │
                    ┌────────▼──────────────┐
                    │  Backend API Server   │
                    │                       │
                    │ Create match session  │
                    │ Store in database     │
                    └────────┬──────────────┘
                             │
                    ┌────────▼──────────────┐
                    │  API Response         │
                    │  {success: true}      │
                    └────────┬──────────────┘
                             │
                    ┌────────▼──────────────┐
                    │  UI Feedback          │
                    │  Success message      │
                    │  Navigate back        │
                    └───────────────────────┘
```

---

## 🔐 Security Flow

```
┌─────────────────────────────────────────────────────┐
│          Secure Token Management                    │
├─────────────────────────────────────────────────────┤
│                                                     │
│  FlutterSecureStorage                              │
│  ├─ Read 'accessToken' at request time             │
│  ├─ Include in Authorization header                │
│  └─ Never expose in logs (except "Found"/"Missing")│
│                                                     │
│  Token in Request:                                  │
│  Authorization: Bearer {token}                     │
│                                                     │
│  Validation:                                        │
│  if (token == null) {                              │
│    Show error: "Please login again"               │
│    Don't send request                             │
│  }                                                  │
│                                                     │
└─────────────────────────────────────────────────────┘
```

---

## 🧪 Test Scenarios

```
┌────────────────────────────────────────────────────┐
│        Scenario 1: Successful Creation              │
├────────────────────────────────────────────────────┤
│ Input:                                              │
│  • Session Type: "Match"                            │
│  • Opponent: "Manchester United"                   │
│  • Competition: "League"                            │
│  • Date: 2025-10-15                                 │
│  • Time: 15:00                                      │
│  • Location: "Old Trafford"                        │
│                                                     │
│ Flow:                                               │
│  ✓ All validations pass                            │
│  ✓ API returns 200 OK                              │
│  ✓ Success message shown                           │
│  ✓ Navigate back to home                           │
│  ✓ Match session appears in list                   │
└────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────┐
│     Scenario 2: Validation Failure                  │
├────────────────────────────────────────────────────┤
│ Input:                                              │
│  • Opponent: "" (EMPTY)                             │
│  • Other fields: Filled                             │
│                                                     │
│ Flow:                                               │
│  ✗ Validation fails                                │
│  ✗ Error shown: "Please enter opponent team"       │
│  ✗ Request NOT sent                                │
│  ✓ User corrects and retries                       │
└────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────┐
│        Scenario 3: Network Error                    │
├────────────────────────────────────────────────────┤
│ Input:                                              │
│  • All fields valid                                 │
│  • Network unavailable                              │
│                                                     │
│ Flow:                                               │
│  ✓ Validation passes                               │
│  ✗ Network error during API call                   │
│  ✗ Exception caught in createMatchSession()        │
│  ✗ Error message shown                             │
│  ✓ User can retry                                  │
└────────────────────────────────────────────────────┘
```

---

## 📈 Component Hierarchy

```
MyApp
  └─ ScreenUtilInit
      └─ GetMaterialApp
          └─ Routes
              └─ Routes.sessionForm
                  └─ SessionFormView
                      └─ SessionFormController (Get.put)
                          │
                          └─ Build conditional UI:
                              ├─ CommonInputSection (shared)
                              │
                              ├─ Match Type:
                              │  └─ MatchSection
                              │      ├─ opponent input ← opponentTeamController
                              │      └─ competition dropdown ← selectedCompetition
                              │
                              ├─ Training Type:
                              │  └─ TrainingRecoverySection
                              │
                              └─ GYM Type:
                                 └─ GymSection
```

---

## 💾 Data Models

```
Session Form Input:
├─ Session Type: 'Match' ← Determines route
├─ Opponent Team: 'Real Madrid' ← opponentTeamController
├─ Competition: 'challengeGame' ← mapped from dropdown
├─ DateTime: 2025-10-15T15:00:00Z
├─ Location: {lat: 10, lng: 11}
├─ LocationName: 'Stadium A'
├─ Note: 'Important match'
└─ Files: [media_file] (optional)
     │
     ↓
FormData (for multipart upload):
├─ teamId: String
├─ dateTime: ISO-8601
├─ location: JSON string
├─ locationName: String
├─ opponentTeamName: String ← NEW KEY
├─ competition: String
├─ note: String
└─ files: MultipartFile[]
     │
     ↓
API Response:
├─ success: boolean
├─ message: String (on error)
├─ data: Object (on success)
└─ errors: Object[] (validation errors)
```

---

## 🎯 Summary

The match session implementation follows a clean, modular architecture:

```
View Layer
    ↓
Controller Layer (Validation & Routing)
    ↓
API Service Layer (HTTP)
    ↓
Backend API
    ↓
Success/Error Response
    ↓
UI Feedback to User
```

Each layer is independent and testable, making the codebase maintainable and scalable.
