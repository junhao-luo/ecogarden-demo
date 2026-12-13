# EcoGarden shared backend — guide for the iOS app

The web demo (Flutter) and the iOS app (SwiftUI) use **one Firebase project** and the same Vercel `/api` endpoints. A student who signs in with Google on both apps sees the same 綠幣, actions and garden.

Everything here is on free plans (Firebase Spark, Gemini Developer API free tier, Vercel Hobby). Do not turn on billing, Cloud Functions or Cloud Storage.

## 1. What the web team does first (owner of the Firebase project)

1. Create the Firebase project (Spark plan), and register two apps in it: **Web** and **iOS** with bundle id `com.skylarpo.ecogarden`.
2. Authentication → Sign-in method: enable **Anonymous** and **Google**.
3. Firestore → create the database in `asia-east1`, then deploy `firestore.rules` from this repo (`firebase deploy --only firestore:rules`).
4. AI Logic → choose **Gemini Developer API**.
5. Project settings → Users and permissions → add the groupmate's Google account as **Editor**.
6. Download `GoogleService-Info.plist` for the iOS app and send it to the groupmate (it is a client config, not a secret, but keep it out of public repos).

## 2. What the iOS groupmate does

1. **Add Firebase.** Xcode → File → Add Package Dependencies → `https://github.com/firebase/firebase-ios-sdk`. Add the products `FirebaseCore`, `FirebaseAuth`, `FirebaseFirestore`, `FirebaseAI`. Add `GoogleSignIn` from `https://github.com/google/GoogleSignIn-iOS`.
2. **Add the config.** Drag `GoogleService-Info.plist` into the app target. Add the `REVERSED_CLIENT_ID` from it as a URL scheme (Target → Info → URL Types) for Google sign-in.
3. **Allow network.** Target → Signing & Capabilities → App Sandbox → tick **Outgoing Connections (Client)** (needed for the macOS build; it is off now).
4. **Start Firebase.** In the `App` struct: `init() { FirebaseApp.configure() }`.
5. **Sign in with Google**, not only anonymously. Anonymous uids differ on every device, so only Google sign-in links the same student across the web demo and the phone.
6. **Replace local storage.** Move `CarbonRecord` (SwiftData) and the `@AppStorage` values to the Firestore documents in section 3. Keep SwiftData only as a cache if you like.
7. **Switch the currency** to the shared points in section 4. 綠幣 = points, not grams; the shop and land use the point values in section 3. Remove the bus km stepper: a bus ride earns points only after it is verified. Show kg CO2 saved only as a statistic, using the factors in section 5.
8. **Verify photos** with Gemini and the duplicate check before awarding points (section 6). Camera only, no photo library, never upload or store the photo itself.
9. **Mark the source.** Every action you write has `"source": "ios"`.

## 3. Firestore layout

Times in `at` are local Taiwan wall time written as ISO-8601 without offset, e.g. `2026-12-17T08:20:00.000`. `day` is `yyyy-MM-dd` of that local time.

### `users/{uid}` — profile
| field | type | example |
|---|---|---|
| uid | string | `"Qm3x…"` (Firebase Auth uid) |
| nickname | string | `"Penny"` |
| baseline | string: `walk` `bus` `youbike` `scooter` `car` | `"scooter"` (what the student would use otherwise) |
| consented | bool | `true` (agreed to location/photo checks) |
| points | int | `55` (綠幣 balance) |
| streakDays | int | `3` |
| onLeaderboard | bool | `true` |
| friendCode | string, optional | `"K7P2QX"` (6 characters, iOS friends feature). Profiles are private, so friend lookup by code is not supported by the rules yet; both apps show demo friends labelled 示意. |

### `users/{uid}/actions/{id}` — one low-carbon action
| field | type | example |
|---|---|---|
| id | string | same as the document id, e.g. a UUID |
| kind | string: `walk` `bus` `container` `tumbler` | `"tumbler"` |
| at | string | `"2026-12-17T08:20:00.000"` |
| day | string | `"2026-12-17"` |
| verdict | string: `pass` `pending` `reject` | `"pass"` |
| confidence | number 0–1 | `0.92` |
| points | int | `15` (0 unless `pass`) |
| reason | string, zh-TW | `"偵測到自備環保杯"` |
| kgCo2eSaved | number or null | `0.06` for bus/walk, `null` for container and tumbler |
| source | string: `web` `ios` | `"ios"` |
| createdAt | server timestamp | `FieldValue.serverTimestamp()` |

### `users/{uid}/garden/state` — garden
Same model as the iOS app today: one garden map, owned decorations drawn at fixed spots, one active building.
| field | type | example |
|---|---|---|
| ownedDecorationIds | array of string | `["fern", "sakura", "cabin"]` |
| selectedBuildingId | string or null | `"cabin"` (one of `cabin` `greenhouse` `pavilion` `treehouse`) |
| spentPoints | int | `42` |

- Balance (可用綠幣) = `users/{uid}.points` − `spentPoints`. `points` is lifetime points earned.
- Land (土地) = `1 + points / 100` (integer division).
- Decoration ids, names, prices and map positions come from `assets/data/shop_items.json` in this repo. Both apps use that file, so copy it into the iOS bundle instead of hard-coding prices.
- Prices are the iOS prices ÷ 10, in points: fern 12, lavender 18, bluebell 22, hydrangea 26, sunflower 30, sakura 30, jasmine 36, ginkgo 42, fountain 50, maple 52, swing 65, cabin 80, greenhouse 100, pavilion 120, treehouse 140.
- Buying: check `balance >= price` and not already owned, then add the id, add the price to `spentPoints`, and select it if it is a building. Use a Firestore transaction.

### `leaderboard/{week}/entries/{uid}` — weekly ranking
`week` is the ISO week, e.g. `2026-W51`. Ranked by `actions` (passed actions this week), ties by nickname. **The iOS 排行 tab changes from monthly grams to this weekly ranking** (title 本週排行, values `N 次`).
| field | type | example |
|---|---|---|
| nickname | string | `"Penny"` |
| actions | int | `12` |
| points | int | `260` |
| updatedAt | server timestamp | |

Only write an entry when the profile has `onLeaderboard == true`.

### Security rules (already in `firestore.rules`)
- `users/{uid}` and everything under it: only that signed-in user can read or write.
- `leaderboard/{week}/entries/{uid}`: any signed-in user can read; only that user can write their own entry.

## 4. Points (the shared 綠幣)
| action | points when `pass` |
|---|---|
| walk | 20 |
| bus | 40 |
| own container | 15 |
| own tumbler | 15 |

- Daily cap: **200** points per student per local day, across both apps. Before awarding, sum today's `points` from `users/{uid}/actions where day == today`; award `min(points, 200 − sum)`.
- `pending` and `reject` give 0. Add the awarded points to `users/{uid}.points` with `FieldValue.increment(n)`.
- Numbers always come from code, never from Gemini.

## 5. Carbon factors (kg CO2e per passenger-km)
Source: 環境部產品碳足跡資訊網 CFP_P_02, version 2026-02-10. File: `assets/data/emission_factors.json`.
scooter 0.095 · bus 0.077 · car 0.115 · walk 0 · youbike 0.
Saved = (baseline factor − mode factor) × km, never below 0. Container and tumbler record no kilograms.

## 6. Photo verification (same as web)
1. Take the photo with the camera (no library picker).
2. Send it to Gemini through Firebase AI Logic (`FirebaseAI.firebaseAI(backend: .googleAI())`), `temperature: 0`, asking for JSON:
   `{ "reusable": bool, "objectType": "tumbler" | "food_container" | "disposable_cup" | "disposable_box" | "stop_sign" | "other", "stopName": string|null, "confidence": number, "reason": string (zh-TW) }`
   Use the same model name as the web build (ask the web team; it is set with `GEMINI_MODEL`).
3. Duplicate check: `POST https://ecogarden-demo.vercel.app/api/photo_hash` with `{"image_b64": "<base64 JPEG>", "recent": ["<hex>", …]}` → `{"hash": "<hex>", "duplicate": bool}`. The server keeps nothing. Store only the returned hash (field `recentPhotoHashes`, last 30, on `users/{uid}`), never the image. *(Endpoint ships in a later task of the web plan; until then skip this step.)*
4. Verdict from `confidence`: **≥ 0.80 pass**, **0.50–0.79 pending**, **< 0.50 reject**. A duplicate is `reject`. The object must be reusable and the right type (`tumbler` for tumbler, `food_container` for container).

## 7. Other endpoints
Base URL `https://ecogarden-demo.vercel.app`.
- `GET /api/health` — check that the backend is up.
- `POST /api/match_bus` — bus-ride check from GPS points *(later task)*.
- `POST /api/classify_trip` — walking detection *(later task)*.

## 8. Swift example: write an action
```swift
import FirebaseAuth
import FirebaseFirestore

func recordTumbler(confidence: Double, reason: String) async throws {
    guard let uid = Auth.auth().currentUser?.uid else { return }
    let db = Firestore.firestore()
    let user = db.collection("users").document(uid)
    let now = Date()
    let local = DateFormatter()
    local.locale = Locale(identifier: "en_US_POSIX")
    local.timeZone = TimeZone(identifier: "Asia/Taipei")
    local.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS"
    let dayFmt = DateFormatter()
    dayFmt.locale = local.locale; dayFmt.timeZone = local.timeZone
    dayFmt.dateFormat = "yyyy-MM-dd"
    let day = dayFmt.string(from: now)

    let verdict = confidence >= 0.80 ? "pass" : (confidence >= 0.50 ? "pending" : "reject")
    var points = verdict == "pass" ? 15 : 0
    if points > 0 {
        let today = try await user.collection("actions")
            .whereField("day", isEqualTo: day).getDocuments()
        let used = today.documents.reduce(0) { $0 + ($1["points"] as? Int ?? 0) }
        points = max(0, min(points, 200 - used))
    }

    let id = UUID().uuidString
    try await user.collection("actions").document(id).setData([
        "id": id, "kind": "tumbler",
        "at": local.string(from: now), "day": day,
        "verdict": verdict, "confidence": confidence,
        "points": points, "reason": reason,
        "kgCo2eSaved": NSNull(), "source": "ios",
        "createdAt": FieldValue.serverTimestamp(),
    ])
    if points > 0 {
        try await user.updateData(["points": FieldValue.increment(Int64(points))])
    }
}
```
