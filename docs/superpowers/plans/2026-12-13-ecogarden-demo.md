# EcoGarden Day-in-the-Life Demo Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Flutter Web app, deployed on Vercel from GitHub, that lets judges click through one scripted day of a Feng Chia student using EcoGarden: AI route comparison, bus ride verification, walking detection, own-container and own-tumbler photo checks, then the garden, missions, streak and weekly leaderboard.

**Architecture:** Flutter Web front end with a phone-frame UI and a Demo Control Panel that drives a scripted clock. Pure-Dart domain logic (carbon, points, missions, garden) behind a repository interface with in-memory and Firestore implementations. AI calls go through an `AiService` interface with a Gemini (Firebase AI Logic) implementation and an offline implementation that returns scripted results. Server-side checks (bus matching, walking classifier, duplicate-photo hash) are Python Vercel Functions under `/api`, built on pure functions in `api/_lib` so pytest can test them.

**Tech Stack:** Flutter 3.x stable (web), Dart 3, flutter_riverpod, go_router, firebase_core, firebase_auth, cloud_firestore, firebase_ai, camera, flutter_map + latlong2 (OpenStreetMap tiles), google_fonts, http. Python 3.12 Vercel Functions with Pillow and imagehash. scikit-learn + m2cgen for offline model training only. GitHub Actions for CI. Vercel Hobby for hosting.

**Spec:** `docs/SPEC.md`

## Global Constraints

- Free services only: Firebase Spark plan, Gemini Developer API free tier via Firebase AI Logic, Vercel Hobby, GitHub Free, OpenStreetMap tiles. Never add Cloud Functions, Cloud Storage, Google Maps Routes API or anything that needs a billing account.
- Every user-facing string is Traditional Chinese (zh-TW). Code, comments and commit messages are English.
- Demo data that is not real must show the label `示意` on screen.
- The camera screen has a shutter button only. No gallery or upload button anywhere in the app. Sample photos enter only through the Demo Control Panel.
- Photos are never stored: not in Firestore, not on Vercel. Verify, then discard.
- The whole scripted day must run with the network off (`AiMode.offline`, in-memory repository, bundled fixtures).
- AI never produces numbers. Carbon, time and points are computed in Dart or Python; Gemini only picks and explains.
- Points: walk 20, bus 40, container 15, tumbler 15, daily cap 200. Confidence: ≥ 0.80 pass, 0.50–0.79 pending, < 0.50 reject.
- Bus match rule: at least 3 consecutive user GPS points each within 50 m of the same bus, comparing points whose timestamps differ by at most 60 s.
- Walking rule: classifier says `walk` AND average speed ≤ 7 km/h.
- Design tokens come from `docs/DESIGN.md`; layouts follow `design/reference/`.
- Emission factors live only in `assets/data/emission_factors.json`, each with `source` and `version` fields.

## Review Focus

1. Gemini quota exhausted, slow (> 8 s) or offline mid-demo → the step must fall back to `OfflineAiService` automatically and show a small `離線模式` chip, never a spinner forever. Test in Task 12.
2. The same photo submitted twice in one day → second attempt rejected with `重複的照片`. Test in Task 11 and Task 14.
3. Judges pressing 下一步 twice quickly or jumping back with 重新開始一天 → state resets cleanly, no duplicate points. Test in Task 16.
4. Firebase not configured (no `firebase_options.dart` values) → app starts with in-memory repository and local demo account. Test in Task 5.
5. Narrow phone screen (360 px wide) → panel becomes a bottom sheet and the phone frame fills the width. Test in Task 2.

---

## File Structure

```
lib/
  main.dart                      app entry, Firebase init with fallback
  app.dart                       MaterialApp.router, theme, ProviderScope wiring
  theme/tokens.dart              colors, radii, spacing, text styles (DESIGN.md)
  theme/app_theme.dart           ThemeData built from tokens
  widgets/phone_frame.dart       phone-shaped container + status bar "9:41"
  widgets/demo_layout.dart       phone frame + side panel / bottom sheet
  widgets/eco_card.dart, eco_button.dart, points_chip.dart, demo_label.dart
  domain/models.dart             enums and value classes
  domain/carbon.dart             EmissionFactors, CarbonCalculator
  domain/points.dart             PointsRules
  domain/missions.dart           MissionTracker, StreakTracker, Achievements
  domain/garden.dart             GardenState, ShopItem, buy/balance/land rules
  domain/leaderboard.dart        weekly ranking
  scenario/scenario.dart         ScenarioStep, Scenario (loaded from JSON)
  scenario/demo_clock.dart       simulated clock
  scenario/scenario_controller.dart  Riverpod notifier that runs the day
  data/eco_repository.dart       abstract repository
  data/memory_repository.dart    in-memory implementation
  data/firestore_repository.dart Firestore implementation
  data/auth_service.dart         anonymous / Google sign-in with local fallback
  ai/ai_service.dart             AiService interface + result types
  ai/gemini_ai_service.dart      Firebase AI Logic implementation
  ai/offline_ai_service.dart     scripted results
  ai/resilient_ai_service.dart   timeout + fallback wrapper
  services/api_client.dart       calls /api/* with offline fallbacks
  services/route_planner.dart    builds RouteOption list from fixtures
  features/onboarding/  home/  garden/  route/  camera/  bus_trip/  walk/
  features/shell/  shop/  friends/  missions/  leaderboard/  summary/  demo_panel/
assets/
  data/emission_factors.json  scenario_day.json  route_options.json
  data/stops.json  bus_positions.json  gps_bus_trip.json  gps_walk.json
  data/leaderboard_seed.json  friends_seed.json  shop_items.json  offline_ai.json
  photos/  garden/  fonts/ (none: google_fonts)
api/
  match_bus.py  classify_trip.py  photo_hash.py
  _lib/geo.py  _lib/bus_match.py  _lib/walk_features.py  _lib/walk_model.py  _lib/phash_store.py
ml/
  gen_synthetic_trips.py  train_walk_rf.py  requirements-dev.txt
test/  (Dart)        api_tests/  (pytest)
tools/gen_fixtures.py
requirements.txt (Python deps for Vercel Functions, repo root)
.github/workflows/ci.yml   vercel.json   .gitignore   .env.example
```

---

### Task 1: Flutter Web scaffold, CI and first Vercel deploy

**Files:**
- Create: Flutter project in repo root (`flutter create --platforms=web --org tw.edu.fcu.ecogarden --project-name ecogarden .`)
- Modify: `pubspec.yaml`, `lib/main.dart`
- Create: `test/smoke_test.dart`, `.github/workflows/ci.yml` (already provided in kit, verify)
- Keep: `vercel.json`, `.gitignore`, `.env.example` from the kit

**Interfaces:**
- Produces: `class EcoGardenApp extends StatelessWidget` in `lib/app.dart` (home: placeholder `Text('EcoGarden')`).

- [x] **Step 1: Create the project** with the command above. Do not overwrite kit files (`CLAUDE.md`, `README.md`, `docs/`, `design/`, `api/`, `ml/`, `assets/photos/`, `vercel.json`, `.gitignore`).
- [x] **Step 2: Add dependencies** to `pubspec.yaml`: flutter_riverpod, go_router, firebase_core, firebase_auth, cloud_firestore, firebase_ai, camera, flutter_map, latlong2, google_fonts, http, collection, intl. Dev: flutter_lints, mocktail. Register `assets/data/`, `assets/photos/`, `assets/garden/`. Run `flutter pub get`.
- [x] **Step 3: Write the failing smoke test** `test/smoke_test.dart`: pump `EcoGardenApp`, expect `find.text('EcoGarden')` one widget.
- [x] **Step 4: Run** `flutter test test/smoke_test.dart` → FAIL (EcoGardenApp undefined).
- [x] **Step 5: Implement** `lib/app.dart` and `lib/main.dart` (runApp inside ProviderScope).
- [x] **Step 6: Run** `flutter test` → PASS. Run `flutter build web --release` → `build/web/index.html` exists.
- [x] **Step 7: Commit** `chore: scaffold flutter web app`. Push to GitHub. In Vercel, import the repo (settings come from `vercel.json`). Confirm the preview URL shows "EcoGarden" and the CI workflow is green.

### Task 2: Design system and demo layout

**Files:**
- Create: `lib/theme/tokens.dart`, `lib/theme/app_theme.dart`, `lib/widgets/phone_frame.dart`, `lib/widgets/demo_layout.dart`, `lib/widgets/eco_card.dart`, `lib/widgets/eco_button.dart`, `lib/widgets/points_chip.dart`, `lib/widgets/demo_label.dart`
- Test: `test/widgets/demo_layout_test.dart`

**Interfaces:**
- Produces: `abstract final class EcoColors` (constants named exactly as in `docs/DESIGN.md`), `EcoRadii`, `EcoSpacing`; `ThemeData buildEcoTheme()`; `PhoneFrame({required Widget child})`; `DemoLayout({required Widget phone, required Widget panel})` which shows side-by-side when width ≥ 900 px, else phone full-width plus a draggable bottom sheet holding `panel`; `EcoCard({required Widget child, VoidCallback? onTap})`; `EcoButton.primary(label, onPressed)` and `EcoButton.secondary(...)`; `PointsChip(int points)` rendering `🍃 3,280` style with thousands separator; `DemoLabel()` rendering `示意`.

- [x] **Step 1: Write failing tests:** at 1280×800, `DemoLayout` finds both `phone` and `panel` side by side (`tester.getTopLeft(panel).dx > tester.getTopLeft(phone).dx`); at 360×740, panel is inside a `DraggableScrollableSheet`; `PointsChip(3280)` shows `3,280`.
- [x] **Step 2: Run** `flutter test test/widgets/demo_layout_test.dart` → FAIL.
- [x] **Step 3: Implement** tokens and widgets. Fonts: Noto Sans TC for all text, Noto Serif for the `EcoGarden` wordmark (google_fonts). Status bar shows `9:41` and icons like the reference.
- [x] **Step 4: Run** tests → PASS. Run `flutter run -d chrome`, compare with `design/reference/01_team_ui.jpg` (cream background, sage buttons, white rounded cards, soft shadow).
- [x] **Step 5: Commit** `feat: design tokens and demo layout`.

### Task 3: Domain models and scenario loading

**Files:**
- Create: `lib/domain/models.dart`, `lib/scenario/scenario.dart`, `lib/scenario/demo_clock.dart`, `assets/data/scenario_day.json`, `tools/gen_fixtures.py`, `assets/data/route_options.json`, `assets/data/stops.json`, `assets/data/bus_positions.json`, `assets/data/gps_bus_trip.json`, `assets/data/gps_walk.json`
- Test: `test/scenario/scenario_test.dart`

**Interfaces:**
- Produces:
  - `enum TransportMode { walk, bus, youbike, scooter, car }`
  - `enum ActionKind { walk, bus, container, tumbler }`
  - `enum Verdict { pass, pending, reject }`
  - `class GeoPoint { final double lat, lng; final DateTime t; }`
  - `class ActionRecord { final String id; final ActionKind kind; final DateTime at; final Verdict verdict; final double confidence; final int points; final double? kgCo2eSaved; final String reason; }`
  - `enum StepId { onboarding, routePlan, busStop, busRide, walkToClass, lunchContainer, drinkTumbler, eveningGarden, summary }`
  - `class ScenarioStep { final StepId id; final String timeLabel; final String place; final String title; final String description; final List<String> samplePhotos; }`
  - `class Scenario { final List<ScenarioStep> steps; static Future<Scenario> load(AssetBundle bundle); }`
  - `class DemoClock { DateTime now; void jumpTo(String hhmm); }` with base date `2026-12-17` (Thursday).

- [x] **Step 1: Generate fixtures** with `python3 tools/gen_fixtures.py` (see kit file). It writes the five JSON fixtures from the waypoints in the script: dorm `24.1588, 120.6612` (示意), bus stop near dorm `24.1597, 120.6601` named `西屯宿舍站（示意）`, Feng Chia University stop `24.1789, 120.6474` named `逢甲大學站`, 資電館 `24.1797, 120.6463`. Bus `25路（示意）` vehicle `DEMO-25-01` runs 08:20–08:34 with a position every 20 s; the user's GPS trace on the bus follows it with ≤ 20 m noise; a second bus `DEMO-35-02` runs a parallel road 300–600 m away as a distractor. Walk trace 08:34–08:42, about 450 m at 3.4–4.6 km/h.
- [x] **Step 2: Write `scenario_day.json`** with the 9 steps in `StepId` order, copying times, places and titles from SPEC §2. `samplePhotos` per step: busStop → `stop_sign_dorm.jpg` (team photo), `stop_sign_fcu.jpg` (wrong stop, should reject); lunchContainer → `container_reusable.jpg`, `container_disposable.jpg`; drinkTumbler → `tumbler.jpg`, `container_reusable.jpg` (duplicate test).
- [x] **Step 3: Write failing tests:** `Scenario.load` returns 9 steps, first `onboarding` with `timeLabel == '07:50'`, last `summary` with `'21:00'`; `DemoClock()..jumpTo('08:20')` gives `DateTime(2026,12,17,8,20)`.
- [x] **Step 4: Run** `flutter test test/scenario` → FAIL. **Step 5: Implement.** **Step 6: Run** → PASS.
- [x] **Step 7: Commit** `feat: scenario model and fixtures`.

### Task 4: Carbon and points engine

**Files:**
- Create: `lib/domain/carbon.dart`, `lib/domain/points.dart`, `assets/data/emission_factors.json`
- Test: `test/domain/carbon_test.dart`, `test/domain/points_test.dart`

**Interfaces:**
- Consumes: `TransportMode`, `ActionKind`, `Verdict`, `ActionRecord` (Task 3).
- Produces:
  - `class EmissionFactors { final Map<TransportMode, double> kgPerKm; final String source; final String version; static Future<EmissionFactors> load(AssetBundle b); }`
  - `class CarbonCalculator { const CarbonCalculator(EmissionFactors f); double savedKg({required TransportMode baseline, required TransportMode actual, required double km}); double tripKg(TransportMode mode, double km); }` → `savedKg` never negative; rounds to 0.01.
  - `class PointsRules { static const perAction = {walk: 20, bus: 40, container: 15, tumbler: 15}; static const dailyCap = 200; int award({required ActionKind kind, required Verdict verdict, required int pointsAlreadyToday}); }` → pending and reject give 0; result clipped so total ≤ 200.

- [x] **Step 1: Fill `emission_factors.json`** from the Institute of Transportation open data (https://data.gov.tw/dataset/33217 and the scooter dataset 33215): kg CO2e per passenger-km for scooter, bus, car; walk 0; youbike 0. Fields: `{"source": "...", "version": "download date", "kgPerKm": {"scooter": x, "bus": y, "car": z, "walk": 0, "youbike": 0}}`. Ask the human to confirm the numbers before committing.
- [x] **Step 2: Write failing tests** using test-only factors `{scooter: 0.10, bus: 0.04, car: 0.20, walk: 0, youbike: 0}`: `savedKg(baseline: scooter, actual: bus, km: 3.4) == 0.20`; `savedKg(baseline: bus, actual: scooter, km: 2) == 0`; `award(kind: bus, verdict: pass, pointsAlreadyToday: 0) == 40`; `award(kind: container, verdict: pending, …) == 0`; `award(kind: bus, verdict: pass, pointsAlreadyToday: 180) == 20`.
- [x] **Step 3: Run** → FAIL. **Step 4: Implement.** **Step 5: Run** → PASS.
- [x] **Step 6: Commit** `feat: carbon calculator and points rules`.

### Task 5: Repository and sign-in with offline fallback

**Files:**
- Create: `lib/data/eco_repository.dart`, `lib/data/memory_repository.dart`, `lib/data/firestore_repository.dart`, `lib/data/auth_service.dart`, `firestore.rules`
- Modify: `lib/main.dart`
- Test: `test/data/memory_repository_test.dart`, `test/data/auth_fallback_test.dart`

**Interfaces:**
- Consumes: `ActionRecord`, `TransportMode` (Task 3), `GardenState` (Task 7 defines it; for now store as `Map<String, dynamic>` JSON via `toJson/fromJson`).
- Produces:
  - `class UserProfile { final String uid; final String nickname; final TransportMode baseline; final bool consented; final int points; final int streakDays; final bool onLeaderboard; }`
  - `abstract class EcoRepository { Future<UserProfile?> profile(); Future<void> saveProfile(UserProfile p); Future<List<ActionRecord>> actionsOn(DateTime day); Future<void> addAction(ActionRecord r); Future<Map<String,dynamic>?> garden(); Future<void> saveGarden(Map<String,dynamic> g); Future<void> resetDemo(); }`
  - `class AuthService { Future<String> signInDemo(); Future<String?> signInGoogle(); bool get usingFirebase; }`
  - Riverpod: `final repositoryProvider = Provider<EcoRepository>`, `final authServiceProvider`.
- Firestore layout: `users/{uid}` profile, `users/{uid}/actions/{id}`, `users/{uid}/garden/state`. Rules: a user reads and writes only their own documents; `leaderboard/{week}/entries/{uid}` readable by signed-in users, writable only by owner.

- [ ] **Step 1: Write failing tests:** memory repo round-trips a profile and two actions; `resetDemo()` clears actions and garden but keeps nothing else; when `Firebase.initializeApp` throws (simulate with a flag `firebaseAvailable: false`), `repositoryProvider` yields `MemoryRepository` and `signInDemo()` returns a uid starting with `local-`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** In `main.dart`, try `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` inside try/catch; on failure set `firebaseAvailable = false`.
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Human step:** run `flutterfire configure` (Spark project, web app), enable Anonymous and Google sign-in, create Firestore in `asia-east1`, deploy `firestore.rules` with `firebase deploy --only firestore:rules`. Commit `lib/firebase_options.dart` (web config is public by design).
- [ ] **Step 6: Commit** `feat: repository with firestore and offline fallback`.

### Task 6: Onboarding

**Files:**
- Create: `lib/features/onboarding/sign_in_screen.dart`, `baseline_screen.dart`, `privacy_screen.dart`, `lib/router.dart`
- Test: `test/features/onboarding_test.dart`

**Interfaces:**
- Consumes: `AuthService`, `EcoRepository`, `UserProfile` (Task 5).
- Produces: routes `/signin`, `/onboarding/baseline`, `/onboarding/privacy`, `/home`; `final routerProvider = Provider<GoRouter>`.

- [ ] **Step 1: Write failing widget test:** tap `以示範帳號開始` → baseline screen shows four options `機車 汽車 公車 步行`; choose `機車`, tap `下一步` → privacy screen with text containing `定位` and `照片驗證後即刪除`; tap `同意並開始` → `/home`, and the saved profile has `baseline == TransportMode.scooter`, `consented == true`, `nickname == 'Penny'`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement** following `design/reference/03_onboarding_shop.jpg` (left and middle screens), styled with the iOS app's cards, hero gradient and canvas background (see Task 7 note). **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat: onboarding flow`.

### Task 7: Home, garden and shop (iOS look)

> Changed 2026-12-13: the user chose "same look as the groupmate's iOS app, keep the demo". Copy the iOS layout, cards, palette feel and art (`Eco Garden 3.xcodeproj/Eco Garden/4.CaptureView.swift`, git-ignored); keep this plan's verification logic. The 10 × 10 cell grid is replaced by the iOS garden scene.

**Files:**
- Create: `lib/domain/garden.dart`, `assets/data/shop_items.json`, `lib/features/shell/tab_shell.dart`, `lib/features/home/home_screen.dart`, `lib/features/garden/garden_scene.dart`, `lib/features/garden/garden_screen.dart`, `lib/features/shop/shop_screen.dart`, `assets/garden/*.png`
- Test: `test/domain/garden_test.dart`, `test/features/garden_screen_test.dart`

**Interfaces:**
- Produces:
  - `class ShopItem { final String id, name, asset; final int price; final bool isBuilding; final Rect? placement; }` loaded from `shop_items.json`. The 15 iOS decorations with iOS ids and names; **price = iOS price ÷ 10 in points** (fern 12 … treehouse 140). `placement` = the iOS `GardenScene` fractions (center x, center y, width, height of the square map); buildings share center (0.30, 0.31) with their own size.
  - `class GardenState { final Set<String> ownedIds; final String? selectedBuildingId; final int spentPoints; GardenState buy(ShopItem item, {required int lifetimePoints}); GardenState selectBuilding(String id); int balance(int lifetimePoints); static int landCount(int lifetimePoints); Map<String,dynamic> toJson(); factory GardenState.fromJson(...); static const starter; }`. `buy` throws `StateError` when already owned or `balance < price`; buying a building selects it. `landCount = 1 + lifetimePoints ~/ 100`. `UserProfile.points` is lifetime points; balance = points − spentPoints (same as iOS lifetime − spent).
  - `TabShell`: bottom tabs exactly like iOS `MainTabView`: `拍照` (/home), `我的花園` (/garden), `排行` (/ranking), `好友` (/friends), `商店` (/shop); tint forest, bar background canvas.
  - `HomeScreen` (拍照 tab) = iOS `CaptureView` look: hero card `把綠色選擇\n種進你的花園` / `為環保行動拍照，立即獲得綠幣。` / `只使用相機，不會開啟圖庫`; header row with `PointsChip`; `記錄一項行動` with cards `環保杯` `環保餐盒` (2-column) and full-width `搭公車`, `步行`, each showing its points (`+15 綠幣` etc.); then a `今日任務` card and streak (Task 8). No km stepper and no instant award: cards open the verified flows of Tasks 13–15.
  - `GardenScreen` = iOS `GardenView`: square `GardenMap` with owned decorations at their placements, `10 × 10` and `N 塊地` capsules, building-style picker when >1 building owned, metrics `土地 N 塊` / `可用綠幣 N` / `累積減碳 N kg`, `花園收藏` list.
  - `ShopScreen` = iOS `ShopView`: `讓花園更像你的樣子`, balance capsule, 105-px cards with art, `購買` / `已擁有`, alert `綠幣不足`.
- Garden art: the groupmate's 16 PNGs (permission given 2026-12-13), resized to ≤ 1024 px and ~100 KB each, saved as `assets/garden/<id>.png` (`garden_map.png` for the background).

- [ ] **Step 1: Write failing tests:** `GardenState.starter.buy(fern, lifetimePoints: 90)` gives balance 78 and owns `fern`; buying `fern` again throws; buying `treehouse` (140) with 90 throws; buying `cabin` selects it; `landCount(250) == 3`; widget: in 商店 buy `蕨類小叢`, balance capsule drops by 12, and 我的花園 shows the fern sprite.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat: home, garden and shop`.

### Task 8: Missions, streak, achievements, leaderboard, friends

> Changed 2026-12-13: screens use the iOS look. 排行 = iOS `RankingView` (podium for top 3 with 櫻花拱門/噴泉造景 awards, list below, my row highlighted) but **weekly by passed actions** (title `本週排行`, values `N 次`), per SPEC. Achievements go under the list on the 排行 tab. Missions and streak go on the 拍照 tab. New 好友 tab = iOS `FriendsView` with seeded friends labelled `示意` (no real lookup: Firestore rules keep profiles private).

**Files:**
- Create: `lib/domain/missions.dart`, `lib/domain/leaderboard.dart`, `lib/domain/friends.dart`, `assets/data/leaderboard_seed.json`, `assets/data/friends_seed.json`, `lib/features/missions/missions_card.dart`, `lib/features/leaderboard/leaderboard_screen.dart`, `lib/features/friends/friends_screen.dart`
- Test: `test/domain/missions_test.dart`, `test/domain/leaderboard_test.dart`, `test/features/friends_screen_test.dart`

**Interfaces:**
- Consumes: `ActionRecord`, `ActionKind`, `Verdict`.
- Produces:
  - `class MissionStatus { final String id, title; final int done, target; bool get complete; }`
  - `class MissionTracker { List<MissionStatus> daily(List<ActionRecord> today); List<MissionStatus> weekly(List<ActionRecord> week); }` daily ids `walk1 bus1 cup1` titles `步行一趟 搭公車一趟 自備杯具一次`; weekly `commute5` (walk+bus, target 5) and `cup3` (container+tumbler, target 3). Only `Verdict.pass` counts.
  - `class StreakTracker { int next({required int current, required bool anyPassToday}); }`
  - `class Achievement { id, title, done, target }`; `List<Achievement> achievements({required double totalKg, required int busCount, required int cupCount})` → `減碳新手` 1 kg, `公車通勤達人` 10, `自備餐具達人` 20.
  - `class LeaderboardEntry { nickname; actions; bool isMe; }`; `List<LeaderboardEntry> weeklyRanking(List<LeaderboardEntry> seed, LeaderboardEntry me)` sorted by actions desc, ties by nickname. Seed has 8 classmates with nicknames like `GreenKai EcoMio TreeLee SoraGreen 小森 ZeroCarbon`, labelled `示意`.

- [x] **Step 1: Write failing tests:** bus pass + walk pass + container pending → daily `bus1` and `walk1` complete, `cup1` not; streak 5 with a pass today → 6, without → 0; ranking puts `me` with 12 actions above a seed with 11; friends: my 6-char code shows, search `SUN` lists `晨光小苗`, tap `加入` moves it to `好友花園`, tapping the heart adds 1.
- [x] **Step 2: Run** → FAIL. **Step 3: Implement** screens in the iOS look (see note above); achievements: show only these three. **Step 4: Run** → PASS.
- [x] **Step 5: Commit** `feat: missions, streak, achievements and leaderboard`.

### Task 9: Bus matching API

**Files:**
- Create: `api/_lib/geo.py`, `api/_lib/bus_match.py`, `api/match_bus.py`
- Modify: `requirements.txt` (repo root, already in kit)
- Test: `api_tests/test_bus_match.py`

**Interfaces:**
- Produces:
  - `haversine_m(a: tuple[float,float], b: tuple[float,float]) -> float`
  - `match_bus(user: list[dict], buses: dict[str, dict], max_dist_m=50, max_dt_s=60, need=3) -> dict` where `buses` has the shape of `bus_positions.json`: `{bus_id: {"route": str, "positions": [point, ...]}}`; returns `{"matched": bool, "bus_id": str|None, "run": int, "max_dist_m": float|None, "reason": str}`. Points are `{"lat","lng","t"}` with ISO-8601 `t`. For each bus: for each user point take the bus position with the nearest timestamp within `max_dt_s`; a point counts if within `max_dist_m`; the answer is the bus with the longest consecutive run; matched when run ≥ `need`. `reason` is Chinese: `GPS 軌跡與 25路（示意）公車連續 3 點相符` or `GPS 軌跡與附近公車不符`.
  - `POST /api/match_bus` body `{"user": [...], "buses": {...}}` → the dict as JSON. If `buses` is missing, load `assets/data/bus_positions.json` from the deployed bundle path; when env `TDX_CLIENT_ID` is set, a later optional task may fetch live positions.
- Root `requirements.txt` holds only runtime deps (`Pillow`, `imagehash`). scikit-learn and m2cgen stay in `ml/requirements-dev.txt` so the Vercel bundle stays small. `vercel.json` includes `assets/data/**` in the function bundle.

- [x] **Step 1: Write failing tests** using the Task 3 fixtures: the bus trip matches `DEMO-25-01` with run ≥ 3; the same trace shifted by +400 m east fails with reason `GPS 軌跡與附近公車不符`; a trace with only 2 close points fails; points 90 s apart from every bus position are ignored.
- [x] **Step 2: Run** `pytest api_tests/test_bus_match.py -v` → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [x] **Step 5: Commit** `feat: bus matching api`.

### Task 10: Walking classifier (random forest) and API

**Files:**
- Create: `ml/gen_synthetic_trips.py`, `ml/train_walk_rf.py`, `ml/requirements-dev.txt`, `api/_lib/walk_features.py`, `api/_lib/walk_model.py` (generated), `api/classify_trip.py`
- Test: `api_tests/test_walk.py`

**Interfaces:**
- Produces:
  - `features(points: list[dict], accel_var: float, cadence_spm: float) -> list[float]` returning `[mean_kmh, max_kmh, std_kmh, accel_var, cadence_spm]` in that order.
  - `walk_model.score(x: list[float]) -> list[float]` generated by m2cgen; class order `["walk", "vehicle"]`.
  - `classify(points, accel_var, cadence_spm) -> dict` `{"label": "walk"|"vehicle", "p_walk": float, "mean_kmh": float, "verdict": "pass"|"pending"|"reject"}`; `pass` requires label walk, `p_walk ≥ 0.80` and `mean_kmh ≤ 7`; `pending` when `0.50 ≤ p_walk < 0.80` and speed ok; else `reject`.
  - `POST /api/classify_trip` body `{"points": [...], "accel_var": float, "cadence_spm": float}`.
- Training data: `gen_synthetic_trips.py` writes 600 labelled synthetic trips (walk 3–6 km/h, cadence 90–125; scooter 20–45 km/h, cadence 0–20; bus 10–35 km/h with stops). Record in the script header that the data is synthetic for the demo. `train_walk_rf.py` trains `RandomForestClassifier(n_estimators=30, max_depth=6, random_state=42)`, prints test accuracy, and exports with `m2cgen.export_to_python` into `api/_lib/walk_model.py`.

- [x] **Step 1: Run** `pip install -r ml/requirements-dev.txt && python ml/gen_synthetic_trips.py && python ml/train_walk_rf.py` → prints accuracy ≥ 0.95 and writes `walk_model.py`.
- [x] **Step 2: Write failing tests:** `gps_walk.json` with cadence 112 → `pass`; the bus trace with cadence 5 → `reject` and label `vehicle`; a walk trace sped up to 12 km/h → `reject`.
- [x] **Step 3: Run** → FAIL. **Step 4: Implement** `walk_features.py` and `classify_trip.py`. **Step 5: Run** → PASS.
- [x] **Step 6: Commit** `feat: walking classifier and api`.

### Task 11: Duplicate-photo check API

**Files:**
- Create: `api/_lib/phash_store.py`, `api/photo_hash.py`
- Test: `api_tests/test_phash.py`

**Interfaces:**
- Produces:
  - `phash_hex(image_bytes: bytes) -> str` using `imagehash.phash`.
  - `is_duplicate(new_hex: str, recent_hex: list[str], max_distance=8) -> bool` (Hamming distance).
  - `POST /api/photo_hash` body `{"image_b64": str, "recent": [hex,...]}` → `{"hash": str, "duplicate": bool}`. The server keeps nothing; the client stores the user's recent hashes in the repository (hash only, never the image).

- [x] **Step 1: Write failing tests:** the same image → duplicate; the same image resized to 80% and JPEG re-encoded → duplicate; `container_reusable.jpg` vs `stop_sign_fcu.jpg` → not duplicate.
- [x] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [x] **Step 5: Commit** `feat: duplicate photo api`.

### Task 11b: Live TDX bus data (added 2026-12-14, user request)

> The user asked for the real TDX API. Free 基礎會員 plan only (TWD 0, 5 calls/min/key, small monthly point quota): cache the token for its lifetime and every query for 20 s. The scripted day keeps the recorded 示意 data (offline rule); live data is an extra mode.

**Files:**
- Create: `api/_lib/tdx.py`, `api/bus_live.py`
- Test: `api_tests/test_tdx.py`

**Interfaces:**
- `TdxClient.live_buses(route) -> dict` in `bus_positions.json` shape keyed by plate (exact `RouteName.Zh_tw` match, one latest position each); `TdxClient.nearby_stops(lat, lng, radius_m=300) -> [{name, lat, lng}]`.
- `GET /api/bus_live?route=25` → `{source: "tdx", route, buses, fetched_at}`; `GET /api/bus_live?lat=..&lng=..` → `{source, stops, fetched_at}`; 503 `TDX 金鑰未設定` without keys, 502 on TDX errors (429 serves the last cached answer).
- Live matching: the client polls `bus_live` every 20 s, appends each bus's new position to its own history, and posts that history with the user's real GPS points to the existing `POST /api/match_bus` (body `buses`). Only works when someone is really on the bus.

- [x] **Step 1: Write failing tests** with a fake HTTP transport: route mapping (25副 excluded), token fetched once, 20 s cache, spatial filter in the stop query, 503 without keys.
- [x] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Human step:** register a free TDX account, create an API key, add `TDX_CLIENT_ID` and `TDX_CLIENT_SECRET` to Vercel (Production + Preview) and `.env.local`, redeploy, then check `/api/bus_live?route=25` returns real plates.
- Later tasks: Task 14 `verifyStop` uses `bus_live?lat&lng` stop names when live data answers, else `stops.json`. Task 15 bus screen gets a `即時 TDX` switch (Demo Control Panel) that shows live route 25 buses on the map and, with browser geolocation, matches a real ride; labelled `即時` instead of `示意`.

### Task 12: AI service with Gemini and offline fallback

**Files:**
- Create: `lib/ai/ai_service.dart`, `lib/ai/gemini_ai_service.dart`, `lib/ai/offline_ai_service.dart`, `lib/ai/resilient_ai_service.dart`, `assets/data/offline_ai.json`
- Test: `test/ai/resilient_ai_test.dart`, `test/ai/offline_ai_test.dart`

**Interfaces:**
- Produces:
  - `enum PhotoTask { stopSign, cupOrContainer }`
  - `class PhotoJudgement { final bool reusable; final String objectType; final String? stopName; final double confidence; final String reason; }` objectType one of `tumbler food_container disposable_cup disposable_box stop_sign other`.
  - `class RouteAdvice { final TransportMode recommended; final String message; }`
  - `abstract class AiService { Future<PhotoJudgement> judgePhoto(Uint8List jpeg, PhotoTask task, {String? samplePhotoId}); Future<RouteAdvice> adviseRoute(List<RouteOption> options, {required DateTime arriveBy, required String weather}); }`
  - `class ResilientAiService implements AiService { ResilientAiService(AiService primary, AiService fallback, {Duration timeout = const Duration(seconds: 8)}); final ValueNotifier<bool> usedFallback; }`
  - `final aiModeProvider = StateProvider<AiMode>` with `enum AiMode { live, offline }`; `final aiServiceProvider` returns offline when mode is offline or Firebase is unavailable.
- Gemini: `FirebaseAI.googleAI().generativeModel(model: geminiModel)` where `geminiModel` is `const String.fromEnvironment('GEMINI_MODEL')` and, when that is empty, the current free Flash model listed at https://firebase.google.com/docs/ai-logic/models (store it as `kDefaultGeminiModel` in `lib/ai/ai_service.dart`). Photo calls send the JPEG inline with a JSON `responseSchema` matching `PhotoJudgement` and `temperature: 0`. Route advice uses function calling: declare `getRouteOptions`, `getBusEta`, `getWeather`; the Dart side answers each call from `RoutePlanner` (Task 13), so Gemini only sees computed numbers; final answer is JSON `{recommended, message}`, message ≤ 40 Chinese characters.
- Offline: reads `offline_ai.json` keyed by sample photo id (`stop_sign_dorm`, `stop_sign_fcu`, `container_reusable`, `container_disposable`, `tumbler`) and a scripted route advice `{recommended: bus, message: "9點前要到資電館，搭25路公車08:34抵達，比騎機車少排碳；今天小雨，不建議騎YouBike。"}`. Unknown photos (real webcam) → `confidence 0.6, reason '離線模式無法判讀，已送人工確認'`.

- [x] **Step 1: Write failing tests** with a fake primary that throws / that delays 10 s / that succeeds: throw → fallback result and `usedFallback.value == true`; delay → fallback within 8 s (use `fakeAsync`); success → primary result and `usedFallback.value == false`. Offline: `container_disposable` → `reusable == false`.
- [x] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Human step:** in Firebase console → AI Logic → choose Gemini Developer API. Then `flutter run -d chrome --dart-define=GEMINI_MODEL=<model>` and try one sample photo live.
- [x] **Step 6: Commit** `feat: ai service with gemini and offline fallback`.

### Task 13: Route planner and AI route comparison screen

**Files:**
- Create: `lib/services/route_planner.dart`, `lib/features/route/route_compare_screen.dart`, `lib/features/route/time_mode_picker.dart`
- Test: `test/services/route_planner_test.dart`, `test/features/route_compare_test.dart`

**Interfaces:**
- Consumes: `CarbonCalculator`, `PointsRules` (Task 4), `AiService` (Task 12), fixtures `route_options.json` (Task 3).
- Produces:
  - `enum TimeMode { leaveNow, departAt, arriveBy }`
  - `class RouteOption { final TransportMode mode; final int minutes; final DateTime departAt; final DateTime arriveAt; final bool late; final double tripKg; final double savedKg; final int points; final String? busNext; final int? bikesAvailable; final int? docksFree; }`
  - `class RoutePlanner { List<RouteOption> plan({required TimeMode mode, required DateTime time, required TransportMode baseline}); }` For `arriveBy`, bus uses the fixture timetable (first bus whose arrival ≤ time); walk, youbike and scooter use `departAt = time − minutes`. `late` is true when `arriveAt` is after the target. Scooter points 0.
- Screen follows `design/reference/02_transport_bus.png` (left screen): option cards with time, arrival, carbon, points, badge `推薦` on the AI choice, AI sentence on top, chip `示意` on fixture data, chip `離線模式` when fallback was used. YouBike card shows `可借 3 / 可還 12` and no points label `僅供比較`.

- [x] **Step 1: Write failing tests:** with fixture data and `arriveBy 09:00` from 08:10, walking (40 min) has `departAt 08:20` and is not late; bus arrives 08:34; scooter points 0; YouBike points 0; widget shows `推薦` on the bus card when using offline AI.
- [x] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [x] **Step 5: Commit** `feat: ai route comparison`.

### Task 14: In-app camera and photo verification flow

**Files:**
- Create: `lib/features/camera/capture_screen.dart`, `lib/features/camera/photo_source.dart`, `lib/features/verify/verify_controller.dart`, `lib/features/verify/result_sheet.dart`, `lib/services/api_client.dart`
- Test: `test/features/verify_controller_test.dart`, `test/features/capture_screen_test.dart`

**Interfaces:**
- Consumes: `AiService` (Task 12), `PointsRules` (Task 4), `EcoRepository` (Task 5), `/api/photo_hash` (Task 11).
- Produces:
  - `abstract class PhotoSource { Future<Uint8List> capture(); }` with `WebcamPhotoSource` (camera package) and `SamplePhotoSource(String assetId)`; `final pendingSampleProvider = StateProvider<String?>` set by the Demo Panel.
  - `class ApiClient { Future<Map> matchBus(...); Future<Map> classifyTrip(...); Future<({String hash, bool duplicate})> photoHash(Uint8List, List<String> recent); }` Each method falls back to a local Dart implementation or fixture result when the request fails or times out after 6 s.
  - `class VerifyController { Future<ActionRecord> verifyCup(ActionKind kind, Uint8List jpeg, {String? sampleId}); Future<StopCheck> verifyStop(Uint8List jpeg, {String? sampleId, required GeoPoint here}); }` with `class StopCheck { bool ok; String stopName; String reason; }`. Cup flow: duplicate check first (`重複的照片` → reject), then AI judgement, then `Verdict` by confidence thresholds, then points via `PointsRules`, then save record and the hash. Stop flow: AI reads `stopName`; ok when it equals a stop in `stops.json` within 150 m of `here`; otherwise reason `站名與目前位置附近的站牌不符`.
- Capture screen follows the reference camera screens but with **no gallery icon**: title (`拍攝環保餐具` / `拍攝環保杯` / `拍攝公車站牌`), frame corners, hint text, one round shutter button, timestamp overlay `2026/12/17 12:10 · 示意位置`.

- [ ] **Step 1: Write failing tests:** `container_reusable` → pass, +15; same bytes again → reject `重複的照片`, 0 points; `container_disposable` → reject; `stop_sign_fcu` at the dorm stop → `ok == false` with the mismatch reason; `stop_sign_dorm` → ok; capture screen has no widget with `Icons.photo_library` or text `相簿`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Human step:** take three photos with a phone, no faces or student IDs in frame: the bus stop sign nearest a dorm (`stop_sign_dorm.jpg`), a disposable paper lunch box (`container_disposable.jpg`), a reusable tumbler (`tumbler.jpg`). Resize to 1080 px wide, save in `assets/photos/`, update `stops.json` and the offline answers with the real stop name.
- [ ] **Step 6: Commit** `feat: in-app camera and verification`.

### Task 15: Bus ride and walking trip screens

**Files:**
- Create: `lib/features/bus_trip/bus_trip_screen.dart`, `lib/features/bus_trip/trip_replay.dart`, `lib/features/walk/walk_trip_screen.dart`, `lib/features/trip/trip_done_screen.dart`
- Test: `test/features/trip_replay_test.dart`, `test/features/bus_trip_screen_test.dart`

**Interfaces:**
- Consumes: `ApiClient.matchBus`, `ApiClient.classifyTrip` (Task 14), `CarbonCalculator`, `PointsRules`, `EcoRepository`, `DemoClock`.
- Produces: `class TripReplay { TripReplay(List<GeoPoint> user, Map<String, List<GeoPoint>> buses); Stream<ReplayFrame> play({Duration tick = const Duration(milliseconds: 400)}); }` with `class ReplayFrame { GeoPoint user; Map<String, GeoPoint> buses; int matchedRun; }`.
- Bus screen: `flutter_map` with OSM tiles and attribution `© OpenStreetMap contributors`, user dot (sage), bus 25 dot (dark green), distractor bus (grey), checklist `站牌已現場拍攝 ✓` `GPS 軌跡比對中 x/3` `下車後自動結算點數`, as in reference 02 middle. At the end call `matchBus` with the full trace, then show the trip-done screen (reference 02 right): `+40 點`, `本趟搭乘 3.4 公里`, `估算減碳 x kg CO2e`, `已計入本週任務`.
- Walk screen: panel shows live sensor values (speed, cadence); no user action needed; at the end call `classifyTrip`, then trip-done with `+20 點`.

- [ ] **Step 1: Write failing tests:** replay of the fixture emits frames in time order and `matchedRun` reaches ≥ 3 before the last frame; the bus screen shows `GPS 軌跡比對中 3/3` and then `+40 點` (use offline ApiClient).
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat: bus ride and walk trip screens`.

### Task 16: Scenario runner, Demo Control Panel and day summary

**Files:**
- Create: `lib/scenario/scenario_controller.dart`, `lib/features/demo_panel/demo_panel.dart`, `lib/features/summary/day_summary_screen.dart`
- Modify: `lib/app.dart`, `lib/router.dart`
- Test: `test/scenario/scenario_controller_test.dart`, `test/features/full_day_test.dart`

**Interfaces:**
- Consumes: everything above.
- Produces: `class ScenarioState { StepId step; DateTime clock; Set<StepId> done; bool busy; }`; `class ScenarioController extends Notifier<ScenarioState> { Future<void> next(); Future<void> restart(); void goTo(StepId id); }`. `next()` ignores calls while `busy`. Each step maps to a route: onboarding → `/signin`, routePlan → `/route`, busStop → `/camera/stop`, busRide → `/trip/bus`, walkToClass → `/trip/walk`, lunchContainer → `/camera/container`, drinkTumbler → `/camera/tumbler`, eveningGarden → `/shop`, then `/garden` after a purchase, summary → `/summary`.
- Panel content: clock `08:20 · 星期四`, step list with check marks, current place, sensor box (mode, speed, GPS count), sample-photo buttons for the current step, buttons `下一步` `重新開始一天`, switch `AI 模式：即時 / 離線`, and a note `網頁 Demo 不含 App Check；正式 App 以 Play Integrity 與 App Attest 確認真實裝置`.
- Summary screen: points today, estimated kg saved, missions 3/3, streak `5 → 6 天`, leaderboard rank change, button `再體驗一次`.

- [ ] **Step 1: Write failing tests:** pressing `next()` twice while busy advances one step only; `restart()` returns to `onboarding`, clock `07:50`, zero actions; full-day widget test in offline mode with sample photos (`stop_sign_dorm`, `container_reusable`, `tumbler`) ends on the summary with `今日點數 90` and streak `6`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat: scenario runner, demo panel and summary`.

### Task 17: Deploy, verify and rehearse

**Files:**
- Modify: `README.md` (add the live URL), `vercel.json` if needed
- Create: `docs/DEMO_SCRIPT.md`

- [ ] **Step 1:** Push `main`. In Vercel → Project → Settings → Environment Variables, add `GEMINI_MODEL` only if the build passes it with `--dart-define` (see `vercel.json`), and optional `TDX_CLIENT_ID`, `TDX_CLIENT_SECRET`. Redeploy.
- [ ] **Step 2: Verify on the production URL** in Chrome desktop and on a phone: full day in live mode, then turn on airplane mode after loading and run the full day in offline mode. Both must reach `今日點數 90`.
- [ ] **Step 3: Verify the APIs:** `curl -X POST https://<url>/api/match_bus -d @api_tests/fixtures/bus_request.json` returns `"matched": true`.
- [ ] **Step 4: Write `docs/DEMO_SCRIPT.md`:** a 3-minute narration in Chinese for the presenter, one line per step, plus what to do if Wi-Fi fails (switch to 離線, or play the backup recording).
- [ ] **Step 5:** Record a backup screen recording of the full day.
- [ ] **Step 6: Commit** `docs: demo script and live url`.

---

## Self-Review Notes

- Spec coverage: §2 scenario → Tasks 3, 13–16; §3.1 panel → 16; §3.2 sign-in → 5–6; §3.3 routes → 13; §3.4 tasks and verification → 9–12, 14–15; §3.5 carbon → 4; §3.6 garden and missions → 7–8; §4 stack → 1, 5, 9–12, 17; §5 acceptance → 16–17.
- Names checked across tasks: `ActionRecord`, `Verdict`, `PointsRules.award`, `AiService.judgePhoto`, `ApiClient.matchBus`, `RoutePlanner.plan`, `ScenarioController.next`.
