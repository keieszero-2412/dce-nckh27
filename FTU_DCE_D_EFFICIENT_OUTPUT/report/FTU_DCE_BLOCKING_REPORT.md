# FTU DCE BLOCKING REPORT

- **Date:** `2026-11-16`
- **Contract:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`, Section VII.4)
- **Algorithm:** Precomputed Level-Count Matrix Swap Optimization (`4,000` iterations, minimizing $L_2$ deviation across blocks)
- **Status:** `PASS`

---

## 1. SO SÁNH PHƯƠNG ÁN PHÂN BLOCK

| Scenario | Total Sets | Blocks | Tasks / Respondent | `Block_L2_Dev` (Lower = Better) | Overall Balance |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **P1 (Selected)** | `30` | **`5`** | **`6`** | `23.20` | `0.7259` |
| P1 (Alt) | `30` | `3` | `10` | `12.67` | `0.7259` |
| P1 (Alt) | `24` | `3` | `8` | `8.00` | `0.6264` |
| P1 (Alt) | `48` | `6` | `8` | `24.33` | `0.6715` |
| **P2 (Selected)** | `18` | **`3`** | **`6`** | `12.67` | `0.6060` |
| P2 (Alt) | `18` | `2` | `9` | `7.00` | `0.6060` |
| P2 (Alt) | `24` | `4` | `6` | `15.50` | `0.6305` |
| P2 (Alt) | `48` | `8` | `6` | `39.50` | `0.6382` |

---

## 2. ĐẢM BẢO TÍNH TOÀN VẸN BLOCKING

- Mỗi người trả lời chỉ nhận **duy nhất 1 block** (`6` tình huống lựa chọn/người — gánh nặng nhận thức thấp, phù hợp khảo sát trực tuyến/mobile).
- Không có tình huống nào bị lặp lại trong cùng một block hoặc bị bỏ sót khỏi thiết kế.
- Toàn bộ phân bổ `blockID` và `qID` được xuất tái lập 100% trong [FTU_DCE_DESIGN_LONG.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN_LONG.csv) và [FTU_DCE_DESIGN_DISPLAY.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN_DISPLAY.csv).
