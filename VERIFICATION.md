# Verification and next checkpoint

Status: **Source implementation; runtime validation blocked**.

## Evidence from this session

- Reviewed the assignment brief (`MAD Group Assignment 2026.docx`), the team reference (`Reference for MAD.pdf`), and the 22-page design (`Untitled.pdf`). Rendered the full-size frames to inspect their proportions, labels and layout. The uploaded Figma file and live design have not been modified.
- The live Figma connector returned an editor-access error. Exact Figma design tokens and prototype wiring are unverified; the supplied export is the implementation reference.
- GitHub connector confirmed that `SampanSoupMan/MAD-Assignment-G16` is public, has default branch `main`, size 0, and both connected accounts have read but not push permission. Its contents endpoint returned “This repository is empty.” No remote write was attempted.
- The local environment has neither Flutter nor Dart, and DNS access to GitHub and Google's Flutter download host failed. `flutter test` returned `flutter: command not found`. No Flutter analysis, compilation, Android build, emulator screenshot, device test or actual test result can therefore be claimed.
- Authored ten ViewModel tests and two widget tests covering validation, hydration, meal totals, offline simulation, goals, preferences, cycle dates, logout, navigation, and a narrow-screen smoke check. These are **unexecuted**.
- Source checks are limited to local import resolution, bracket/lexical checks, YAML parsing, source-to-screen mapping, and shell syntax. They do not establish Dart type correctness or UI behaviour. See `SOURCE_CHECKS.txt` in the source archive for the results.

## Local acceptance checklist (required before submission)

| Check | Expected outcome | Status |
|---|---|---|
| Generate Android wrapper with `setup.ps1` or `setup.sh` | Native project created without overwriting existing project | Not run |
| `flutter pub get` | Dependencies resolve | Not run |
| `dart format lib test` | Source formatting succeeds | Not run |
| `flutter analyze` | No analysis errors; review warnings | Not run |
| `flutter test` | All included tests pass | Not run |
| Android run at approximately 390 × 844 logical pixels | All main screens display; compare to PDF | Not run |
| Android run at 320 × 700 logical pixels; also test larger device and text scaling | No overflow/clipping; scroll and labels usable | Not run |
| Login, registration, optional personal fields, skip, logout | Navigation and validation work; no real data transmitted | Not run |
| Hydration quick/custom add, goal editing | Shared totals update; invalid input rejected | Not run |
| Meal form, invalid input, sample fill, photo-source popup, save | Correct totals and confirmation; attachment is explicitly a placeholder | Not run |
| Progress filters | Week/month and all metric filters work; charts and summary values consistent | Not run |
| Nearby filter and markers | Correct sample results; no GPS claim | Not run |
| Reminder toggles, quiet hours, test alert | Settings update; scheduling and alert previews dismiss correctly | Not run |
| Profile edit, device toggle, privacy, gender selection | Values update; cycle section shown/hidden correctly | Not run |
| Cycle calendar and log | Date and sample estimate update; warnings visible | Not run |
| Offline → save water/meal → reconnect → logout | Simulated pending count and state update; no actual cache claim | Not run |
| Android Back and all five tabs | Secondary screens return to correct origin; no dead ends | Not run |
| TalkBack, keyboard/focus, touch targets, high text scaling | Controls understandable; dialog content scrollable; no obscured input | Not run |
| APK generation and installation | Installable demo APK after checks pass | Not run |

Next action: install/configure Flutter on the student's computer, run the setup script, and capture the exact `flutter analyze` and `flutter test` results. Correct any failures and then compare actual Android screenshots with `Untitled.pdf`. Only then call the front-end runnable/verified. Actual backend integration and admin panel remain separate work.
