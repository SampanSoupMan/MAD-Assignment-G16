# Bluewell — Front-end verification checkpoint

CSS3344 Mobile Application Development | Group 16 | 7 December 2026

**Status: Android front-end demo validated for the reported flows; ready for backend integration. Not a production application or final assignment submission.** This checkpoint supersedes the pre-runtime status statements in the original README, BACKEND_HANDOVER and VERIFICATION documents. Their technical scope and remaining acceptance criteria still apply.

## Tested local baseline

- Generated project: `C:\Users\User\Downloads\Bluewell_Frontend\bluewell`.
- Flutter stable 3.47.7 and Dart 3.13.5, as shown in the setup terminal. Android emulator: Pixel 7 (API 37, as shown in Android Studio).
- The initial setup installed dependencies and passed analysis, but two widget tests failed with horizontal RenderFlex overflows (26 pixels in the login/navigation/hydration flow and 96 pixels on Welcome in the narrow-screen smoke test).
- The student applied Layout Fix 01 to `lib/ui/auth.dart`, then formatted that file. Their subsequent terminal screenshot shows `flutter analyze`: no issues found; `flutter test --reporter expanded`: all 12 tests passed.
- A running Android emulator screenshot shows the login screen. Subsequent screenshots show Welcome and Today after demo login. The visible layout is broadly consistent with the supplied Figma export, with approximate typography and icons. This is not a full screen-by-screen visual audit.
- The original ZIP predates the local layout correction. Use the generated, corrected project on the student's computer as the handover source. The exact local file hashes and Git commit have not been independently captured.

## Student-reported manual results

All ten checks below were reported as passed on 7 December 2026. These are student-reported results, not independent execution by the assistant.

| Check | Result |
|---|---|
| Today: View activity and return | Passed |
| Water: add 250 mL and verify dashboard changes from 1.25 L to 1.50 L | Passed |
| Meals: log a sample meal and check calories | Passed |
| Progress: switch Week/Month and metrics | Passed |
| Nearby: switch Parks, Gyms and Clinics | Passed |
| Reminders: toggle and send test alert | Passed |
| Profile: edit personal details and daily goals | Passed |
| Cycle: select Woman and log period | Passed |
| Sync & offline: simulate disconnection and reconnect | Passed |
| Authentication: log out and test registration | Passed |

## Backend handover

Sam and John should use `BACKEND_HANDOVER.md` for the proposed API contracts, device integration and data requirements. The shared integration point is `lib/model/wellness_view_model.dart`; retain the existing UI components and keep network/storage logic out of widgets. The handover does not authorize any proposed API schema or architecture change without group agreement.

The demo does not implement secure authentication or real token handling, persistent database/offline storage, real GPS/map results, camera/gallery uploads, actual OS notification scheduling, device sensor readings or production cycle-data protection. Current records are fictional and in memory. The web admin panel is a separate compulsory deliverable. Use fictional data until these systems are integrated and verified.

Dillon can use this checkpoint and the screenshots as evidence of the front-end contribution, but should not describe the six compulsory features as production-complete.

## Remaining checks and next actions

1. Build a debug APK from the corrected local project (`flutter build apk --debug`) for a shareable demo. Verify installation if the APK will be distributed. A separately built APK has not yet been evidenced.
2. Preserve a copy of the corrected generated source, tests, native Android project and handover documents. Exclude build caches, machine-local SDK settings, credentials and real health data from shared source. The original ZIP is not the tested baseline.
3. Obtain contributor access from the GitHub repository owner if needed. No upload has been confirmed. Coordinate the initial commit/branch with the group rather than overwrite teammates' work.
4. Complete the outstanding visual comparison, accessibility/high text scaling, physical-device and additional screen-size checks proportionate to submission. The narrow-width widget smoke test passed, but does not replace manual multi-device review.
5. After backend changes, freshly analyze, test and exercise real integrated features, including Android permission handling and offline persistence. Produce the final installable APK, technical report and web admin source for submission only after integration checks.
