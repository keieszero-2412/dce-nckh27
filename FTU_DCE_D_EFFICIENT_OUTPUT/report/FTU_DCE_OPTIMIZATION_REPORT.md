# FTU DCE OPTIMIZATION REPORT — P1 & P2 COMPARISON

- **Date:** `2026-11-16`
- **Contract:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`, Section VII.3)
- **Source Script:** [FTU_DCE_DESIGN.R](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN.R)
- **Full Comparison Data:** [FTU_DCE_DESIGN_COMPARISON.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN_COMPARISON.csv)
- **Status:** `PASS`

---

## 1. CANDIDATE DESIGN SUMMARY (P1 vs. P2)

Thuật toán **Labeled Bayesian Modified Fedorov** (cập nhật gia tăng `O(1)` trên mỗi hoán đổi, `4` starting designs, `30` Halton draws trong lưới so sánh, seed gốc `20261115`) đã tối ưu 6 quy mô (`18, 24, 30, 36, 42, 48` choice sets) và 15 cấu hình blocking cho mỗi kịch bản giá xe xăng mới (**P1**: `29/55/124` triệu; **P2**: `25/40/55/98` triệu).

### Kịch bản P1 (`246` candidate profiles)
| Total Sets | Blocks × Tasks/Resp | Rank | Min Eig | Cond Num | `DB-Error` | `D-Error (Null)` | `D-Eff (%)` | Balance | Duplicates |
| :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| `18` | `3 × 6` | `10/10` | `0.0395` | `1597.35` | `0.610418` | `0.469764` | `36.96%` | `0.6918` | `0` |
| `24` | `3 × 8` | `10/10` | `0.0596` | `1264.21` | `0.452838` | `0.353833` | `49.82%` | `0.6264` | `0` |
| **`30`** | **`5 × 6`** | **`10/10`** | **`0.0686`** | **`1441.83`** | **`0.362047`** | **`0.280289`** | **`62.31%`** | **`0.7259`** | **`0`** |
| `36` | `6 × 6` | `10/10` | `0.0826` | `1465.57` | `0.301667` | `0.236491` | `74.78%` | `0.5802` | `2` |
| `42` | `6 × 7` | `10/10` | `0.0969` | `1425.07` | `0.258126` | `0.201444` | `87.40%` | `0.6514` | `3` |
| `48` | `6 × 8` | `10/10` | `0.1170` | `1389.96` | `0.225592` | `0.175351` | `100.00%` | `0.6715` | `1` |

### Kịch bản P2 (`273` candidate profiles)
| Total Sets | Blocks × Tasks/Resp | Rank | Min Eig | Cond Num | `DB-Error` | `D-Error (Null)` | `D-Eff (%)` | Balance | Duplicates |
| :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| **`18`** | **`3 × 6`** | **`10/10`** | **`0.0461`** | **`1241.57`** | **`0.593758`** | **`0.485688`** | **`37.14%`** | **`0.6060`** | **`0`** |
| `24` | `3 × 8` | `10/10` | `0.0586` | `1314.14` | `0.443624` | `0.354862` | `49.72%` | `0.6305` | `1` |
| `30` | `5 × 6` | `10/10` | `0.0716` | `1366.65` | `0.354268` | `0.287153` | `62.26%` | `0.6500` | `2` |
| `36` | `6 × 6` | `10/10` | `0.0867` | `1333.27` | `0.294855` | `0.237746` | `74.80%` | `0.6165` | `1` |
| `42` | `6 × 7` | `10/10` | `0.1018` | `1269.96` | `0.252403` | `0.204319` | `87.38%` | `0.7057` | `5` |
| `48` | `8 × 6` | `10/10` | `0.1147` | `1333.75` | `0.220550` | `0.177975` | `100.00%` | `0.6382` | `3` |

---

## 2. LÝ DO CHỌN & LƯU Ý NGHIÊN CỨU

- **Lựa chọn tự động (khớp ràng buộc `Rank = 10/10`, `Duplicates = 0`, gánh nặng ≤ 8 câu/người):**
  - **P1:** **`30 sets (5 blocks × 6 câu/người)`** — `DB-Error = 0.3620`, `Balance = 0.7259` (cao nhất trong toàn bộ P1), `0` trùng lặp.
  - **P2:** **`18 sets (3 blocks × 6 câu/người)`** — cấu hình duy nhất trong P2 có `0` trùng lặp mà không cần ép ràng buộc chống trùng lặp.
- **Prior Sensitivity (`100` Halton draws, [FTU_DCE_PRIOR_SENSITIVITY.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_PRIOR_SENSITIVITY.csv)):**
  - **P1 (`30 sets`):** `primary DB = 0.3613`, `neutral = 0.2453`, `strong = 0.4963`.
  - **P2 (`18 sets`):** `primary DB = 0.5947`, `neutral = 0.4315`, `strong = 0.7997`.
- **Hạn chế:** Modified Fedorov là thuật toán tìm kiếm cục bộ (heuristic), không phải chứng minh tối ưu toàn cục. Quyết định cuối cùng chọn **P1** hay **P2** thuộc về nhà nghiên cứu.
