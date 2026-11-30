# PurpleKey — iOS 自訂鍵盤

## 專案內容
- `PurpleKey/`：主程式，新增/刪除自訂文字
- `PurpleKeyKeyboard/`：鍵盤擴充，快速插入及連續輸入
- App Group：`group.com.example.PurpleKey`

## 編譯需求
- macOS + Xcode（建議最新版）
- iOS 16.0+
- Apple Developer 帳號（免費個人簽名可在個人裝置測試；部分能力/簽名有效期依 Apple 規則）
- iPhone 與 Mac 使用同一 Apple ID 不是必要條件，但需安裝對應簽名的 App

## Xcode 專案建立
1. Xcode → File → New → Project → iOS App，Product Name 設為 `PurpleKey`，Interface 選 SwiftUI，Language 選 Swift。
2. 把本資料夾 `PurpleKey/PurpleKeyApp.swift` 加入主 App target；用本資料夾的 `Info.plist` 與 `PurpleKey.entitlements` 設定主 target。
3. File → New → Target → iOS → Custom Keyboard Extension，名稱 `PurpleKeyKeyboard`。
4. 將 `PurpleKeyKeyboard/KeyboardViewController.swift` 加入鍵盤 target；用該資料夾的 `Info.plist` 與 entitlements。
5. 在兩個 target 的 Signing & Capabilities 加入 App Groups，兩邊勾選同一個 `group.com.example.PurpleKey`。若尚未建立，先在 Apple Developer/App Groups 建立；免費帳號的可用能力依帳號與 Xcode 而異。
6. Bundle ID 可改成自己的唯一識別字串；若改 App Group，兩份 Swift 程式碼與兩份 entitlements 也要同步改。
7. 主 App target 的 Build Settings 設定 `INFOPLIST_FILE = PurpleKey/Info.plist`、`CODE_SIGN_ENTITLEMENTS = PurpleKey/PurpleKey.entitlements`。鍵盤 target 同樣指向 `PurpleKeyKeyboard/Info.plist` 與 `PurpleKeyKeyboard/PurpleKeyKeyboard.entitlements`。
8. 確認鍵盤 target 的 `Embed App Extensions` 已由 Xcode 自動加入主 App 的 Embed Foundation Extensions/PlugIns 階段。
9. 選主 App scheme，連接 iPhone，按 Run。

## iPhone 啟用
設定 → 一般 → 鍵盤 → 鍵盤 → 加入新鍵盤 → PurpleKey。
在任意文字欄位長按地球/表情符號鍵切換到 PurpleKey。

## 使用
1. 開啟 PurpleKey 主程式新增文字。
2. 切換到 PurpleKey 鍵盤，按「重新載入」。
3. 點文字卡片可立即插入一次。
4. 選取文字卡片後調整間隔與次數，按「開始連續輸入」。
5. 按暫停可暫停，按停止可停止並重置計數。

## iOS 限制與安全
- 第三方鍵盤不能替宿主 App 點擊發送/送出按鈕；必須由使用者自行確認發送。
- 鍵盤只在前景且系統允許時執行；iOS 可限制執行時間、排程與記憶體。
- 0.001 秒是設定下限，不代表實際能每 1ms 輸入；系統排程及 UI 更新會使實際間隔較長。
- `RequestsOpenAccess` 設為 true 是為了讓鍵盤可讀取 App Group 共用文字。使用者仍需在 iOS 設定中允許完整取用（若系統要求）。
- 請勿用於大量洗版、騷擾或違反平台規範的自動訊息。
