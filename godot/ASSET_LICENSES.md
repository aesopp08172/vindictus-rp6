# ASSET_LICENSES.md

## 本專案自有資產

- 全部程式碼（GDScript、場景、設定）：本專案原創。
- 全部模型：程式生成的佔位模型（膠囊、方柱、圓柱、石牆），
  以 Godot 內置 Mesh（`CapsuleMesh` / `BoxMesh` / `CylinderMesh`）建立，
  不是最終美術，標記為佔位。
- UI 文字：繁體中文自寫。

## 第三方參考（沒有複製資產）

| 來源 | 用途 | 授權 | 備註 |
|---|---|---|---|
| Godot Engine 4.4.1 | 引擎 | MIT | — |
| GDQuest `godot-4-3d-third-person-controller`（https://github.com/gdquest-demos/godot-4-3d-third-person-controller） | 第三人稱控制器寫法參考 | 程式碼 MIT；美術資產 CC-BY-NC-SA 4.0 | 只參考控制器邏輯（移動、鏡頭、SpringArm 思路），**沒有複製其程式碼檔案或美術資產**。本專案控制器為自寫。2026-12-11 查核：GitHub README 寫明雙授權，程式碼 MIT、美術 CC-BY-NC-SA 4.0。 |
| GDQuest Open 3D Mannequin | 未使用 | 程式碼 MIT；模型 CC-BY-4.0 | 列作備選佔位角色，未採用。 |

## 明確不使用的資產

- Nexon《瑪奇英雄傳 / Mabinogi Heroes / Vindictus》原版模型、貼圖、
  音樂、音效、程式碼及其他專有資產：**一概沒有提取或使用**。
  本專案的角色、招式名稱（如卡魯、赤怒酋長、北方廢墟）是
  致敬原版設定的自製重建，模型與數值均為原創 / 程序生成。
