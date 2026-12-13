# Eco Garden iOS — connect to the shared backend

Follow these steps in order. When you finish, the iOS app and the web demo share the same accounts, 綠幣, actions, garden and leaderboard.

- Firebase project: `ecogarden-eac63`
- iOS bundle id: `com.skylarpo.ecogarden`
- Web demo: https://ecogarden-demo.vercel.app

---

## Step 1 — Get access
1. Accept the Firebase invitation email for project `ecogarden-eac63`. You'll have **Editor** access.
2. Open https://console.firebase.google.com/project/ecogarden-eac63/settings/general, scroll to **Your apps**, select the iOS app `com.skylarpo.ecogarden`, and click **Download GoogleService-Info.plist**.

## Step 2 — Add Firebase to Xcode
1. Open `Eco Garden.xcodeproj`.
2. **File → Add Package Dependencies…**, paste `https://github.com/firebase/firebase-ios-sdk`, then **Add Package**. Tick these products for the `Eco Garden` target:
   - `FirebaseCore`
   - `FirebaseAuth`
   - `FirebaseFirestore`
   - `FirebaseAI`
3. **File → Add Package Dependencies…** again, paste `https://github.com/google/GoogleSignIn-iOS`, then **Add Package**. Tick `GoogleSignIn` and `GoogleSignInSwift`.
4. Drag `GoogleService-Info.plist` into the `Eco Garden` folder in Xcode. Tick **Copy items if needed** and the `Eco Garden` target.

## Step 3 — Project settings
1. Select the target → **Info** → **URL Types** → **+**. In **URL Schemes**, paste the `REVERSED_CLIENT_ID` value from `GoogleService-Info.plist` (it starts with `com.googleusercontent.apps.`).
2. Select the target → **Signing & Capabilities**. If **App Sandbox** is listed (macOS destination), tick **Outgoing Connections (Client)**.
3. Build once (⌘B) to check that the packages resolve.

## Step 4 — Start Firebase
Replace the app entry file with:

```swift
import SwiftUI
import SwiftData
import FirebaseCore
import GoogleSignIn

@main
struct EcoGardenApp: App {
    init() { FirebaseApp.configure() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .onOpenURL { GIDSignIn.sharedInstance.handle($0) }
        }
        .modelContainer(for: CarbonRecord.self) // keep only if you still use it as a cache
    }
}
```

## Step 5 — Sign in with Google
Both apps must use **Google sign-in**. With Google, the same student gets the same account on the phone and on the web. Anonymous sign-in creates a different account on each device.

Create `AuthGate.swift`:

```swift
import SwiftUI
import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import GoogleSignInSwift

@MainActor
final class Session: ObservableObject {
    @Published var uid: String? = Auth.auth().currentUser?.uid

    func signInWithGoogle() async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID,
              let root = UIApplication.shared.connectedScenes
                .compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController }).first
        else { return }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: root)
        guard let idToken = result.user.idToken?.tokenString else { return }
        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken, accessToken: result.user.accessToken.tokenString)
        let user = try await Auth.auth().signIn(with: credential).user
        uid = user.uid
        try await Store.shared.ensureProfile(uid: user.uid, nickname: user.displayName ?? "綠色小樹")
    }
}

struct RootView: View {
    @StateObject private var session = Session()

    var body: some View {
        if session.uid == nil {
            VStack(spacing: 16) {
                Text("Eco Garden").font(.largeTitle.weight(.semibold))
                GoogleSignInButton { Task { try? await session.signInWithGoogle() } }
                    .frame(width: 260)
            }
        } else {
            MainTabView()
        }
    }
}
```

## Step 6 — Database layout
Move everything stored in SwiftData (`CarbonRecord`) and `@AppStorage` (`spentGrams`, `ownedDecorationIDs`, `selectedBuildingID`) into these Firestore documents. Use exactly these field names, because the web demo reads the same documents.

### `users/{uid}` — profile
| field | type | example |
|---|---|---|
| uid | string | Firebase Auth uid |
| nickname | string | `"Penny"` |
| baseline | string: `walk` `bus` `youbike` `scooter` `car` | `"scooter"` |
| consented | bool | `true` |
| points | int | `90` (lifetime 綠幣 earned, never goes down) |
| streakDays | int | `0` |
| onLeaderboard | bool | `true` |
| friendCode | string | `"K7P2QX"` (6 characters) |

### `users/{uid}/actions/{id}` — one action
| field | type | example |
|---|---|---|
| id | string | same as the document id (UUID) |
| kind | string: `walk` `bus` `container` `tumbler` | `"tumbler"` |
| at | string, Taiwan local time, no offset | `"2026-12-17T08:20:00.000"` |
| day | string | `"2026-12-17"` |
| verdict | string: `pass` `pending` `reject` | `"pass"` |
| confidence | number 0–1 | `0.92` |
| points | int | `15` (0 unless `pass`) |
| reason | string (zh-TW) | `"偵測到自備環保杯"` |
| kgCo2eSaved | number or null | `null` for cup and container |
| source | string | always `"ios"` from this app |
| createdAt | server timestamp | `FieldValue.serverTimestamp()` |

Action names: 環保杯 = `tumbler`, 環保餐盒 = `container`, 搭公車 = `bus`.

### `users/{uid}/garden/state` — garden
| field | type | example |
|---|---|---|
| ownedDecorationIds | array of string | `["fern", "sakura", "cabin"]` |
| selectedBuildingId | string or null | `"cabin"` |
| spentPoints | int | `42` |

### `leaderboard/{week}/entries/{uid}` — weekly ranking
`week` is the ISO week, for example `2026-W51`.
| field | type | example |
|---|---|---|
| nickname | string | `"Penny"` |
| actions | int | `12` (actions with verdict `pass` this week) |
| points | int | `260` |
| updatedAt | server timestamp | |

### Access rules (already deployed)
- You can read and write only your own `users/{uid}` and everything under it.
- Any signed-in user can read the leaderboard, but can write only their own entry.

## Step 7 — Change 綠幣 from grams to points
1. 綠幣 are now **points**, not grams:

   | action | points when verified |
   |---|---|
   | 環保杯 (`tumbler`) | 15 |
   | 環保餐盒 (`container`) | 15 |
   | 搭公車 (`bus`) | 40 |
   | 步行 (`walk`) | 20 |

2. **Daily cap: 200 points** per student per day, counting both apps together. Before awarding, add up `points` from today's actions and award `min(points, 200 − todayTotal)`.
3. Update `EcoAction.shortImpact`: `拍照獲得 15 綠幣`, `拍照獲得 15 綠幣`, `驗證後獲得 40 綠幣`.
4. Remove the bus distance stepper and the 汽車/機車 picker from `CaptureView`. Bus points are given only after the ride is verified (Step 9).
5. You can still show kg CO₂e saved as a statistic, using these factors (kg CO₂e per passenger-km, source: 環境部產品碳足跡資訊網, 2026-02-10): scooter 0.095, bus 0.077, car 0.115, walk 0. Saved = (baseline − bus) × km, never below 0.

## Step 8 — Garden and shop in points
1. Use these prices (the old gram prices ÷ 10):

   | id | name | price |
   |---|---|---|
   | fern | 蕨類小叢 | 12 |
   | lavender | 薰衣草叢 | 18 |
   | bluebell | 風鈴草花叢 | 22 |
   | hydrangea | 繡球花圃 | 26 |
   | sunflower | 向日葵花圃 | 30 |
   | sakura | 櫻花樹 | 30 |
   | jasmine | 茉莉花叢 | 36 |
   | ginkgo | 銀杏小樹 | 42 |
   | fountain | 噴水池 | 50 |
   | maple | 迷你楓樹 | 52 |
   | swing | 花藤盪鞦韆 | 65 |
   | cabin | 小木屋 | 80 |
   | greenhouse | 玻璃花房 | 100 |
   | pavilion | 日式庭園亭 | 120 |
   | treehouse | 森林樹屋 | 140 |

2. **可用綠幣 (balance)** = `users/{uid}.points` − `garden/state.spentPoints`.
3. **土地 (land)** = `1 + points / 100` (integer division).
4. Keep the decoration ids, names, art and positions you have now.
5. Buy inside a transaction:

```swift
func buy(_ item: Decoration, isBuilding: Bool) async throws {
    let db = Firestore.firestore()
    let user = db.collection("users").document(uid)
    let garden = user.collection("garden").document("state")
    _ = try await db.runTransaction { tx, errorPointer in
        do {
            let points = try tx.getDocument(user).data()?["points"] as? Int ?? 0
            let g = try tx.getDocument(garden).data() ?? [:]
            let spent = g["spentPoints"] as? Int ?? 0
            var owned = g["ownedDecorationIds"] as? [String] ?? []
            let price = Int(item.price)
            guard !owned.contains(item.id), points - spent >= price else { return nil }
            owned.append(item.id)
            var update: [String: Any] = ["ownedDecorationIds": owned, "spentPoints": spent + price]
            if isBuilding { update["selectedBuildingId"] = item.id }
            tx.setData(update, forDocument: garden, merge: true)
        } catch { errorPointer?.pointee = error as NSError }
        return nil
    }
}
```

## Step 9 — Verify photos before awarding points
Keep the camera-only capture. Never open the photo library, and never upload or save the photo itself.

1. Send the photo to Gemini through Firebase AI Logic:

```swift
import FirebaseAI

let model = FirebaseAI.firebaseAI(backend: .googleAI()).generativeModel(
    modelName: GEMINI_MODEL,   // use the same model name as the web demo
    generationConfig: GenerationConfig(
        temperature: 0,
        responseMIMEType: "application/json",
        responseSchema: .object(properties: [
            "reusable": .boolean(),
            "objectType": .enumeration(values: ["tumbler", "food_container", "disposable_cup",
                                                "disposable_box", "stop_sign", "other"]),
            "stopName": .string(nullable: true),
            "confidence": .float(),
            "reason": .string(),
        ])
    )
)

let prompt = "判斷照片中是否為可重複使用的環保杯或環保餐盒。reason 用繁體中文，20 字以內。"
let response = try await model.generateContent(image, prompt)   // image: UIImage from the camera
// Decode response.text as JSON.
```

2. Decide the result from `confidence`:
   - **≥ 0.80**: `pass`, points awarded
   - **0.50 – 0.79**: `pending`, 0 points
   - **< 0.50**: `reject`, 0 points
   - Also `reject` if `reusable` is false, or if `objectType` doesn't match: 環保杯 needs `tumbler`, 環保餐盒 needs `food_container`.
3. **Duplicate check** (once the endpoint is live): `POST https://ecogarden-demo.vercel.app/api/photo_hash` with body `{"image_b64": "<base64 JPEG>", "recent": [<last 30 hashes>]}`. The response is `{"hash": "...", "duplicate": true|false}`. If `duplicate` is true, `reject`. Save only `hash` in `users/{uid}.recentPhotoHashes` (keep the last 30). Until the endpoint responds, skip this step.
4. Show the result in `CaptureFeedbackCard`: `驗證通過 +15 綠幣`, `待確認`, or `未通過：<reason>`.

## Step 10 — Save an action
Call this after Step 9:

```swift
import FirebaseAuth
import FirebaseFirestore

func saveAction(kind: String, verdict: String, confidence: Double,
                basePoints: Int, reason: String, kgSaved: Double?) async throws {
    guard let uid = Auth.auth().currentUser?.uid else { return }
    let user = Firestore.firestore().collection("users").document(uid)
    let now = Date()
    let tz = TimeZone(identifier: "Asia/Taipei")!
    let at = DateFormatter(); at.locale = Locale(identifier: "en_US_POSIX"); at.timeZone = tz
    at.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS"
    let d = DateFormatter(); d.locale = at.locale; d.timeZone = tz; d.dateFormat = "yyyy-MM-dd"
    let day = d.string(from: now)

    var points = verdict == "pass" ? basePoints : 0
    if points > 0 {
        let today = try await user.collection("actions").whereField("day", isEqualTo: day).getDocuments()
        let used = today.documents.reduce(0) { $0 + ($1["points"] as? Int ?? 0) }
        points = max(0, min(points, 200 - used))
    }

    let id = UUID().uuidString
    try await user.collection("actions").document(id).setData([
        "id": id, "kind": kind, "at": at.string(from: now), "day": day,
        "verdict": verdict, "confidence": confidence, "points": points,
        "reason": reason, "kgCo2eSaved": kgSaved as Any? ?? NSNull(),
        "source": "ios", "createdAt": FieldValue.serverTimestamp(),
    ])
    if points > 0 {
        try await user.updateData(["points": FieldValue.increment(Int64(points))])
    }
}
```

`ensureProfile` (used in Step 5) creates the profile only if it doesn't exist yet:

```swift
final class Store {
    static let shared = Store()
    func ensureProfile(uid: String, nickname: String) async throws {
        let ref = Firestore.firestore().collection("users").document(uid)
        if try await ref.getDocument().exists { return }
        let chars = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        try await ref.setData([
            "uid": uid, "nickname": nickname, "baseline": "scooter", "consented": true,
            "points": 0, "streakDays": 0, "onLeaderboard": true,
            "friendCode": String((0..<6).map { _ in chars.randomElement()! }),
        ])
    }
}
```

## Step 11 — Ranking tab
1. Change the title from `本月排行` to `本週排行`.
2. Rank by `actions` (passed actions this week), not grams. Show values as `N 次`.
3. After each `pass`, update your own entry in `leaderboard/{week}/entries/{uid}` (`actions` +1, `points`, `nickname`, `updatedAt`). Only do this if the profile has `onLeaderboard == true`.
4. Read the week's entries with `leaderboard/{week}/entries` ordered by `actions` descending.
5. Week key:

```swift
func weekKey(_ date: Date = .now) -> String {
    var cal = Calendar(identifier: .iso8601); cal.timeZone = TimeZone(identifier: "Asia/Taipei")!
    let c = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
    return String(format: "%04d-W%02d", c.yearForWeekOfYear!, c.weekOfYear!)
}
```

## Step 12 — Friends tab
Keep the friends tab as it is, with demo data, and add a small `示意` label to it. Profiles are private, so looking up other students by friend code isn't supported yet. Show your own code from `users/{uid}.friendCode`.

## Step 13 — Test it
1. Run the app, sign in with Google, take a photo of a reusable cup.
2. Open https://console.firebase.google.com/project/ecogarden-eac63/firestore and check:
   - `users/<your uid>` exists, and `points` went up by 15.
   - `users/<your uid>/actions/<id>` has `"source": "ios"`.
3. Buy 蕨類小叢 in 商店. Check that `garden/state` shows `ownedDecorationIds: ["fern"]` and `spentPoints: 12`.
4. Open https://ecogarden-demo.vercel.app and sign in with the **same Google account**. The same points and garden show up there.
