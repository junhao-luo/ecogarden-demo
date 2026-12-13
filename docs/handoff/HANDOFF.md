# Session handoff (2026-12-13)

Read this first when resuming on any PC. It replaces the Claude Code chat history, which stays on the old PC.

## How to resume with Claude Code
Open the repo folder and say:

> Read CLAUDE.md, docs/handoff/HANDOFF.md, docs/handoff/ledger.md and the team proposal PDF `人工智慧技術與應用學士學位學程_一起吃老井_簡易提案書.pdf` (repo root), then continue the plan with superpowers:executing-plans. Same session rules as before.

**Always read the proposal PDF at the start of a session.** It is the team's competition proposal (提案書): the product vision the judges will compare the demo against. `docs/SPEC.md` is the demo's source of truth for behaviour; use the PDF for intent, wording and claims, and flag any conflict between the two to the user instead of picking one silently. The PDF stays in the repo (user decision).

Session rules the user set (still in force):
- Execute `docs/superpowers/plans/2026-12-13-ecogarden-demo.md` task by task. After EACH task: run tests, commit, push to `main`, report the Vercel status, then wait for "continue".
- Never overwrite kit files (CLAUDE.md, docs/SETUP.md (old README), docs/ originals, design/, api/, ml/, assets/photos/, vercel.json, .gitignore — append/edit only).
- At a **Human step** (Firebase, Gemini model, real photos), stop and give click-by-click instructions, then wait.
- Free services only. Work directly on `main` (user consent).

## Progress
| Task | State | Commit |
|---|---|---|
| 1 Scaffold | done | 0b07526, 044a0d2 |
| 2 Design tokens + layout | done | 9b841e5 |
| 3 Scenario model + fixtures | done | b7d3aaf |
| 4 Carbon + points engine | done | 9242dae |
| 5 Repository + sign-in | done (Firebase ecogarden-eac63 live) | d0e6282..754fd21 |
| 6 Onboarding | done | 5fb893b |
| 7 Home, garden, shop (iOS look) | done | f21aa95 |
| 8 Missions, streak, ranking, friends | done | a3faa9a |
| 9 Bus matching API | done | 2d22077 |
| 10 Walking classifier + API | done | aa645e1 |
| — Dark mode (user request) | done | see git log |
| 11 Duplicate-photo API | done | 10d2bda |
| 11b Live TDX bus data (user request) | code done; waiting on TDX keys (Human step) | see git log |
| 12 AI service (Gemini gemini-3.8-flash + offline) | done | 5d2aaff |
| 13 Route comparison | done | see git log |
| 14 | **next** | |
| 15–17 | not started | |

Task 8 notes for later tasks:
- `clockProvider` (lib/features/missions/progress.dart) is the "now" for missions and ranking; the scripted day (Task 16) should override it. Invalidate `progressProvider` after every recorded action.
- Streak shown = stored `streakDays` + 1 once a pass lands today; persisting the rollover is still open.
- Nothing writes `leaderboard/{week}/entries/{uid}` yet; do it when actions are recorded.
- Open for the human: proposal says 自備杯具達人, SPEC says 自備餐具達人 (code follows SPEC). SPEC lists 好友社群 under 不做, but the 好友 tab exists (示意) because of the iOS-look decision.

`docs/handoff/ledger.md` is a copy of the executing-plans ledger (the original lives in the git-ignored `.superpowers/sdd/2026-12-13-ecogarden-demo/progress.md`). On a new PC, recreate it with:
`mkdir -p .superpowers/sdd/2026-12-13-ecogarden-demo && cp docs/handoff/ledger.md .superpowers/sdd/2026-12-13-ecogarden-demo/progress.md`

## Decisions already made
- Emission factors (user-supplied): MOENV 碳足跡資訊網 CFP_P_02, version 2026-02-10 — scooter 0.095, bus 0.077 (0.0767), car 0.115 kg CO2e/pkm; walk/youbike 0. In `assets/data/emission_factors.json`.
- The user wants the web demo and the groupmate's SwiftUI app to **share one backend** (same Firebase project + the Vercel `/api` endpoints).

## Decisions made 2026-12-13 (were open)
All three below: **yes**. Also: web demo takes the iOS app's look (5 tabs 拍照/我的花園/排行/好友/商店, iOS garden scene and shop), keeps the scripted day + verification. Prices = iOS ÷ 10 in points. See the plan's Task 7/8 notes and ledger `Plan: Ruling` lines. Groupmate guide: `docs/BACKEND.md`.

### Former open decisions
1. Make points (walk 20, bus 40, container 15, tumbler 15, cap 200/day) the single shared currency, shown as 綠幣 in both apps? (Recommended.)
2. Should the iOS app also verify photos with Gemini (Firebase AI Logic has an iOS SDK) and call `/api` duplicate-hash check before awarding? (Recommended.)
3. May the groupmate's 16 garden illustrations be copied (resized ~100 KB each) into `assets/garden/`? Groupmate must agree.

## Planned Task 5 additions for the shared backend (once approved)
- Firestore layout from the plan (`users/{uid}`, `users/{uid}/actions/{id}`, `users/{uid}/garden/state`, `leaderboard/{week}/entries/{uid}`), plus: `source: "web"|"ios"` on each action; optional `friendCode` on the profile; optional `ownedDecorationIds`, `spentPoints`, `selectedBuildingId` in garden state.
- Write `docs/BACKEND.md` for the groupmate: every path/field with types and examples, security rules, scoring rules, endpoint URLs, a Swift write snippet.
- Human step: one Firebase Spark project with two registered apps — Web, and iOS bundle id `com.skylarpo.ecogarden`; Google sign-in on both (anonymous uids differ per device).
- Groupmate's side: add Firebase packages via SPM, add `GoogleService-Info.plist`, enable outgoing network (currently off for the macOS build), replace SwiftData/AppStorage with Firestore.

## The groupmate's iOS app (summary of what was read)
Folder `Eco Garden 3.xcodeproj/` (git-ignored, keep it on OneDrive, not in git). SwiftUI, iOS 27.2 target, bundle `com.skylarpo.ecogarden`. Tabs: 拍照, 我的花園, 排行, 好友, 商店.
- Actions: tumbler, container, bus. Camera only, no gallery (matches our rule).
- Currency 綠幣 = grams CO2 saved: cup 55 g, box 480 g, bus = km slider × (100 scooter | 170 car − 60 bus) g/km — self-labelled demo factors.
- Garden: 1 plot per 1000 g; shop of 15 decorations 120–1400; friends via 6-char codes + hearts.
- Local only (SwiftData `CarbonRecord`, AppStorage); rankings/friends are hard-coded demo data; no network, no AI verification, no walking, no GPS bus matching.
- Art: 16 PNGs (GardenMap, Cabin, Sakura, Fountain, …) ~1–2.5 MB each, style matches DESIGN.md.

## Docs added this session
- `README.md`: product showcase. The old setup README is now `docs/SETUP.md`.
- `docs/BACKEND.md`: shared Firestore data model (web + iOS).
- `docs/IOS_SETUP.md`: step-by-step guide (zh-TW) for the classmate connecting the iOS app; they have not done it yet.

## Notes carried forward
- Task 17: bundle Noto Sans TC / Noto Serif TC under `assets/google_fonts/` so the offline demo keeps CJK glyphs.
- GeoPoint.t from fixtures is UTC; DemoClock is local wall time.
- Penny's bus trip saves ≈ (0.095 − 0.077) × 3.4 ≈ 0.06 kg — small but honest.

## New PC setup (Windows)
1. Git, Python 3.12, Google Chrome, Node.js (for `npx vercel`).
2. Flutter stable via Scoop: `scoop bucket add extras; scoop install flutter` (old PC used Flutter 3.50.3). If `flutter` isn't on PATH in Git Bash: `export PATH=$HOME/scoop/apps/flutter/current/bin:$PATH`.
3. `git clone https://github.com/junhao-luo/ecogarden-demo.git` into a **local, non-OneDrive folder**, then `flutter pub get` and `pip install -r requirements.txt -r ml/requirements-dev.txt`.
4. Check: `flutter test` (27 pass) and `python -m pytest api_tests -q` (7 pass).
5. Vercel CLI: `npm i -g vercel && vercel login && vercel link` (project `junhao-luos-projects/ecogarden-demo`). Pushes to `main` deploy to https://ecogarden-demo.vercel.app.
6. Claude Code plugins used: superpowers (executing-plans, test-driven-development), frontend-design, ecc (dart-flutter-patterns, make-interfaces-feel-better).
7. Copy from OneDrive into the repo folder (both are git-ignored): `reference images/` and `Eco Garden 3.xcodeproj/`.

Dark mode: `EcoColors` are getters over `EcoPalette.light/dark` (tokens.dart); never cache a color in a `const`. The 外觀 switch (`ThemeToggle`, lib/theme/theme_mode.dart) is in the panel placeholder; keep it in Task 16's real panel.
