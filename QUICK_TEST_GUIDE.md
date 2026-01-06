# 🧪 Match Session API - Quick Test Guide

## ✅ Implementation Ready

Your match session API is now fully integrated with all required fields including the `sport` field.

---

## 🚀 Test with Your API

### API Endpoint:
```
POST https://secludedly-centralistic-sina.ngrok-free.dev/api/v1/matchSession
```

### Using Curl (For Quick Testing):
```bash
curl -X POST https://secludedly-centralistic-sina.ngrok-free.dev/api/v1/matchSession \
  -H "Authorization: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiI2OTFkNTQ3NjhiZWQ3ODUwMjU3OTExZmQiLCJlbWFpbCI6ImxhcG9ydGFAYmlrZWxvZy5jb20iLCJyb2xlIjoiYWRtaW4iLCJpYXQiOjE3Njc2OTM5MzksImV4cCI6MTc2ODI5ODczOX0.opvh01_j27Jt6iItGCwQk7M40sqvYK1zUTr4wf7aZ00" \
  -F "teamId=691d54768bed7850257911ff" \
  -F "dateTime=2026-02-19T05:24:06.410Z" \
  -F "location={\"lat\": 10, \"lng\": 11}" \
  -F "locationName=Test Stadium" \
  -F "opponentTeamName=Real Madrid" \
  -F "competition=challengeGame" \
  -F "note=Test match session" \
  -F "sport=soccer"
```

---

## 📱 Test from Flutter App

### User Flow Test:

**Step 1**: Open "Add New Session"
```
Navigate → Home Screen → Add New Session
```

**Step 2**: Select "Match"
```
Session Type Dropdown → Select "Match"
→ Form shows match-specific fields
```

**Step 3**: Fill Form Fields
```
✓ Opponent Team: "Real Madrid"
✓ Competition: "Challenge game"
✓ Date: 2026-02-19
✓ Time: 05:24
✓ Location: "Test Stadium"
✓ Notes: "Test match session"
✓ Media: (optional - skip for first test)
```

**Step 4**: Submit
```
Click "Create" / "Submit" button
→ Loading spinner appears
→ API request sent
```

**Step 5**: Verify Response
```
✓ Success: "Match session created successfully!"
✓ Page navigates back
✓ Check logs for match session ID
```

---

## 🔍 What Gets Sent to API

When you submit the form, the app automatically sends:

```json
{
  "teamId": "691d54768bed7850257911ff",           // From login
  "dateTime": "2026-02-19T05:24:06.410Z",         // From form
  "location": "{\"lat\": 10, \"lng\": 11}",       // Hardcoded
  "locationName": "Test Stadium",                  // From form
  "opponentTeamName": "Real Madrid",               // From form
  "competition": "challengeGame",                  // Mapped from dropdown
  "note": "Test match session",                    // From form
  "sport": "soccer"                                // ✓ NEW - HARDCODED
}
```

---

## ✨ Field Mapping

| User Input | API Field | Validation |
|-----------|-----------|-----------|
| Session Type | (routing) | Must be "Match" |
| Opponent Name | opponentTeamName | ✓ Not empty |
| Competition | competition | ✓ Mapped correctly |
| Date & Time | dateTime | ✓ Selected |
| Location | locationName | ✓ Can be optional |
| Notes | note | ✓ Optional |
| Media | files | ✓ Optional |
| Sport | sport | ✓ Auto: 'soccer' |
| TeamID | teamId | ✓ From login |

---

## 📊 Expected API Responses

### Success (200 OK):
```json
{
  "success": true,
  "data": {
    "_id": "507f1f77bcf86cd799439011",
    "teamId": "691d54768bed7850257911ff",
    "opponentTeamName": "Real Madrid",
    "sport": "soccer",
    "dateTime": "2026-02-19T05:24:06.410Z",
    "location": {"lat": 10, "lng": 11},
    "locationName": "Test Stadium",
    "competition": "challengeGame",
    "note": "Test match session",
    "createdAt": "2026-01-06T12:34:56Z"
  }
}
```

### Error (400 Bad Request):
```json
{
  "success": false,
  "message": "Validation error: opponentTeamName is required"
}
```

---

## 🧪 Test Cases

### Test 1: Basic Match Session Creation
```
Input:
- Opponent: "Test Team"
- Competition: "League"
- Date: Today
- Time: 15:00
- Location: "Stadium"

Expected: ✓ Success, session created
```

### Test 2: With Media File
```
Input:
- (All above fields)
- Media: Select a video/photo

Expected: ✓ Success, file uploaded, session created
```

### Test 3: Validation - Empty Opponent
```
Input:
- Opponent: "" (EMPTY)
- (Other fields filled)

Expected: ✗ Error: "Please enter opponent team name"
```

### Test 4: Validation - No Date/Time
```
Input:
- (Don't select date/time)
- (Other fields filled)

Expected: ✗ Error: "Please select a Date & Time"
```

### Test 5: Different Competition Types
```
Test each:
- League → "league"
- Challenge game → "challengeGame"
- Championship → "championship"
- Cup → "cup"

Expected: ✓ Each maps correctly
```

---

## 🔐 Debug Information

### View Console Logs:
The app prints detailed logs with 🚀 markers:

```
🚀 STARTING MATCH SESSION CREATION 🚀
🔑 Token: Found
🔑 TeamID: 691d54768bed7850257911ff
📅 DateTime: 2026-02-19 05:24:06.410000
🏆 Competition: challengeGame
📦 --- REQUEST PAYLOAD ---
   [teamId]: 691d54768bed7850257911ff
   [dateTime]: 2026-02-19T05:24:06.410Z
   [location]: {"lat": 10, "lng": 11}
   [locationName]: Test Stadium
   [opponentTeamName]: Real Madrid
   [competition]: challengeGame
   [note]: Test match session
   [sport]: soccer
📡 Sending POST to /matchSession/
📥 --- API RESPONSE ---
{...response data...}
✅ MATCH SESSION CREATED SUCCESSFULLY
🏁 END OF PROCESS
```

---

## 🛠️ Troubleshooting

### "Missing auth data or team ID"
```
❌ Problem: Token or teamId not found
✓ Solution: 
  - Make sure user is logged in
  - Check secure storage has teamId saved
  - Login again if needed
```

### "Please enter opponent team name"
```
❌ Problem: Opponent field is empty
✓ Solution: 
  - Fill in the opponent team name field
  - Make sure it's not just spaces
```

### "Please select a Date & Time"
```
❌ Problem: Date/Time picker not used
✓ Solution: 
  - Click on Date field
  - Select a date
  - Click on Time field
  - Select a time
```

### "Failed to create match session"
```
❌ Problem: API returned error
✓ Solution: 
  - Check console logs for error message
  - Verify all fields are filled correctly
  - Check API is running
  - Check internet connection
```

### "Network error"
```
❌ Problem: Can't reach API
✓ Solution: 
  - Check internet connection
  - Verify API URL is correct
  - Check ngrok tunnel is still active
  - Restart ngrok tunnel if needed
```

---

## 📋 Checklist Before Deployment

- [ ] Sport field is included in request
- [ ] All form fields are collected
- [ ] Opponent field is required and validated
- [ ] Competition is mapped to API format
- [ ] Date/time is in ISO-8601 format
- [ ] Team ID comes from login
- [ ] Authorization token is included
- [ ] Media upload works (optional)
- [ ] Error messages are shown
- [ ] Success navigation works
- [ ] App doesn't crash on error

---

## 🚀 When Ready to Deploy

1. **Test on Real API**: ✓ (Using ngrok URL)
2. **Test All Validations**: ✓ (Error scenarios)
3. **Test Media Upload**: ✓ (Optional feature)
4. **Get Approval**: ✓ (From team lead)
5. **Deploy to Production**: ✓ (Update API URL)

---

## 📞 Quick Reference

| Issue | Solution |
|-------|----------|
| Sport field not sent | ✓ It's hardcoded as 'soccer' |
| Team ID missing | ✓ Log in again |
| Date picker not working | ✓ Click date field |
| Opponent validation fails | ✓ Fill opponent field |
| API returns error | ✓ Check console logs |
| Media not uploading | ✓ Check file size & type |

---

## ✅ Summary

Your match session implementation is **complete and ready for testing**:

✓ Sport field added  
✓ All required fields included  
✓ Proper validation  
✓ Error handling  
✓ Successful response handling  

**Status**: 🟢 Ready for Testing

---

**Test it out and let me know if you need any adjustments!**
