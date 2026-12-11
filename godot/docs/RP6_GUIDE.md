# RP6 安裝及操作指南 — Vindictus Karok 北方廢墟

## 目標設備

Retroid Pocket 6：Snapdragon 8 Gen 2、Adreno 740、Android 13、
ARM64-v8a、1920x1080。目標穩定 60 FPS，設有 30 FPS 效能模式。

## 安裝 APK（有 APK 後）

1. 在 RP6 開啟「設定 → 安全性 → 允許安裝不明來源應用程式」
   （或在檔案管理員安裝 APK 時按提示授權一次）。
2. 將 APK 傳到 RP6（USB / SD 卡 / 雲端硬碟）。
3. 在 RP6 用檔案管理員開啟 APK，按「安裝」。
4. 首次開啟時授權儲存權限（本機存檔用）。

## 操作

- 左搖桿：移動；右搖桿：鏡頭
- Y：輕擊；X：Smash / 重擊（輕擊次數不同，Smash 不同）
- B：閃避（有無敵幀）；L1：抓取投擲；R1：SP 爆發重擊
- L2：鎖定敵人；R2：奔跑；L3：重置鏡頭；R3：切換鎖定目標
- Start：暫停；A：互動 / 確認

## 副本流程

北方廢墟，三波：豺狼人 x2 → 豺狼射手 + 豺狼壯漢 → Boss 赤怒酋長。
Boss 三階段，留意迴旋（向側邊閃）、直劈（向側邊閃）、狂暴連擊。
破壞頭盔 / 肩甲後 Boss 受擊傷害 +25%。
通關後掉落裝備並自動本機存檔。

## 效能建議

- 先用「中」畫質、60 FPS 試玩；發熱或掉幀時轉「低」畫質或 30 FPS 模式。
- 長時間遊玩留意機身溫度，必要時休息散熱。

## 在有 Android SDK 的電腦上匯出 APK

1. 安裝 Godot 4.4.1 及對應 Export Templates。
2. 安裝 JDK 17 及 Android SDK（Command Line Tools、Platform 34、
   Build Tools 34.0.0），設定 `ANDROID_HOME`。
3. 在 Godot：專案 → 匯出 → Android，填寫簽署金鑰（自簽 debug 可用，
   發佈用固定金鑰，不可遺失，否則不能覆蓋安裝保留存檔）。
4. 匯出 ARM64 APK，傳到 RP6 安裝。

本環境的匯出狀態見 `TEST_REPORT.md`（未有 RP6 實機，實機測試未驗證）。
