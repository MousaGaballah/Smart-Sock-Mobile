# Known Issues – Smart Thermal Sock

## Issue 1: Firebase Realtime Database `permission-denied`

**Status:** Known limitation (documented 2026-11-26)

**Description:**
The Flutter app cannot read `/sock/live` because Firebase Realtime Database Rules
restrict access to a single UID (`tAZ2OSssNITsSmaNNW3NioGwDvp1`), which corresponds
to the ESP32 device account, not the app user account.

**Impact:**
- The app shows `LiveMonitorStatus.permissionDenied` after login.
- No live sensor data is displayed.

**Why not fixed in Phase 4:**
- Modifying Rules was out of scope.
- The long-term fix requires a multi-patient session architecture
  (separate device identity from patient identity, use custom claims or
  session-based paths), which is planned for a future phase.

**Current behavior:**
- App handles the error gracefully (no crash).
- `LiveMonitorController` transitions correctly to `permissionDenied`.
- Dashboard will display an appropriate status banner.

**Future fix options (not implemented):**
- Option A: Add patient UID to Rules read permission (manual, not scalable).
- Option B: Allow any authenticated user to read (violates privacy).
- Option C: Multi-session structure with session IDs (requires ESP32 firmware change).
- Option D: Custom claims via Cloud Functions (requires additional setup).