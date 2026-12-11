# CHANGELOG.md

## v0.1.1 — 2026-12-11 — 原型復用審查 + 推入 `-apk` repo 的 `godot/`

### 新增

- `docs/REUSE_FROM_PROTOTYPE.md`：完整復用審查（可復用 / 不可復用表）
- `src/models/chieftain_reference.gd`：赤怒酋長顏色、比例、巨槌、
  頭盔參考數據（由原型 `models.js` 改編，僅作參考數據，未複製 GLB）

### 改編（由原型 `combat.js` 來）

- Boss `spin`：前搖 0.60 → **0.77**，揮擊 0.25 → **0.17**，恢復 0.70 → **0.77**；
  360° 全周迴旋已與原型「決戰」版一致
- Boss `slam`：前搖 0.75 → **1.00**，揮擊 0.15 → **0.16**，恢復 0.80 → **1.09**
- 輸入緩衝：0.25 秒 → **0.20 秒**（原型 `combat.js`）
- 測試：`tests/test_combat.gd` 由 38 項加到 **44 項**，全部通過

### 未變

- 菲歐娜劍盾格擋、HTML/WebView 程式碼、靜態 GLB 沒有移植
- 卡魯模型仍是佔位膠囊 + 方柱；卡魯幾何需由零重建（原型無卡魯模型）
- RP6 實機、APK 匯出仍未驗證

## v0.1.0 — 2026-12-11 — Vertical Slice（卡魯先、淨係打副本）

### 新增

- Godot 4.4.1 專案，Mobile 渲染器，1920x1080，繁體中文 UI
- 數據驅動戰鬥架構：`AttackData`、`CharacterData`、`CombatSystem`
- 卡魯：輕擊 x1–4 → Smash 1–4、抓取投擲（L1）、SP 爆發（R1）、
  閃避無敵幀、耐力、輸入緩衝、打擊停頓、方向傷害
- 敵人：豺狼人、豺狼射手、豺狼壯漢
- Boss：赤怒酋長，三階段 + 部位破壞（頭盔、肩甲）
- 副本：北方廢墟，三波，通關掉落 + 本機存檔
- RP6 手掣對應、搖桿死區、鏡頭靈敏度、震動、畫質、60/30 FPS 設定
- Headless 測試：`tests/test_combat.gd`（38 項）、
  `tests/test_integration.gd`（19 項）

### 修正

- `Input.get_joypad_axis()` 在 Godot 4.4 不是靜態函數，改用
  `Input.get_vector()` + 專用 `camera_left/right/up/down` 動作

### 已知限制

- 佔位模型，未有最終美術
- RP6 實機、手掣實測未驗證
- Android APK 匯出進行中，見 `TEST_REPORT.md`
