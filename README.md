# EcoGarden 節能減碳花園

**Turn every low-carbon choice into a garden that grows.**
把綠色選擇，種進你的花園。

EcoGarden rewards university students for low-carbon habits they already have: taking the bus, walking to class, bringing their own lunch box and tumbler. Each action is **verified** (GPS, motion and photo checks with AI), turned into an honest carbon estimate, and paid out in 綠幣 (green coins) that grow a personal garden.

▶ **Live demo:** https://ecogarden-demo.vercel.app
🏆 Built for the **FCU U-Impact × AI 永續行動** competition finals.

> 🚧 In active development for the finals. Sign-in and cloud sync are live; the screens below are being built now.

![EcoGarden design](design/reference/01_team_ui.jpg)

---

## The problem
Students make green choices every day, but nobody sees them and nothing rewards them. Most "eco" apps either trust whatever the user types, or show made-up carbon numbers. Neither builds a lasting habit.

## Our answer
| | |
|---|---|
| 🚌 **Ride the bus** | Your phone's GPS trace is matched to real bus positions along the route, so a ride counts only if you were on the bus. |
| 🚶 **Walk to class** | A small machine-learning model (random forest) reads speed and motion patterns to tell walking apart from riding. |
| 🥡 **Bring your own box or cup** | Snap a photo in the app. Gemini checks that it's a reusable container, not a disposable one. A duplicate-photo check stops anyone reusing the same picture. |
| 🧭 **Plan the greener route** | AI compares your options (bus, walk, YouBike, scooter) and explains which one fits your schedule and the weather. |
| 🌸 **Grow your garden** | Spend 綠幣 on sakura trees, fountains, a cabin or a tree house. More points also unlock more land. |
| 🔥 **Keep the streak** | Daily missions, streaks, achievements and a weekly class leaderboard. |
| 👫 **Visit friends** | Share a friend code, visit each other's gardens and send hearts. |

## A day with EcoGarden
The web demo lets anyone click through one real student day, start to finish:

| Time | Moment | What EcoGarden does |
|---|---|---|
| 07:50 | First launch | Sign in, pick your usual transport, agree to the privacy terms |
| 08:10 | Class at 9:00 | AI compares routes in the light rain and recommends the bus |
| 08:16 | At the bus stop | Photo of the stop sign confirms the location |
| 08:20 | On the bus | GPS trace is matched to the bus, **+40 綠幣** |
| 08:34 | Walk to class | Walking detected, **+20 綠幣** |
| 12:10 | Lunch | Own lunch box verified, **+15 綠幣** |
| 15:30 | Drink break | Own tumbler verified, **+15 綠幣** |
| 21:00 | Evening | Buy a decoration, watch the garden grow, see the day's summary |

A side **Demo Control Panel** steps through the day, shows the simulated sensors, and switches between live Gemini and a fully offline mode, so the demo still works if the venue Wi-Fi fails.

## Built to be trusted
- **AI decides, code counts.** Gemini only judges photos and explains choices. Points, minutes and carbon always come from code.
- **Clear rules.** Walk 20, bus 40, own container 15, own tumbler 15, at most 200 綠幣 a day. AI confidence ≥ 0.80 passes, 0.50–0.79 waits for review, below 0.50 is rejected.
- **Honest carbon numbers.** Emission factors come from Taiwan's Ministry of Environment carbon-footprint database (環境部產品碳足跡資訊網, 2026-02-10): scooter 0.095, bus 0.077, car 0.115 kg CO₂e per passenger-km. Illustrative data is labelled 示意.
- **Privacy first.** Camera only, never the photo library. Photos are never stored; only a perceptual hash is kept to catch duplicates.

## One backend, two apps
The **web demo** (Flutter) and our **iOS app** (SwiftUI) share one Firebase project. Sign in with the same Google account on both and you see the same 綠幣, actions, garden and leaderboard.

```mermaid
flowchart LR
  W[Web demo<br/>Flutter] --> F[(Firebase<br/>Auth + Firestore)]
  I[iOS app<br/>SwiftUI] --> F
  W --> G[Gemini<br/>Firebase AI Logic]
  I --> G
  W --> V[Vercel Python API<br/>bus matching · walk detection · photo hash]
  I --> V
```

## Tech stack
| Layer | Choice |
|---|---|
| Web app | Flutter (web), Riverpod, go_router, flutter_map with OpenStreetMap |
| iOS app | SwiftUI |
| Accounts and data | Firebase Authentication + Cloud Firestore |
| AI | Gemini through Firebase AI Logic |
| Backend logic | Python functions on Vercel (bus matching, random-forest walk classifier, perceptual hashing) |
| Hosting and CI | Vercel + GitHub Actions |

Everything runs on **free tiers**: Firebase Spark, Gemini Developer API free tier and Vercel Hobby. No billing account needed.

## Run it yourself
```bash
flutter pub get
flutter run -d chrome
```
The full day works offline out of the box. See [docs/SETUP.md](docs/SETUP.md) for the full developer setup, Firebase and deployment.

## Learn more
- [docs/SPEC.md](docs/SPEC.md): product spec (Chinese)
- [docs/DESIGN.md](docs/DESIGN.md): visual design system
- [docs/BACKEND.md](docs/BACKEND.md): shared Firestore data model
- [docs/IOS_SETUP.md](docs/IOS_SETUP.md): connecting the iOS app (Chinese)
