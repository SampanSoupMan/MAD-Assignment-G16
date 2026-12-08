# Bluewell — Figma-to-Flutter screen map

Reference: `Untitled.pdf` (22 pages). The Flutter UI recreates the reference with reusable widgets, not full-screen screenshots. `Untitled.fig` and the live Figma link remain unchanged. Exact layer dimensions, fonts, colours and prototype edges were not retrieved from the live file (editor access was denied); colours, typography and interactions are adaptations of the exported frames. The reference measures approximately 390 × 844 design points for full screens. Scrollable layouts are designed to fit narrow Android screens, but runtime adaptation is unverified.

| PDF page | Figma frame | Dart screen or dialog | Demo interaction |
|---:|---|---|---|
| 1 | Today | TodayScreen | Date strip, activity, snapshot links, reminder, nearby, sync |
| 2 | Hydration | WaterScreen | Quick add, custom amount, goal edit, log |
| 3 | Meal journal | MealsScreen | Intake, meal list, meal detail, add meal |
| 4 | Progress | ProgressScreen | Week/month, three metrics, computed averages, custom bar chart |
| 5 | Activity & vitals | ActivityScreen | Sample movement and heart-rate graph, connect/disconnect demo watch |
| 6 | Log a meal | LogMealScreen | Validated form, meal type/time, sample-fill, notes, attachment preview |
| 7 | Nearby | NearbyScreen | Sample map, facility filters and tappable markers/list, centre/toggle sample location |
| 8 | Reminders | RemindersScreen | Toggles, quiet-hour time pickers, scheduled in-app alert preview |
| 9 | Profile | ProfileScreen | Profile details, daily goals, preferences, privacy, connected devices |
| 10 | Log in | AccountScreen | Local validation, password visibility, reset preview |
| 11 | Create your account | AccountScreen (register) | Validate name/email/password and advance |
| 12 | Personal details | PersonalScreen | Optional DOB, age, height, weight, gender, activity, goal, notes; skip |
| 13 | Add a meal photo | LogMealScreen.pickPhoto | Sample attachment-source dialog; no camera or gallery permissions |
| 14 | Time for a water break | TestAlertDialog | Timed in-app preview with dismissal |
| 15 | Meal saved | LogMealScreen.save | Demo confirmation; returns to origin page |
| 16 | Reset your password | infoDialog | Clearly marked demo reset; no email sent |
| 17 | Scheduling test alert… | TestAlertDialog | In-app scheduling preview, cancel or await transition |
| 18 | Welcome back | WelcomeScreen | Profile or Continue to Today |
| 19 | Gender preference | GenderScreen | Preference selection, conditional cycle UI |
| 20 | Cycle tracking | CycleScreen | Sample calendar, logged/estimated ranges |
| 21 | Log period | LogPeriodScreen | Sample start-date, flow and symptom selection |
| 22 | Sync & offline | SyncScreen | Simulated connectivity/queue, refresh, meal form, logout |

Added interface details (not separate Figma frames): goal editors, health-detail edit dialog, connected-device dialog, meal-detail dialog, privacy explanation, and logout confirmation. These complete visible actions for demo usability; group approval is needed for their final appearance. Historical date-strip selections outside the reference day display an unavailable-data message instead of inventing a daily record. A demo footer clarifies the sample data. Real device bars are used; no iOS status bar is drawn into the application.
