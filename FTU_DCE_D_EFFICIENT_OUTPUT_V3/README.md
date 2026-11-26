# FTU D-EFFICIENT DCE DESIGN — VERSION 3 (`_V3`)

- **Quy tắc bắt buộc:** Đọc [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/AGENT_CONTRACT.md) và hợp đồng gốc [../AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) trước khi thực hiện thay đổi nghiên cứu.
- **Phạm vi nghiên cứu DCE:** **Chủ xe máy xăng tại Hà Nội (`C2 = 1` chỉ xe xăng, hoặc `C2 = 2` dùng song song xăng & điện)**. Nhóm `G1 (C2 = 3, chỉ xe máy điện)` thực hiện module riêng và **không** tham gia DCE (`36` choice sets = `6` blocks × `6` situations, kịch bản chính `P1` và dự phòng `P2`).
- **Root Seed:** `20261115` (`R 4.6.2`, `logitr 1.2.0`).

---

## 1. CẤU TRÚC THƯ MỤC & OUTPUT CUỐI CÙNG

- **Root (`FTU_DCE_D_EFFICIENT_OUTPUT_V3/`):**
  - [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/AGENT_CONTRACT.md) — Hợp đồng quy trình làm việc.
  - [FTU_DCE_DESIGN_V3.R](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/FTU_DCE_DESIGN_V3.R) — Script R tái lập toàn bộ dữ liệu & chẩn đoán DCE V3 (`C1–C6`, collinearity, What-If power).
- **`data/` (Output cuối cùng của DCE):**
  - [FTU_DCE_FINAL_RESULT_V3.rds](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_FINAL_RESULT_V3.rds) — Đối tượng R tổng hợp kết quả thiết kế cuối (`selected_P1`, `selected_P2`, `exact_metrics`, `c4_collinearity`, `power_simulation`, `design_long`).
  - [FTU_DCE_DESIGN_DISPLAY_V3.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_DESIGN_DISPLAY_V3.csv) — Bảng hiển thị tiếng Việt UTF-8 (`P1` & `P2`).
  - [FTU_DCE_DESIGN_LONG_V3.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_DESIGN_LONG_V3.csv) — Ma trận thiết kế dạng long để ước lượng mô hình.
  - [FTU_DCE_DESIGN_CODEBOOK_V3.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_DESIGN_CODEBOOK_V3.csv) — Từ điển biến của `LONG_V3` & `COMPARISON_V3`.
  - [FTU_DCE_DESIGN_COMPARISON_V3.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_DESIGN_COMPARISON_V3.csv) — Bảng so sánh lưới thiết kế (`24, 30, 36, 48` sets).
  - [FTU_DCE_FINAL_EXACT_METRICS_V3.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_FINAL_EXACT_METRICS_V3.csv) — Chỉ số chính xác của phương án được chọn (`P1`, `P2`).
  - [FTU_DCE_C4_COLLINEARITY_V3.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_C4_COLLINEARITY_V3.csv) — Chẩn đoán đa cộng tuyến chi phí (`C4`).
  - [FTU_DCE_POWER_SIMULATION_V3.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_POWER_SIMULATION_V3.csv) — Mô phỏng Monte Carlo Power (Baseline & What-If).
  - `FTU_DCE_DESIGN_V3_RUN.log` — Nhật ký chạy tái lập V3.
  - `v2_base/` — Dữ liệu nền V2 (`FTU_DCE_FINAL_RESULT_V2.rds`, `FTU_DCE_DESIGN_V2.R`, và các CSV V2) dùng làm input trực tiếp cho `FTU_DCE_DESIGN_V3.R`.
- **`reports/`:**
  - [AUDIT_FIX_REPORT_V3.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/reports/AUDIT_FIX_REPORT_V3.md) — Báo cáo audit thiết kế, đa cộng tuyến và khuyến nghị cỡ mẫu DCE.

---

## 2. CÁCH CHẠY TÁI LẬP (`FTU_DCE_DESIGN_V3.R`)

> **Working directory:** Chạy từ thư mục `FTU_DCE_D_EFFICIENT_OUTPUT_V3/` (script cũng hỗ trợ chạy từ thư mục gốc `CHOICESET/`).

```powershell
cd FTU_DCE_D_EFFICIENT_OUTPUT_V3
Rscript.exe FTU_DCE_DESIGN_V3.R
```

Lệnh trên sẽ đọc 5 file input V2 từ `data/v2_base/` và xuất toàn bộ `FTU_DCE_*_V3.csv` cùng `FTU_DCE_FINAL_RESULT_V3.rds` vào `data/`.

---

## 3. TRẠNG THÁI VERIFICATION HIỆN TẠI

- **DCE Design & Metrics (`R`):** **VERIFIED** (`FTU_DCE_DESIGN_V3.R` / [reports/AUDIT_FIX_REPORT_V3.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/reports/AUDIT_FIX_REPORT_V3.md)).
- **Nhánh QSF/Qualtrics:** Đã loại bỏ khỏi phiên bản này.
