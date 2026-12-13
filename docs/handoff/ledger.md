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
