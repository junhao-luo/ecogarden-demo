# SDD ledger — plan: docs/superpowers/plans/2026-12-13-ecogarden-demo.md
Pre-flight: Task 1 has no upstream producers; later tasks consume EcoGardenApp (lib/app.dart) as planned.
Ruling: work directly on main, no worktree — user explicitly asked to push to main after each task — cost if wrong: none beyond shared-branch history.
Ruling: stop after each task to report Vercel status instead of continuous execution — user's session rules override the skill — cost: slower run.
Task 1: Ruling: Flutter 3.50 scaffold imports package:material_ui (Material decoupled from flutter SDK) — kept it as generated — cost if wrong: one import swap.
Task 1: Ruling: added api/health.py + api_tests/test_health.py (health payload + fixtures parse as JSON) — CI runs `pytest api_tests`, which exits 5 with no tests, and vercel.json's api/*.py pattern needs a match — cost: one tiny extra endpoint.
Task 1: Ruling: added assets/garden/.gitkeep — pubspec registers assets/garden/, empty dirs aren't tracked, clean clones would fail the build — cost: none.
Task 1: Ruling: deleted generated test/widget_test.dart and ecogarden.iml; set web title/manifest to EcoGarden — counter test referenced MyApp — cost: none.
Task 1: complete (commits 7542188..0b07526, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 2 passed in 0.21s)
Task 1: Ruling: vercel.json functions get excludeFiles (flutter/, build/, docs, design...) and .python-version=3.12 — first deploy failed LAMBDA_SIZE_EXCEEDED 1.5 GB because the cloned Flutter SDK was bundled into api/*.py — cost if wrong: a later function needing an excluded file must be listed in includeFiles.
Task 2: Ruling: copied only "2 Mobile-app-UI-design-sheet..." as design/reference/04_missions_report_rewards.png; the other three files in "reference images/" are duplicates of 01/02/03 (one byte-identical, two re-exports) and the raw folder is gitignored — cost if wrong: copy the rest later.
Task 2: Ruling: PointsChip uses Icons.eco leaf instead of the 🍃 emoji — matches reference art and avoids fetching an emoji font offline — cost: none functionally.
Task 2: Ruling: EcoGardenApp/buildEcoTheme take useGoogleFonts (false in tests) — widget tests have no network for google_fonts — cost: tests don't exercise real font metrics.
Task 2: Ruling: PhoneFrame drops its bezel below 430 px width so the phone fills narrow screens (Review Focus 5) — cost: none.
Task 2: Note for Task 17: fonts load from Google at runtime; bundle Noto Sans TC/Serif under assets/google_fonts/ so the offline demo keeps CJK glyphs.
Task 2: complete (commits 044a0d2..9b841e5, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 2 passed in 0.06s)
Task 3: Ruling: kit walk fixture was ~207 m over 8 min (≈1.5 km/h), not ~450 m at 3.4–4.6 km/h — added a campus detour (WALK_PATH) giving 494 m at 3.7 km/h, plus api_tests/test_fixtures_geometry.py to lock it — cost if wrong: map route looks like a detour.
Task 3: Ruling: jitter now samples inside a circle (was a square, up to 21 m diagonal) so bus-trace noise is guaranteed ≤ 20 m — cost: none.
Task 3: Ruling: ScenarioStep.timeLabel is the step's start time HH:MM (busRide 08:20, walkToClass 08:34) and eveningGarden + summary are both 21:00 — SPEC gives ranges and one 21:00 row; DemoClock.jumpTo needs HH:MM — cost: UI shows start times only.
Task 3: Note: GeoPoint.t from fixtures is UTC (parsed +08:00) while DemoClock.now is local wall time; compare GPS times with each other, not with the clock.
Task 3: complete (commits 9b841e5..b7d3aaf, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 7 passed in 0.09s)
Task 4: Ruling: emission factors come from the human (MOENV carbon footprint network CFP_P_02, 2026-02-10: scooter 0.095, bus 0.077 [0.0767 rounded], car 0.115 kg CO2e/pkm) instead of the plan's IOT datasets — IOT files were unreachable and are per vehicle-km by road type — cost if wrong: one JSON edit.
Task 4: Ruling: EmissionFactors.fromJson throws FormatException if any TransportMode lacks a factor; extra keys unit/notes in the JSON are ignored — cost: none.
Task 4: complete (commits b7d3aaf..9242dae, tests: bash -c 'export PATH=/c/Users/eljho/scoop/apps/flutter/current/bin:$PATH; flutter test && python -m pytest api_tests -q' → 7 passed in 0.09s)
Task 5: Ruling: user decided (2026-12-13) — points are the shared 綠幣 for web+iOS; iOS verifies photos with Gemini + /api/photo_hash; groupmate agreed to share the 16 garden PNGs (resize into assets/garden/ in Task 7) — cost if wrong: docs/BACKEND.md edits.
Task 5: Ruling: resetDemo() clears actions and garden but keeps the profile — SPEC「重新開始一天」restarts the day, not onboarding — cost if wrong: also clear profile in both repos.
Task 5: Ruling: added ActionRecord.toJson/fromJson, UserProfile.friendCode/copyWith, Firestore action fields day/source:"web"/createdAt, firebase.json, docs/BACKEND.md (groupmate guide) — shared-backend additions the user approved — cost: none.
Task 5: Ruling: lib/firebase_options.dart is a throwing placeholder until the human runs flutterfire configure, so main() falls back offline; code committed before the human step, firebase_options committed after it — cost: live Firebase untested until then.
Task 5: Ruling: recentPhotoHashes (last 30) on users/{uid} named in BACKEND.md for Task 11 — cost if wrong: rename in doc.
Task 5: code done d0e6282 — waiting on human Firebase step (flutterfire configure, rules deploy); then commit lib/firebase_options.dart, verify live sign-in, run task-done.
Plan: Ruling: user chose (2026-12-13) "same look as iOS app, keep demo" — Tasks 6/7/8/16 rewritten: iOS 5-tab shell (/home 拍照, /garden, /ranking, /friends, /shop), iOS card/hero/podium/shop styling, iOS garden scene (fixed placements) replaces the 10x10 cell grid — cost if wrong: Task 7 garden widget redo.
Plan: Ruling: shop prices = iOS ÷ 10 in points (12–140), land = 1 + lifetime points ÷ 100; profile.points is lifetime, balance = points − garden.spentPoints — scripted day earns ~90 so judges can buy something; grams never grow land — cost if wrong: edit shop_items.json.
Plan: Ruling: leaderboard stays weekly by passed actions (SPEC), iOS changes from monthly grams; friends tab is seeded 示意 (rules keep profiles private) — cost if wrong: add a public friendCodes collection + rules.
Plan: Ruling: iOS behaviours not copied: bus km stepper, instant unverified award, grams currency — they break the hard rules — cost: none.
Plan: Ruling: keep DESIGN.md tokens (iOS forest #6E7D57/canvas #F6F2E9 are within a few shades) so demo_layout_test stays pinned — cost if wrong: change DESIGN.md, tokens.dart and the test together.
Plan: Ruling: proposal PDF stays in the repo (user, 2026-12-13); docs/IOS_SETUP.md is zh-TW for the classmate — cost: none.
Task 5: live check — anonymous sign-up 200, own users/{uid} write 200, other user read 403, leaderboard read allowed (404 empty); test user deleted. Google popup + authorized domain not browser-tested.
Task 5: complete (commits b183f14..754fd21, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 7 passed in 0.18s)
Task 6: Ruling: baseline options are 機車 汽車 公車 步行 (SPEC §3.2 + brief) although design 03 shows YouBike instead of 汽車 — YouBike is comparison-only per SPEC §3.3 — cost: none.
Task 6: Ruling: new profile starts points 0, streakDays 0, onLeaderboard true; nickname = Google displayName else 'Penny'; returning consented users skip to /home — scenario has no seed; Task 16 seeds the 5-day streak — cost if wrong: one default.
Task 6: Ruling: EcoFontSwitch InheritedWidget (app_theme.dart) carries useGoogleFonts below MaterialApp.router; tokens.dart already owns the name EcoFonts — cost: none.
Task 6: Ruling: privacy screen adds a 4th card 照片驗證後即刪除，只保留比對用的雜湊值 and keeps the design's 允許行程自動辨識 switch (UI only for now) — cost: switch not yet wired.
Task 6: Ruling: /home shows the Task 2 PreviewHome until Task 7; added a test that 下一步 is disabled before choosing — cost: none.
Task 6: complete (commits 613c93f..5fb893b, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 7 passed in 0.08s)
Task 7: Ruling: art = groupmate PNGs → assets/garden/<id>.png (≤384 px, 256-colour, 17–45 KB) + garden_map.jpg (1024 px, 156 KB) — PNG map was 1.5 MB — cost: slight colour banding.
Task 7: Ruling: ShopItem.placement is a domain Placement(x,y,w,h) not dart:ui Rect, plus `layer` for the iOS draw order (buildings -1) — keeps domain UI-free — cost: none.
Task 7: Ruling: no Wallet class; GardenState.balance(lifetime) replaces it (plan rewrite dropped Wallet) — cost: none.
Task 7: Ruling: 我的花園 third metric is 累積綠幣 (lifetime points) instead of 累積減碳 kg — repository has no all-time action query yet; kg appears in the Task 16 summary — cost if wrong: add EcoRepository.allActions().
Task 7: Ruling: home action cards are inert (snackbar 請用 Demo 控制面板進入這一步) until Tasks 13–15 route them — cost: none.
Task 7: Ruling: 排行 and 好友 tabs are ComingSoon placeholders until Task 8.
Task 7: Ruling: GardenController.buy/selectBuilding read state.requireValue (not `await future`, which hung under the widget-test fake clock); buttons only exist once data loaded — cost: none.
Task 7: Ruling: added router redirect → /signin when no uid (AuthService.currentUid) — live site showed "Bad state: Not signed in" on a direct /#/shop link; test 'tabs redirect to sign-in' RED→GREEN — cost: none.
Task 7: complete (commits 43bf33c..f21aa95, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 7 passed in 0.16s)
Task 8: Ruling: added EcoRepository.allActions() (memory + Firestore reads own actions subcollection) — achievements are lifetime (SPEC 3.6) and weekly views need >1 day; one query beats 7 actionsOn calls — cost if wrong: one extra interface method for the iOS-shared schema (read-only, no schema change).
Task 8: Ruling: streak shown = stored streakDays (+1 once a pass lands today, via StreakTracker.next); rollover persistence left to the scripted day (Task 16) — SPEC "當天至少一次通過驗證的行動" — cost if wrong: streak not persisted across real days yet.
Task 8: Ruling: 好友 tab kept as 示意, in-memory only, despite SPEC 1 不做「好友社群」 — user chose the iOS 5-tab look on 2026-12-13 — cost if wrong: remove one tab.
Task 8: Ruling: achievement title 自備餐具達人 per SPEC; proposal PDF says 自備杯具達人 — SPEC is source of truth — flagged to human.
Task 8: Ruling: friend code = deterministic FNV hash of uid over the iOS alphabet (profile.friendCode wins if set) — stable across reloads, testable — cost if wrong: codes differ from what iOS generates for the same user.
Task 8: Ruling: no write to leaderboard/{week}/entries/{uid} in this task (brief doesn't ask) — pick up when actions are recorded (Task 9+/16) — cost if wrong: iOS users don't see web users in the ranking until then.
Task 8: Ruling: added lib/features/missions/progress.dart (clockProvider + progressProvider), lib/features/friends/friends_controller.dart and test/features/leaderboard_screen_test.dart beyond the brief's file list — keeps screens small; clock is the hook Task 16 overrides.
Task 8: complete (commits 7a31419..a3faa9a, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 7 passed in 0.15s)
Task 9: Ruling: requirements.txt left unchanged — it already holds only Pillow + imagehash, which is what the brief asks; match_bus.py adds its own dir to sys.path so `_lib` imports work on Vercel — cost if wrong: import error on deploy (check /api/match_bus after Ready).
Task 9: complete (commits a81b580..2d22077, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 13 passed in 0.09s)
Task 10: Ruling: ml/requirements-dev.txt already existed in the kit with the right deps (incl. pytest) — left as is.
Task 10: Ruling: synthetic bus trips include smooth rides without stops (noise sd 15% of speed, stops 60%) — first model gave the scripted bus trace p_walk 0.47, too close to pending; now 0.23 — cost if wrong: none for the demo (data stays synthetic, labelled in the script header).
Task 10: Ruling: ml/data/trips.json stays git-ignored (kit .gitignore); regenerate with gen_synthetic_trips.py (seeded, deterministic).
Task 10: complete (commits bd5ac1e..aa645e1, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 18 passed in 0.25s)
Extra (user request 2026-12-14, between Task 10 and 11): dark mode. Ruling: EcoColors became getters over a swappable EcoPalette (light = DESIGN.md §2, dark appended to DESIGN.md) instead of a ThemeExtension threaded through context — ~160 call sites keep their names; the app marks every element dirty after a switch so const widgets repaint (test RED without it) — cost if wrong: global mutable palette; widget tests must reset with EcoColors.use(dark: false). Toggle lives in the panel placeholder (ThemeToggle); Task 16's real panel must keep it.
Task 11: complete (commits c2e2115..10d2bda, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 22 passed in 2.16s)
Task 11b (live TDX, user request 2026-12-14): Ruling: polling + client-side history instead of changing match_bus — TDX real-time gives one latest point per bus, matching needs a track; the API stays stateless (Vercel instances are not shared) — cost if wrong: client code in Task 15 must accumulate positions. Ruling: free 基礎會員 plan only (no card); 20 s cache + token cache to stay under 5 calls/min — cost if wrong: 429s during a long demo (last cached answer is served).
Task 12: Ruling: model gemini-3.8-flash — SPEC names none; Firebase AI Logic models page (2026-12-14) lists it as the current free Flash ("billing not required"); Gemini 2.5 is shut down/rerouted — cost if wrong: one dart-define.
Task 12: Ruling: aiModeProvider is a Notifier, not StateProvider — Riverpod 3 moved StateProvider to legacy — same behaviour.
Task 12: Ruling: App Check (reCAPTCHA v3, RECAPTCHA_SITE_KEY dart-define) added — Firebase enforced App Check for AI Logic on 2026-11-02; without the key live Gemini fails and the 8 s fallback answers offline — Human step: create the reCAPTCHA v3 key and register it in Firebase App Check.
Task 12: Ruling: RouteOption class created now in lib/services/route_planner.dart (Task 13 file) because AiService consumes it; Task 13 adds the planner. Route advice JSON is parsed from text (function calling + responseSchema together is not reliable).
Task 12: Human step 5 (try live Gemini) not done — user asked to run all tasks without stopping; listed in the final report.
Task 12: complete (commits 1d0d34b..5d2aaff, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 28 passed in 6.68s)
Task 12: note — tests were written and implemented in one call; RED was not observed separately (honest correction).
Task 12: Ruling: Gemini function declarations get one optional dummy param — empty OBJECT properties may be rejected by the API — cost if wrong: none.
Task 13: Ruling: RoutePlanner.plan takes `now`; bus = first bus catchable after now+walkToStop — literal "first bus arriving ≤ time" picks 08:08; expected 08:34 needs now — cost if wrong: different bus shown.
Task 13: Ruling: bus minutes = door-to-door (18) from computed times, not fixture 24 — numbers from code.
Deferred notes for 14–16: normalize stop names (strip （示意）, spaces, trailing 站) before compare; ApiClient injectable / fail-fast in tests; TileLayer omittable in tests; panel App Check note must say reCAPTCHA v3 is used when the site key is set.
Task 13: complete (commits 5d2aaff..fcf726a, tests: bash -c 'flutter test && python -m pytest api_tests -q' → 28 passed in 1.45s)
