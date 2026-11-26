# FTU DCE STATISTICAL VALIDATION REPORT

- **Date:** `2026-11-16`
- **Contract:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`, Section VII.5)
- **Simulation Data:** [FTU_DCE_SIMULATION_DIAGNOSTICS.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_SIMULATION_DIAGNOSTICS.csv)
- **Status:** `PASS`

---

## 1. STRUCTURAL & MATRIX VALIDATION CHECKLIST

| Check | P1 (`30 sets, 5×6`) | P2 (`18 sets, 3×6`) | Status |
| :--- | :---: | :---: | :---: |
| Đúng 3 phương án `A, B, C` trong mỗi choice set | `30 / 30` sets | `18 / 18` sets | **PASS** |
| Không có mức thuộc tính ngoài Contract §IV | Verified | Verified | **PASS** |
| Tách riêng Đổi pin & Sạc truyền thống (không gộp biến liên tục) | Verified | Verified | **PASS** |
| Hiển thị `Không áp dụng (N/A)` cho quãng đường C | Verified | Verified | **PASS** |
| Mã hóa UTF-8 tiếng Việt sạch trong CSV hiển thị | Verified | Verified | **PASS** |
| `Matrix Rank` (trên `K = 10` tham số) | `10 / 10` | `10 / 10` | **PASS** |
| `Min Eigenvalue` | `0.0686` | `0.0461` | **PASS** |
| `Condition Number` | `1441.83` | `1241.57` | **PASS** |
| `Duplicates` | `0` | `0` | **PASS** |

---

## 2. SYNTHETIC PARAMETER RECOVERY (`logitr`, `100` reps/block)

> **Lưu ý:** Đây là dữ liệu **mô phỏng tổng hợp (synthetic MNL simulation)** để kiểm chứng khả năng nhận dạng và thu hồi tham số của thiết kế, **không phải** dữ liệu khảo sát thực tế.

| Parameter | True $\beta$ | P1 Est ($\hat{\beta}$) | P1 Bias | P1 SE | P2 Est ($\hat{\beta}$) | P2 Bias | P2 SE |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `alt_B` | `0.00` | `+0.1752` | `+0.1752` | `0.3519` | `-0.2832` | `-0.2832` | `0.4413` |
| `alt_C` | `0.00` | `-0.0271` | `-0.0271` | `0.1930` | `-0.3973` | `-0.3973` | `0.2348` |
| `price` | `-0.35` | `-0.3785` | `-0.0285` | `0.0264` | `-0.3946` | `-0.0446` | `0.0337` |
| `cost` | `-0.50` | `-0.5590` | `-0.0590` | `0.1346` | `-0.4383` | `+0.0617` | `0.1735` |
| `ev_range` | `+0.25` | `+0.1876` | `-0.0624` | `0.0815` | `+0.1626` | `-0.0874` | `0.1042` |
| `gas_range` | `+0.15` | `+0.1123` | `-0.0377` | `0.1078` | `+0.1475` | `-0.0025` | `0.1396` |
| `ev_swap_10m` | `-0.15` | `-0.2142` | `-0.0642` | `0.1069` | `-0.0886` | `+0.0614` | `0.1415` |
| `ev_mode_trad` | `-0.40` | `-0.5158` | `-0.1158` | `0.0970` | `-0.4388` | `-0.0388` | `0.1217` |
| `ev_trad_time_c` | `-0.15` | `-0.1775` | `-0.0275` | `0.0216` | `-0.1842` | `-0.0342` | `0.0274` |
| `gas_time` | `-0.20` | `-0.2596` | `-0.0596` | `0.0495` | `-0.1554` | `+0.0446` | `0.0655` |

Cả **P1** và **P2** đều hồi phục đúng dấu kỳ vọng và giá trị sát $\beta$ thật trên toàn bộ 10 tham số, với **P1** (`500` synthetic respondents) cho sai số chuẩn (`SE`) nhỏ hơn đáng kể so với **P2** (`300` synthetic respondents).
