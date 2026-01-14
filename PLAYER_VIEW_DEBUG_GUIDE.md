# 🐛 Player View Debug Guide

## Issue
Player View দেখাচ্ছে না যখন player account দিয়ে login করছি।

## Debug Logs Added

আমি comprehensive debug logging add করেছি যাতে problem identify করতে পারি:

### 1️⃣ Sign In Controller (sign_in_controller.dart)

**Line ~83:** Role save verification
```dart
final savedRoleCheck = await storage.read(key: "role");
debugPrint('💾 Role saved: "$userRole" → Verified: "$savedRoleCheck"');
```

### 2️⃣ TeamManagementDashboard View (team_management_dashboard_view.dart)

**Line ~25-34:** Role check করছে
```dart
debugPrint('═══════════════════════════════════════════════');
debugPrint('🎯 TeamManagementDashboard Build Started');
debugPrint('📋 UserRole from storage: "$userRole"');
debugPrint('📏 UserRole length: ${userRole.length}');
debugPrint('🔍 UserRole bytes: ${userRole.codeUnits}');
debugPrint('✅ Is player? ${userRole == 'player'}');
debugPrint('═══════════════════════════════════════════════');
```

**Line ~38-50:** কোন pages build হচ্ছে
```dart
if (userRole == 'player') {
  debugPrint('🎮 Building PLAYER pages: [PlayerView, Calendar, Profile]');
  pages = [const PlayerView(), CalenderView(), ProfileView()];
} else {
  debugPrint('👨‍💼 Building COACH pages: [Home, Calendar, Team, Analytics, Profile]');
  pages = [HomeView(), ...];
}
debugPrint('📦 Total pages: ${pages.length}');
```

**Line ~58-62:** কোন page render হচ্ছে
```dart
Obx(() {
  final currentIndex = controller.selectedIndex.value;
  debugPrint('🎬 Rendering page at index: $currentIndex (${pages.length} total)');
  debugPrint('📺 Page type: ${pages[currentIndex].runtimeType}');
  return pages[currentIndex];
})
```

### 3️⃣ TeamManagementDashboard Controller (team_management_dashboard_controller.dart)

**Line ~9:** Tab change tracking
```dart
void changeTab(int index) {
  debugPrint('🔄 Tab changed: ${selectedIndex.value} → $index');
  selectedIndex.value = index;
}
```

---

## 🔍 How to Debug

### Step 1: Login করুন player account দিয়ে

Console এ এই logs দেখা যাবে:

```
💾 Role saved: "player" → Verified: "player"
🎯 Navigating to Team Management Dashboard (Role: player)
```

### Step 2: Dashboard load হওয়ার সময়

আপনি দেখবেন:
```
═══════════════════════════════════════════════
🎯 TeamManagementDashboard Build Started
📋 UserRole from storage: "player"
📏 UserRole length: 6
🔍 UserRole bytes: [112, 108, 97, 121, 101, 114]
✅ Is player? true
═══════════════════════════════════════════════
🎮 Building PLAYER pages: [PlayerView, Calendar, Profile]
📦 Total pages: 3
🎬 Rendering page at index: 0 (3 total)
📺 Page type: PlayerView
```

### Step 3: যদি PlayerView দেখা না যায়

Console check করুন:

#### ❌ **Problem 1: Role save হয়নি**
```
💾 Role saved: "player" → Verified: null
```
**Solution:** Sign in করার সময় role property check করুন API response এ।

#### ❌ **Problem 2: Role match করছে না**
```
✅ Is player? false
👨‍💼 Building COACH pages: [Home, Calendar, Team, Analytics, Profile]
```
**Solution:** Role string এ extra whitespace বা casing issue আছে কিনা দেখুন।

#### ❌ **Problem 3: Wrong page rendering**
```
🎬 Rendering page at index: 0 (5 total)
📺 Page type: HomeView
```
**Solution:** Page array ঠিকমতো build হয়নি। Role condition check করুন।

#### ❌ **Problem 4: Wrong tab index**
```
🔄 Tab changed: 0 → 2
🎬 Rendering page at index: 2 (3 total)
📺 Page type: ProfileView
```
**Solution:** Tab index 0 (Home) তে থাকা উচিত, কিন্তু 2 এ গেছে।

---

## ✅ Expected Flow (Player Login)

```
1. Login Success
   └─ 💾 Role saved: "player" → Verified: "player"

2. Navigate to Dashboard  
   └─ 🎯 Navigating to Team Management Dashboard (Role: player)

3. Dashboard Build
   ├─ 📋 UserRole from storage: "player"
   ├─ ✅ Is player? true
   └─ 🎮 Building PLAYER pages: [PlayerView, Calendar, Profile]

4. Render Page
   ├─ 🎬 Rendering page at index: 0 (3 total)
   └─ 📺 Page type: PlayerView

5. Bottom Nav
   └─ 3 tabs: Home | Session | Profile
```

---

## 🎯 Current Implementation

### Sign In Flow:
```dart
Sign In → Save role → Navigate to teamManagementDashboard
```

### Dashboard Logic:
```dart
if (userRole == 'player') {
  // Show PlayerView with 3-tab navigation
  pages = [PlayerView, Calendar, Profile]
} else {
  // Show HomeView with 5-tab navigation  
  pages = [HomeView, Calendar, Team, Analytics, Profile]
}
```

### Navigation Bar:
- **Player:** 🏠 Home | 📅 Session | 👤 Profile
- **Coach:** 🏠 Home | 📅 Session | 👥 Team | 📊 Stats | 👤 Profile

---

## 🛠️ Troubleshooting Checklist

- [ ] Player account দিয়ে login করছি কিনা confirm করুন
- [ ] Console এ "💾 Role saved: "player"" দেখাচ্ছে?
- [ ] Console এ "✅ Is player? true" দেখাচ্ছে?
- [ ] Console এ "🎮 Building PLAYER pages" দেখাচ্ছে?
- [ ] Console এ "📺 Page type: PlayerView" দেখাচ্ছে?
- [ ] Bottom nav bar এ 3টি tabs দেখাচ্ছে?
- [ ] Home tab selected আছে কিনা?

---

## 📱 Test করুন

1. App run করুন
2. Player account দিয়ে sign in করুন
3. Console logs দেখুন
4. যদি PlayerView না দেখায়, logs copy করে share করুন

---

**Created:** 2026-01-13  
**Last Updated:** 2026-01-13
