# Bluewell — Front-end handover to Sam and John (backend & user data)

CSS3344 Mobile Application Development · Group 16

## Read this first

This is the group's **front-end source**, based on the supplied 22-page Bluewell design. The six assignment features have corresponding UI surfaces and demo flows. They are **not six completed production features**. The source has not been compiled or run here; first follow `README.md`, run the provided tests, and confirm the Android layouts. No repository changes have been pushed.

The central integration point is `lib/model/wellness_view_model.dart`. Screens use `WellnessViewModel`, `WaterEntry`, `MealEntry`, `HealthProfile`, `NearbyPlace`, and `TrendMetric`. The UI currently observes `ChangeNotifier` through `AnimatedBuilder`. Keep the visual widgets separate from I/O. Introduce repositories/services under `lib/data/`, and call those from the ViewModel. Convert synchronous demo actions to async commands as appropriate; add typed loading, success, empty, offline and failure states. Do not make HTTP calls directly in widgets. Actual API contracts and database design must be agreed with the group; the suggested paths below are **proposals, not existing endpoints**.

## Six compulsory features

| Assignment feature | Current demo | Backend/device work and acceptance evidence |
|---|---|---|
| A. Secure authentication | Login, sign-up, password visibility, optional profile form, welcome/logout. `demoSignIn`, `startRegistration`, `finishRegistration`, `logout` | Implement registration/login/reset API, secure credential/token storage, expiration/refresh/revocation, per-user authorization, logout cleanup. Change auth screen submit handlers to pass credentials only to the secure auth service; never retain plaintext passwords in the ViewModel. Prove valid/invalid login, token expiry and logout. |
| B. MVVM/BLoC reactive dashboard | `WellnessViewModel`, Today, water and meal updates, computed chart averages | Replace demo fixture with REST snapshot and historical series. Keep derived totals consistent with the server; reconcile conflicts. Show loading/empty/error and no-watch states. Prove a saved server entry refreshes dashboard and charts. |
| C. Location-aware feature | Nearby filter UI and illustrative map with fictional facilities | Integrate device GPS permissions and location API/map provider. Handle denied/disabled permission, loading, no results, distance sorting and stale results; keep location access opt-in. Prove genuine position and distance on an Android device. |
| D. Interactive data submission | Validated meal form, optional placeholder attachment, locally added entries | Integrate real camera/gallery selection, preview and removal, storage upload and size/type validation, server persistence, retries, duplicate avoidance. Prove valid/invalid forms, actual camera/gallery image, successful upload and a server record. |
| E. Local offline caching | In-memory queue count and connection toggle; local entries vanish on reset | Implement persistent per-user cache with SQLite or another approved local database, connectivity monitoring, pending outbox, stable client IDs, idempotent server writes, retry/conflict handling and secure logout. Prove data remains available after restart offline, and queued writes survive reconnect without duplicate entries. |
| F. Asynchronous notifications | Reminder toggles, quiet-hour editing, timed in-app alert preview | Implement real local/push notifications, Android runtime permission, exact scheduling as appropriate, timezone-aware times, cancellation/rescheduling, quiet hours and denied-permission handling. Prove alerts when app is backgrounded/closed and preferences take effect. |

## Proposed API contracts to discuss before integration

| Operation | Example endpoint | Input / expected result |
|---|---|---|
| Account | POST /auth/register, POST /auth/login, POST /auth/refresh, POST /auth/logout, POST /auth/reset | name/email/password or refresh token; authorized user and session token(s) or safe error; do not expose credentials in logs |
| Profile | GET /me, PATCH /me | `id`, name, optional DOB, heightCm, weightKg, activityLevel, wellnessGoal, genderPreference, optional healthNotes; age derived from DOB |
| Dashboard | GET /dashboard?date=YYYY-MM-DD | date, steps, stepGoal, distanceKm, optional heartRateBpm, waterMl/waterGoalMl, calories/calorieGoalKcal, updatedAt, connection state |
| Water log | GET /water?date=..., POST /water | user-scoped ID, clientEntryId, amountMl integer, loggedAt ISO timestamp |
| Meal log | GET /meals?date=..., POST /meals | clientEntryId, mealName, type, caloriesKcal integer, loggedAt, notes, optional photoId; saved record ID and status |
| Photo | POST /meal-photos | authenticated multipart image or approved signed upload; return opaque photoId, not a public URL containing personal details |
| Goals | PATCH /goals | waterGoalMl, calorieGoalKcal, stepGoal; server validation and returned values |
| Trends | GET /trends?metric=...&from=...&to=... | dated buckets, unit, sample count, goal, missing data indicator; don't use 0 for unknown |
| Nearby | GET /places?lat=...&lng=...&category=... | actual id/name/category/coordinates/distance/opening hours from legitimate source; permission first |
| Reminders | GET /reminders, PATCH /reminders | type, enabled, local time/interval, timezone, quiet hours; local scheduler must reflect settings |
| Devices | GET /devices or local health-data service | consented integration status and timestamp; device readings absent if no compatible device |
| Cycle (optional) | GET /cycle, POST /cycle/entries | explicit consent, period start/end, optional symptoms/flow; restricted record, no public profile field; separate opt-in recommended |

These paths are intentionally not implemented in this front-end. Server-side validation, user-specific access controls, HTTPS, secure token management, permission prompts and error handling are mandatory before real data is accepted. Use ISO 8601 timestamps with timezone/UTC and agree on day boundaries. Current demo dates and times are display strings tied to December 3, 2026. Replace them with typed timestamps/current date before production. Add real identifiers and serialization/DTOs to models.

## Feature-specific notes

- `addWater`, `setGoals`, `addMeal`, `updateProfile`, `toggleReminder`, `setQuietHours`, and `logPeriod` update shared state and count simulated offline mutations. Actual sync must track individual entries and only mark them sent after server acknowledgement. The count clearing today is explicitly a simulation, not a persistent queue.
- `series` generates fictional historical values; replace them with actual API buckets, derive averages from available measurements and don't imply a current measurement when no device is connected. `steps`, `heartRate`, `distanceKm`, `samplePlaces` and the activity line chart are mock fixtures.
- `demoSignIn` accepts locally validated inputs only; there is no password, email, token, or actual account storage. `finishRegistration` retains the sample profile's demo baseline with optional user-entered demo details. Actual registration must create a user-specific empty state.
- Photo selection currently stores a source label, not bytes. Integrate platform picker and a real attachment object, URI/bytes/MIME type, removal and upload status. Do not request broad gallery access without a need.
- Reminder test dialog is a timed `Timer` preview, not OS scheduling. Quiet hours are display strings until backend/device implementation.
- The cycle UI follows the existing gender-visibility design. For production, consider an independent explicit opt-in regardless of gender, because it is sensitive and not all users who menstruate identify as women. The sample 28-day estimate is not medical advice or contraception. Make consent, deletion and data protection clear; never expose cycle data in admin lists without a justified role and explicit access policy.
- The reference proposes health sensors and personalized calorie calculations. Do not label sample numbers as actual readings or calculate clinical recommendations from unverified formulas. Confirm hardware, source permissions and validated calculation approach before expanding scope.
- Implement secure privacy controls, consent, data deletion/export and session cleanup. Never put actual health data in the public GitHub repository, fixtures, screenshots or logs.

## Web Admin Panel (separate compulsory deliverable)

The assignment requires a web admin backend and public GitHub source for both Flutter and Web Admin. This mobile-only source does not implement the admin panel. Confirm owner, technology stack, role-based access, minimal visibility of health data, backend schema and endpoints before coding. Keep the web admin source in an agreed separate folder, not mixed into Flutter UI files. Do not grant admins unrestricted access to sensitive records by default.

## Before merging

1. Generate the native Flutter project and run `flutter analyze` and `flutter test` using the included tests. Resolve errors and validate the 17 screens and five dialog designs on at least two Android screen sizes. See `VERIFICATION.md`.
2. Agree on API schema, auth, roles and database before integration. Use test credentials and fictional data only. Implement API services and update ViewModel methods, preserving UI layout and navigation.
3. Add integration tests for all six compulsory features (including actual device permissions, offline restart and reconnect, and notifications while app backgrounded).
4. Coordinate with Dillon for the technical report, architecture rationale, screen inventory, screenshots of the actual running app, manual, APK and progress check-ins. Report only tested functionality.
5. Ask the GitHub owner for contributor access. Do not push directly to main without group agreement; use a feature branch and review. At delivery the repository was empty and connected accounts did not have push access.
