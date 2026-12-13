# Eco Garden iOS — 連接共用後端

請依序完成以下步驟。完成後，iOS App 與網頁 Demo 會共用同一組帳號、綠幣、行動紀錄、花園與排行榜。

- Firebase 專案：`ecogarden-eac63`
- iOS Bundle ID：`com.skylarpo.ecogarden`
- 網頁 Demo：https://ecogarden-demo.vercel.app

---

## 步驟 1 — 取得權限
1. 接受 Firebase 專案 `ecogarden-eac63` 的邀請信，你會取得**編輯者（Editor）**權限。
2. 開啟 https://console.firebase.google.com/project/ecogarden-eac63/settings/general ，往下捲到**你的應用程式（Your apps）**，選擇 iOS 應用程式 `com.skylarpo.ecogarden`，點**下載 GoogleService-Info.plist**。

## 步驟 2 — 在 Xcode 加入 Firebase
1. 開啟 `Eco Garden.xcodeproj`。
2. 選 **File → Add Package Dependencies…**，貼上 `https://github.com/firebase/firebase-ios-sdk`，按 **Add Package**。為 `Eco Garden` target 勾選以下項目：
   - `FirebaseCore`
   - `FirebaseAuth`
   - `FirebaseFirestore`
   - `FirebaseAI`
3. 再選一次 **File → Add Package Dependencies…**，貼上 `https://github.com/google/GoogleSignIn-iOS`，按 **Add Package**，勾選 `GoogleSignIn` 與 `GoogleSignInSwift`。
4. 把 `GoogleService-Info.plist` 拖進 Xcode 的 `Eco Garden` 資料夾，勾選 **Copy items if needed** 與 `Eco Garden` target。

## 步驟 3 — 專案設定
1. 選 target → **Info** → **URL Types** → **+**，在 **URL Schemes** 貼上 `GoogleService-Info.plist` 裡 `REVERSED_CLIENT_ID` 的值（開頭是 `com.googleusercontent.apps.`）。
2. 選 target → **Signing & Capabilities**。如果有 **App Sandbox**（macOS 目標），勾選 **Outgoing Connections (Client)**。
3. 按 ⌘B 建置一次，確認套件都能正常載入。

## 步驟 4 — 啟動 Firebase
把 App 進入點檔案改成：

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
        .modelContainer(for: CarbonRecord.self) // 若仍用 SwiftData 當快取才保留
    }
}
```

## 步驟 5 — 使用 Google 登入
兩個 App 都必須使用 **Google 登入**。用 Google 登入時，同一位學生在手機和網頁上是同一個帳號；匿名登入則每台裝置都會產生不同的帳號。

新增 `AuthGate.swift`：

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

## 步驟 6 — 資料庫結構
把原本存在 SwiftData（`CarbonRecord`）和 `@AppStorage`（`spentGrams`、`ownedDecorationIDs`、`selectedBuildingID`）的資料搬到下列 Firestore 文件。欄位名稱請完全照抄，因為網頁 Demo 讀的是同一份文件。

### `users/{uid}` — 個人資料
| 欄位 | 型別 | 範例 |
|---|---|---|
| uid | string | Firebase Auth uid |
| nickname | string | `"Penny"` |
| baseline | string：`walk` `bus` `youbike` `scooter` `car` | `"scooter"` |
| consented | bool | `true` |
| points | int | `90`（累計獲得的綠幣，只增不減） |
| streakDays | int | `0` |
| onLeaderboard | bool | `true` |
| friendCode | string | `"K7P2QX"`（6 個字元） |

### `users/{uid}/actions/{id}` — 一筆行動
| 欄位 | 型別 | 範例 |
|---|---|---|
| id | string | 與文件 ID 相同（UUID） |
| kind | string：`walk` `bus` `container` `tumbler` | `"tumbler"` |
| at | string，台灣當地時間，不含時區 | `"2026-12-17T08:20:00.000"` |
| day | string | `"2026-12-17"` |
| verdict | string：`pass` `pending` `reject` | `"pass"` |
| confidence | number，0–1 | `0.92` |
| points | int | `15`（非 `pass` 時為 0） |
| reason | string（繁體中文） | `"偵測到自備環保杯"` |
| kgCo2eSaved | number 或 null | 環保杯、環保餐盒為 `null` |
| source | string | 這個 App 一律寫 `"ios"` |
| createdAt | 伺服器時間戳記 | `FieldValue.serverTimestamp()` |

行動名稱對照：環保杯 = `tumbler`，環保餐盒 = `container`，搭公車 = `bus`。

### `users/{uid}/garden/state` — 花園
| 欄位 | 型別 | 範例 |
|---|---|---|
| ownedDecorationIds | string 陣列 | `["fern", "sakura", "cabin"]` |
| selectedBuildingId | string 或 null | `"cabin"` |
| spentPoints | int | `42` |

### `leaderboard/{week}/entries/{uid}` — 每週排行
`week` 是 ISO 週次，例如 `2026-W51`。
| 欄位 | 型別 | 範例 |
|---|---|---|
| nickname | string | `"Penny"` |
| actions | int | `12`（本週 verdict 為 `pass` 的行動數） |
| points | int | `260` |
| updatedAt | 伺服器時間戳記 | |

### 存取規則（已部署）
- 只能讀寫自己的 `users/{uid}` 以及底下的所有資料。
- 登入的使用者都能讀取排行榜，但只能寫入自己的那一筆。

## 步驟 7 — 綠幣從公克改成點數
1. 綠幣現在是**點數**，不再是公克：

   | 行動 | 驗證通過可得點數 |
   |---|---|
   | 環保杯（`tumbler`） | 15 |
   | 環保餐盒（`container`） | 15 |
   | 搭公車（`bus`） | 40 |
   | 步行（`walk`） | 20 |

2. **每日上限 200 點**：每位學生每天最多 200 點，兩個 App 合併計算。給點前先加總今天所有行動的 `points`，實際給 `min(點數, 200 − 今日總和)`。
3. 修改 `EcoAction.shortImpact`：`拍照獲得 15 綠幣`、`拍照獲得 15 綠幣`、`驗證後獲得 40 綠幣`。
4. 從 `CaptureView` 移除搭乘距離的 Stepper 和汽車／機車選擇器。公車點數只在搭乘驗證通過後才給（見步驟 9）。
5. 仍可把減碳量（kg CO₂e）當作統計資料顯示，請使用以下係數（每人公里 kg CO₂e，來源：環境部產品碳足跡資訊網，2026-02-10）：機車 0.095、公車 0.077、汽車 0.115、步行 0。減碳量 = (基準運具 − 公車) × 公里數，最小為 0。

## 步驟 8 — 花園與商店改用點數
1. 使用以下價格（原本的公克價格 ÷ 10）：

   | id | 名稱 | 價格 |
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

2. **可用綠幣** = `users/{uid}.points` − `garden/state.spentPoints`。
3. **土地** = `1 + points / 100`（整數除法）。
4. 裝飾的 id、名稱、圖片和擺放位置維持現狀。
5. 購買時使用 transaction：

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

## 步驟 9 — 給點前先驗證照片
維持「只用相機拍照」。不要開啟相簿，也不要上傳或儲存照片本身。

1. 透過 Firebase AI Logic 把照片送給 Gemini：

```swift
import FirebaseAI

let model = FirebaseAI.firebaseAI(backend: .googleAI()).generativeModel(
    modelName: GEMINI_MODEL,   // 使用與網頁 Demo 相同的模型名稱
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
let response = try await model.generateContent(image, prompt)   // image：相機拍到的 UIImage
// 把 response.text 解析成 JSON。
```

2. 依 `confidence` 判定結果：
   - **≥ 0.80**：`pass`，給點
   - **0.50 – 0.79**：`pending`，0 點
   - **< 0.50**：`reject`，0 點
   - 若 `reusable` 為 false，或 `objectType` 不符，也判定為 `reject`：環保杯需要 `tumbler`，環保餐盒需要 `food_container`。
3. **重複照片檢查**（端點上線後才做）：`POST https://ecogarden-demo.vercel.app/api/photo_hash`，內容為 `{"image_b64": "<base64 JPEG>", "recent": [<最近 30 個 hash>]}`，回傳 `{"hash": "...", "duplicate": true|false}`。若 `duplicate` 為 true，判定為 `reject`。只把 `hash` 存進 `users/{uid}.recentPhotoHashes`（保留最近 30 個）。端點還沒有回應之前，先跳過這一步。
4. 在 `CaptureFeedbackCard` 顯示結果：`驗證通過 +15 綠幣`、`待確認`，或 `未通過：<reason>`。

## 步驟 10 — 儲存行動
完成步驟 9 後呼叫：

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

`ensureProfile`（步驟 5 有用到）只在個人資料還不存在時建立：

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

## 步驟 11 — 排行分頁
1. 標題從 `本月排行` 改成 `本週排行`。
2. 依 `actions`（本週驗證通過的行動數）排名，不再用公克。數值顯示為 `N 次`。
3. 每次 `pass` 後，更新自己在 `leaderboard/{week}/entries/{uid}` 的資料（`actions` +1、`points`、`nickname`、`updatedAt`）。只有個人資料的 `onLeaderboard == true` 時才更新。
4. 讀取 `leaderboard/{week}/entries`，依 `actions` 由大到小排序。
5. 週次計算：

```swift
func weekKey(_ date: Date = .now) -> String {
    var cal = Calendar(identifier: .iso8601); cal.timeZone = TimeZone(identifier: "Asia/Taipei")!
    let c = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
    return String(format: "%04d-W%02d", c.yearForWeekOfYear!, c.weekOfYear!)
}
```

## 步驟 12 — 好友分頁
好友分頁維持現在的示範資料，並加上一個小小的 `示意` 標籤。個人資料是私密的，所以目前還不支援用好友代碼查詢其他同學。顯示自己的代碼時，讀取 `users/{uid}.friendCode`。

## 步驟 13 — 測試
1. 執行 App，用 Google 登入，拍一張環保杯的照片。
2. 開啟 https://console.firebase.google.com/project/ecogarden-eac63/firestore ，確認：
   - `users/<你的 uid>` 存在，而且 `points` 增加了 15。
   - `users/<你的 uid>/actions/<id>` 裡有 `"source": "ios"`。
3. 到商店購買蕨類小叢，確認 `garden/state` 顯示 `ownedDecorationIds: ["fern"]` 與 `spentPoints: 12`。
4. 開啟 https://ecogarden-demo.vercel.app ，用**同一個 Google 帳號**登入，應該會看到相同的點數和花園。
