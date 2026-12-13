# EcoGarden 設計規範（Demo 用）

設計依據：`design/reference/01_team_ui.jpg`（團隊原始設計，主要參考）、`02_transport_bus.png`（路線比較、公車核驗、行程完成）、`03_onboarding_shop.jpg`（初次設定、隱私、商店）、`04_missions_report_rewards.png`（每週任務卡片、月報告、店家好禮；Demo 只借用任務進度條與報告卡片樣式）。

## 1. 風格

溫暖、柔和、像手繪繪本的花園遊戲。米白背景、鼠尾草綠主色、白色圓角卡片、淡淡陰影。花園用等角視角（isometric）的可愛插畫。

## 2. 顏色（`lib/theme/tokens.dart` 的 `EcoColors`）

| 名稱 | 色碼 | 用途 |
|---|---|---|
| `background` | `#F3F1E8` | 頁面背景（米白） |
| `surface` | `#FBFAF5` | 卡片、手機畫面底色 |
| `primary` | `#7C8F5E` | 主要按鈕、選取中的頁籤、進度條 |
| `primaryDark` | `#4F6141` | 標題、圖示、深色文字強調 |
| `primarySoft` | `#E3E8D6` | 未選取頁籤、標籤底色、圖示底 |
| `text` | `#3E4436` | 內文 |
| `textMuted` | `#8A8F80` | 次要文字、說明 |
| `divider` | `#E6E2D6` | 分隔線、卡片邊框 |
| `blossom` | `#F2C4CF` | 花朵、櫻花等點綴 |
| `gold` | `#D9B04C` | 排行榜第一名、獎勵 |
| `danger` | `#C26B5A` | 驗證失敗、遲到 |

## 3. 字體與尺寸

- 中文與數字：Noto Sans TC（google_fonts）。標題 20/600，卡片標題 17/600，內文 15/400，說明 13/400。
- Logo「EcoGarden」：Noto Serif 26/500，左側加一片小葉子圖示。
- 點數顯示：`🍃 3,280`，千分位逗號。

## 4. 元件

- 卡片：圓角 20，白底 `surface`，陰影 `0 4 16 rgba(79,97,65,0.08)`，內距 16。
- 主要按鈕：高 52，圓角 26，`primary` 底、白字。次要按鈕：`primarySoft` 底、`primaryDark` 字。
- 頁籤（例如 月排行／總排名、裝飾／植物／建築／地景）：膠囊形，選取為 `primary` 底白字。
- 手機框：寬 390、高 844、圓角 44，上方狀態列顯示 `9:41`、訊號、Wi-Fi、電池。
- 底部導覽：首頁、任務、商店、我的（**不要**放「社群花園」）。
- 相機畫面：深色取景框、四個白色角框、提示膠囊、圓形快門。**不要放相簿按鈕**（參考圖左下的相簿圖示要拿掉）。照片左上疊時間與「示意位置」。
- 標籤 `示意`：小膠囊，`primarySoft` 底、`textMuted` 字，放在示意資料旁。
- 標籤 `離線模式`：同上樣式，AI 改用離線結果時出現。

## 5. 花園素材

需要透明背景 PNG，等角視角，柔和水彩風，跟參考圖一致。存到 `assets/garden/<id>.png`。可以用 ChatGPT 產生，每張一個物件：

> Isometric cute garden game asset, single object, transparent background, soft watercolor style, pastel colors matching sage green and cream palette, no text, no shadow outside the object: **[物件]**

| id | 物件 | 分類 | 價格 |
|---|---|---|---|
| `tree_koelreuteria` | 臺灣欒樹（黃花）Taiwan golden-rain tree with yellow flowers | 植物 | 60 |
| `tree_camphor` | 樟樹 camphor tree | 植物 | 60 |
| `tree_cherry` | 櫻花樹 pink cherry blossom tree | 植物 | 80 |
| `flower_hydrangea` | 繡球花叢 blue hydrangea bush | 植物 | 25 |
| `fence_wood` | 木柵欄 short wooden fence segment | 裝飾 | 15 |
| `bench` | 木長椅 wooden bench | 裝飾 | 30 |
| `lamp` | 路燈 garden street lamp | 裝飾 | 30 |
| `pond` | 小池塘 small round pond with lily pads | 地景 | 50 |
| `greenhouse` | 小溫室 small glass greenhouse | 建築 | 150 |
| `tile_grass` | 草地方塊 grass ground tile | 地景 | 0 |

找不到滿意的圖時，可用 kenney.nl 的 CC0 等角素材替代。

## 6. 畫面清單與參考

| 畫面 | 參考 |
|---|---|
| 登入、選交通方式、隱私說明 | 03 左、中 |
| 首頁花園 | 01 左上（行動按鈕改成 步行／搭公車／自備杯具） |
| 花園編輯、商店 | 01 第二張、03 右 |
| AI 路線比較 | 02 左（加上 YouBike 可借／可還、抵達時間模式） |
| 相機拍攝 | 01 第四、五張（拿掉相簿按鈕） |
| 公車核驗、行程完成 | 02 中、右 |
| 任務、成就 | 01 下排第三張（只留三個成就） |
| 排行榜 | 01 左下（改成每週、依行動次數） |
| 一天總結 | 新畫面，沿用卡片與點數樣式；可參考 04 中間的報告卡片 |

## 深色模式（Dark mode）

Added 2026-12-14. The Demo Control Panel has a 外觀 switch: 跟隨系統（default）/ 淺色 / 深色. Same token names as section 2, plus a few tokens that used to be hard-coded. Source of truth: `EcoPalette.light` / `EcoPalette.dark` in `lib/theme/tokens.dart`.

| Token | 淺色 | 深色 | Use |
|---|---|---|---|
| `background` | `#F3F1E8` | `#161913` | 頁面底色 |
| `surface` | `#FBFAF5` | `#21251D` | 卡片 |
| `primary` | `#7C8F5E` | `#A3B784` | 主色、主要按鈕 |
| `onPrimary` | `#FFFFFF` | `#1A2112` | 主要按鈕上的字 |
| `primaryDark` | `#4F6141` | `#D5DFC3` | 標題、強調（深色模式變淺） |
| `primarySoft` | `#E3E8D6` | `#323C28` | 次要按鈕、標籤底色 |
| `text` | `#3E4436` | `#E7E9E0` | 內文 |
| `textMuted` | `#8A8F80` | `#A0A596` | 說明文字 |
| `divider` | `#E6E2D6` | `#363C2F` | 分隔線 |
| `heart` | `#E0668A` | `#F08AA6` | 好友愛心 |
| `heroStart` / `heroEnd` | `#EDEBD4` / `#DBE0BF` | `#2B3122` / `#39432C` | 首頁主視覺漸層 |
| `glass` | white 56% | white 12% | 主視覺上的圓形底 |
| `frameBorder` | `#E9E5D8` | `#3A4033` | 手機外框 |

Shadows use `#4F6141` in light and black (3× alpha) in dark. Garden art (map and sprites) is the same in both modes.
