# EcoGarden Demo — instructions for Claude Code

## What this repo is
A Flutter Web demo of the EcoGarden 節能減碳花園 app for the FCU U-Impact × AI competition finals. Judges click through one scripted day of a student: AI route comparison, bus ride verification, walking detection, own-container and own-tumbler photo checks, then garden, missions, streak and leaderboard.

- Spec: `docs/SPEC.md` (Chinese, source of truth for behavior)
- Proposal: `人工智慧技術與應用學士學位學程_一起吃老井_簡易提案書.pdf` (repo root, the team's competition proposal). Read it at the start of every session; flag conflicts with SPEC to the human.
- Session handoff: `docs/handoff/HANDOFF.md` and `docs/handoff/ledger.md`
- Plan: `docs/superpowers/plans/2026-12-13-ecogarden-demo.md` (work task by task, check boxes as you go)
- Design: `docs/DESIGN.md` + images in `design/reference/`

## Stack
Flutter 3 stable (web) · Riverpod · go_router · Firebase Auth + Firestore (Spark, free) · Gemini through Firebase AI Logic (Gemini Developer API free tier) · Python Vercel Functions in `/api` · GitHub Actions CI · Vercel Hobby hosting.

## Hard rules
- Free only. Never add Cloud Functions, Cloud Storage, Google Maps Routes API or anything that needs a billing account.
- UI text in Traditional Chinese (zh-TW). Code, comments, commits in English.
- Label illustrative data `示意` in the UI.
- No gallery or upload button anywhere. Sample photos enter only through the Demo Control Panel.
- Never store photos. Only their perceptual hash may be saved.
- The full day must work offline (`AiMode.offline`, in-memory repository, bundled fixtures).
- AI never invents numbers: carbon, minutes and points come from code; Gemini only chooses and explains.
- Points: walk 20, bus 40, container 15, tumbler 15, daily cap 200. Confidence ≥ 0.80 pass, 0.50–0.79 pending, < 0.50 reject.
- Emission factors only in `assets/data/emission_factors.json` with `source` and `version`. Ask the human before filling real values.
- Follow `docs/DESIGN.md` tokens; match the reference images.

## Workflow
- Test first (TDD) for every task in the plan; keep files small and focused.
- Commit after each task with a conventional message (`feat:`, `fix:`, `chore:`, `docs:`).
- Push to `main` only when `flutter test` and `pytest` pass; Vercel deploys `main` automatically and builds previews for other branches.
- Stop and ask the human when a step says **Human step** or needs an account, key or photo.

## Commands
- Run: `flutter run -d chrome`
- Run with live Gemini model: `flutter run -d chrome --dart-define=GEMINI_MODEL=<model>`
- Dart tests: `flutter test`
- Python tests: `pip install -r requirements.txt -r ml/requirements-dev.txt && pytest api_tests -v`
- Regenerate fixtures: `python3 tools/gen_fixtures.py`
- Retrain walking model: `python ml/gen_synthetic_trips.py && python ml/train_walk_rf.py`
- Local Vercel (functions + static): `npx vercel dev`

## Secrets
- Firebase web config in `lib/firebase_options.dart` is public by design and is committed.
- `TDX_CLIENT_ID`, `TDX_CLIENT_SECRET` (optional, live bus data) live in Vercel env vars and `.env.local`, never in git.
