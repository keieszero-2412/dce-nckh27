# BÁO CÁO AUDIT & SỬA LỖI VÒNG 2 (`AUDIT_FIX_REPORT_V3.md`)

- **Ngày:** `2026-11-16`
- **Root Seed:** `20261115`
- **Các quyết định Section B:** `B1` (Mặc định: giữ G1 `C2=3` ngoài DCE & `BL_FTU_016`), `B2` (Mặc định: không đổi mức, chạy What-If), `B3` (Mặc định: bội số của 6, khuyến nghị tối thiểu `N=600`), `B4` (Mặc định: giữ `C_MID = 900.000` cho khoảng `>= 800.000` vì `QID23` trong `FORM.docx` không có ô nhập số, ghi rõ giả định trong codebook), `B5` (Mặc định: không chạy lại tối ưu).

---

## 1. ĐỐI CHIẾU `C1–C2`: "BÁO CÁO V2 GHI" VS "GIÁ TRỊ THẬT" (F5)

| Hạng mục | Báo cáo V2 ghi | Giá trị thật (`RDS$selected_P1$diag` / `selected_P2$diag` / `POWER_V3`) | Nguồn chính thức |
| :--- | :--- | :--- | :--- |
| **C1: P1 `Min_B_Combs`** | `11` *(lấy nhầm hàng lưới 4 starts, 60 draws)* | **`10`** | `RDS_V3$selected_P1$diag$min_B_combs` / `EXACT_METRICS_V3.csv` |
| **C1: P1 `Max |cor_B|`** | `≤ 0.337` *(hàng lưới)* | **`0.1350`** | `EXACT_METRICS_V3.csv` |
| **C1: P2 `Min_B_Combs` & `|cor_B|`** | `9` & `≤ 0.112` *(hàng lưới)* | **`9`** & **`0.1635`** | `EXACT_METRICS_V3.csv` |
| **C2: Cỡ mẫu mô phỏng** | Ghi `500` và `800` | Thực tế **`N_Actual = 498`** (`83×6`) và **`798`** (`133×6`); đã bổ sung **`600`** (`100×6`) và **`900`** (`150×6`) | `FTU_DCE_POWER_SIMULATION_V3.csv` |

---

## 2. CÁI GIÁ CỦA CÂN BẰNG (`C6`) & CHẨN ĐOÁN ĐA CỘNG TUYẾN (`C4`)

- **Cái giá của cân bằng (`C6`):**
  - V1 (`30` sets, dồn đầu mút): `DB_Norm_Per_Set = 0.3620 × 30 = 10.86`.
  - V2/V3 (`36` sets, cân bằng 100% mọi mức khai báo `Global_Balance = 1.0000`): `DB_Norm_Per_Set = 15.3735` (P1) / `14.7144` (P2) — hiệu quả mô hình tuyến tính giảm khoảng **29%** (`(15.37 - 10.86) / 15.37 ≈ 29.3%`), đổi lại kiểm định được hiệu ứng phi tuyến (`Rank_NL = 16/16`).
- **Chẩn đoán đa cộng tuyến chi phí (`C4` — Nguồn: `FTU_DCE_C4_COLLINEARITY_V3.csv`):**
  - `cor(cost_B, alt_B) = 0.9978` | `VIF(cost_B) = 229.4342` | `VIF(alt_B) = 309.3007`.
  - `Pooled Cost D-Error = 0.4017 (SE_cost = 1.6276)` vs `Alt-Specific Cost D-Error = 0.8040 (SE_costA = 1.7441, SE_costB = 14.3763)`.
  - **Kết luận bắt buộc:** *Chỉ ước lượng được một hệ số chi phí chung; không thể kiểm tra độ nhạy chi phí khác nhau giữa xe xăng và xe điện bằng thiết kế này.*

---

## 3. KHUYẾN NGHỊ CỠ MẪU & MÔ PHỎNG WHAT-IF (`C5` — Nguồn: `POWER_SIMULATION_V3.csv`)

| Kịch bản / Giả thuyết | Tham số | $\beta$ giả định | `N_Actual` tối thiểu (Power 80%) | `N` làm tròn bội 6 | Ghi chú |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Baseline** | `price` | `-0.35` | `18` | `18` | Đạt 100% power ở mọi N |
| **Baseline** | `ev_trad_time_c` | `-0.15` | `95` | `96` | Đạt 100% power ở mọi N |
| **Baseline** | `ev_mode_trad` | `-0.40` | `283` | `288` | Đạt ≥80% từ `N=300` |
| **Baseline** | `cost` | `-0.50` | `501` | `504` | Đạt `87.0%` ở `N=600` |
| **Baseline** | `gas_time` | `-0.20` | `591` | `594` | Đạt `77.0%` ở `N=600`, `90.5%` ở `N=798` |
| **Baseline** | `ev_range` | `+0.25` | `667` | `672` | Đạt `78.5%` ở `N=600`, `83.0%` ở `N=798` |
| **Baseline (Khám phá)** | `ev_swap_10m` | `-0.15` | `3,242–3,251` | `3,252` | **Khám phá phụ** (`20.0%` ở `N=600`, `37.0%` ở `N=900`) |
| **Baseline (Khám phá)** | `gas_range` | `+0.15` | `3,778–3,803` | `3,780` | **Khám phá phụ** (`20.5%` ở `N=600`, `28.0%` ở `N=900`) |
| **What-If (Gấp đôi $\beta$)** | `gas_range` | `+0.30` | `762–763` | `768` | Đạt `82.5%` ở `N=798`, `86.0%` ở `N=900` |
| **What-If (Gấp đôi $\beta$)** | `ev_swap_10m` | `-0.30` | `851` | `852` | Đạt `77.0%` ở `N=798`, `85.0%` ở `N=900` |
| **What-If (Phi tuyến 16p)** | `price_sq` | `+0.03` | `64` | `66` | Đạt `100%` power ở `N=498` |
| **What-If (Phi tuyến 16p)** | `ev_trad_sq`, `ev_range_sq`, `gas_time_sq`, `cost_A_sq`, `gas_range_sq` | `+0.02, -0.25, -0.15, +0.40, -0.20` | `3,185–256,415` | — | **Khám phá phụ** (`5.5%–33.0%` ở `N=900`) |

---

## 4. BẢNG TRƯỚC / SAU (`C1–C7`, `D1–D5`, `E1–E3`)

| Mã | Trước (V2) | Sau (V3) | Trạng thái | Bằng chứng cụ thể |
| :-: | :--- | :--- | :---: | :--- |
| **C1** | Trích nhầm hàng lưới (`11`, `0.337`) | Lấy trực tiếp từ `selected_P1/P2$diag` (`10`, `0.135`) | **Đã sửa** | `FTU_DCE_FINAL_EXACT_METRICS_V3.csv` |
| **C2** | Ghi `500/800` thay vì `498/798` | Ghi rõ `N_Actual` (`498, 798`) + bổ sung `600, 900` | **Đã sửa** | `FTU_DCE_POWER_SIMULATION_V3.csv` |
| **C3** | `D_Eff_Within_Size_Pct = 100` vô nghĩa | Bỏ cột này, dùng `DB_Norm_Per_Set = DB × n_set` | **Đã sửa** | `FTU_DCE_DESIGN_COMPARISON_V3.csv` |
| **C4** | Đánh dấu C8 "Đã sửa" dù `SE_B = 14.38` | Đổi thành **Giới hạn đã biết**, bổ sung `cor=0.9978, VIF=229.4` | **Giới hạn đã biết** | `FTU_DCE_C4_COLLINEARITY_V3.csv` |
| **C5** | Thiếu power cho `ev_swap_10m`, `gas_range` | Giữ thiết kế (`B2`), bổ sung What-If 200 reps & bảng N | **Giới hạn đã biết** | `FTU_DCE_POWER_SIMULATION_V3.csv` |
| **C6** | Chưa lượng hóa đánh đổi cân bằng | Ghi rõ mất ~29% hiệu quả tuyến tính đổi lấy phi tuyến | **Giới hạn đã biết** | Mục 2 báo cáo này |
| **C7** | Thiếu script QSF, đường dẫn `D:\...` | Có `FTU_QSF_BUILD_V3.py` dùng đường dẫn tương đối | **Đã sửa** | `FTU_QSF_BUILD_V3.py`, `README.md` |
| **D1** | DCE hiện `C` dạng khoảng chữ | Tính sẵn `C_A10_TEXT..C_C100_TEXT` (làm tròn 1.000đ) + ghi chú | **Đã sửa** | Verified tất cả 5 nhánh `QID23` × 7 trường |
| **D2** | Tiêu đề DCE lộ `(Bộ 1 — Mã tình huống 1)` | Chỉ hiện `Tình huống lựa chọn k / 6`; giữ mã trong `DataExportTag` | **Đã sửa** | `[F4 V3 PASS]` |
| **D3** | `QID78` hiện cho mọi người | Thêm `DisplayLogic` OR 6 blocks × AND 6 câu chọn C | **Đã sửa** | `[F4 V3 PASS]` |
| **D4** | G1 (`C2=3`) ngoài DCE & Post-DCE | Giữ nguyên theo mặc định `B1`, ghi rõ phạm vi `C2=1,2` | **Không sửa** | `README.md` |
| **D5** | Bảo toàn QID & test Qualtrics | `QID1–45, 76–79, 80–85` nguyên vẹn, `QC=85`, JSON/Flow `PASS` | **Đã sửa** *(chưa test import Qualtrics cloud)* | `[F4 V3 PASS]` |
| **E1–E3** | Cập nhật Codebook, Map, LONG/DISPLAY | `CODEBOOK_V3`, `FINAL_CODEBOOK_V3`, `WORD_TO_QID_MAP_V3`, `LONG_V3` ma trận giống hệt V2 | **Đã sửa** | `identical(l2[,mat_cols], l3[,mat_cols]) == TRUE` |
