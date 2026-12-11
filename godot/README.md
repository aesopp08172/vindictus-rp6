# Vindictus Karok — 北方廢墟 (Vertical Slice)

卡魯單人副本動作 RPG 垂直切片，Godot 4.4.1，GDScript，目標 Retroid Pocket 6。

**範圍（已確認 2026-12-11）：卡魯先、淨係打副本。**
不做：利斯塔 / 菲歐娜先、城鎮、任務中心、裝備升級城鎮循環、28 職業。

## 玩法

- 第三人稱 3D，左搖桿移動、右搖桿鏡頭
- 普攻 x1–4 → 不同 Smash（一段至四段重擊）
- 抓取投擲（L1）、SP 爆發重擊（R1）、閃避無敵幀、耐力管理、輸入緩衝、打擊停頓
- 卡魯沒有盾牌格擋；L1 是抓取，不是菲歐娜的盾
- 副本：北方廢墟，三波
  - 第一波：豺狼人 x2
  - 第二波：豺狼射手、豺狼壯漢
  - 第三波 Boss：赤怒酋長（三階段：迴旋 / 直劈+衝鋒 / 狂暴連擊，可破壞頭盔、肩甲）
- 通關掉落裝備（簡單掉落表），本機存檔 `user://save.json`
- 完全離線，無抽卡、無體力限制、無付費商城、無強制連線

## 手掣（RP6，全部可於設定改鍵）

| 按鍵 | 動作 |
|---|---|
| 左搖桿 | 移動 |
| 右搖桿 | 鏡頭 |
| Y | 輕擊 |
| X | Smash / 重擊 |
| B | 閃避 |
| A | 互動 / 確認 |
| L1 | 抓取 |
| R1 | SP 技 |
| L2 | 鎖定敵人 |
| R2 | 奔跑 |
| L3 | 重置鏡頭 |
| R3 | 切換鎖定目標 |
| 十字鍵 | 道具 / 快捷技能（預留） |
| Start | 暫停 |
| Select | 角色 / 裝備介面（預留） |

鍵盤後備：WASD 移動、J 輕擊、K 重擊、Space 閃避、L 抓取、R SP、Q 鎖定、E 互動、Esc 暫停。

## 執行

需要 Godot 4.4.1：

```sh
godot --path .            # 編輯器 / 執行
godot --headless --path . --import
godot --headless --path . -s tests/test_combat.gd
godot --headless --path . -s tests/test_integration.gd
```

Android 匯出見 `docs/RP6_GUIDE.md`。

## 架構

數據驅動：`src/combat/attack_data.gd` / `character_data.gd` 定義招式與角色，
`src/combat/combat_system.gd` 是純計算（可單元測試），
`src/characters/karok_data.gd` 集中卡魯、敵人、Boss 全部數值。
新職業只需加一份 `CharacterData`，不用重寫戰鬥核心。

## 美術 / 法律

全部模型為程式生成的佔位模型（膠囊、方柱、石牆），清楚標記為佔位，
不是最終美術。**沒有使用 Nexon 原版模型、貼圖、音樂或專有資產。**
GDQuest 第三人稱控制器只作參考：程式碼 MIT，美術 CC-BY-NC-SA 4.0，
本專案沒有複製其美術資產。詳見 `ASSET_LICENSES.md`。

## 原型復用（v0.1.1，2026-12-11）

本專案已推入 `aesopp08172/-apk` 的 `godot/` 目錄，與原 HTML/JS 原型
共存。復用審查見 `docs/REUSE_FROM_PROTOTYPE.md`：Boss 迴旋 / 下砸的
前搖、揮擊、恢復時間、360° 迴旋、輸入緩衝 0.20 秒、閃避無敵幀、
Smash 連技規則、存檔形狀（通關次數、最佳時間）及赤怒酋長的顏色 /
比例參考數據，均由原型的 `combat.js` / `models.js` 改編而來（已按
Godot 的 320 HP / 600 HP 及 3D 米制重新縮放）。菲歐娜劍盾格擋、
HTML/WebView 程式碼及靜態無骨架 GLB **沒有**移植——卡魯沒有盾，
GLB 亦不能直接用作 Godot 動畫角色；卡魯模型需由零重建。
