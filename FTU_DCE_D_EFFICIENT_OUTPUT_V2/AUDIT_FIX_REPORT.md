# BÁO CÁO SỬA LỖI & KIỂM CHỨNG V2 (`AUDIT_FIX_REPORT.md`)

- **Ngày:** `2026-11-16`
- **Root Seed:** `20261115`
- **Các quyết định đã chốt (Section B):**
  - `B1` (Chi phí vận hành): Giữ bản gốc (`A = 10/35/65% C`, `B = 70/75/80% C`).
  - `B2` (Thời gian sạc A): Giữ 4 mức (`3,5 / 5,5 / 7,5 / 9,0` giờ, tâm `6,375`).
  - `B3` (Mức giữa): Bắt buộc mỗi mức khai báo xuất hiện tối thiểu $\lfloor n_{\text{set}} / \text{số\_mức} \rfloor$ lần.
  - `B4` (Kịch bản): P1 (`29/55/124` tr) làm bản chính; P2 (`25/40/55/98` tr) giữ dự phòng cùng cỡ **`36 sets (6 blocks × 6 tasks)`**.
  - `B5` (Gánh nặng): Giữ tối đa `6` tình huống/người sau khi so sánh `6` vs `8` (xem mục 2).
  - `B6` (Biến C & nhóm G1): Chỉ người đi xe xăng (`C2 = 1` hoặc `C2 = 2`) làm DCE và pipe trực tiếp `QID23` vào `C_TEXT`; nhóm G1 (`C2 = 3`) làm module riêng và không vào DCE.
  - `B7` (LEZ): Giữ bối cảnh cố định, ghi chú rõ `ASC_B, ASC_C` hấp thụ tác động LEZ.

---

## 1. BẢNG TRƯỚC / SAU CHO TOÀN BỘ LỖI (`C1–C13`, `D1–D4`, `E1–E4`)

| Mã | Trước (V1) | Sau (V2) | Trạng thái | Bằng chứng số liệu |
| :-: | :--- | :--- | :---: | :--- |
| **C1** | Optimizer dồn ra đầu mút, mức giữa = 0 lần | Ép phạt cân bằng trên **toàn bộ mức khai báo**; kiểm tra `Rank_NL` mô hình bậc hai | **Đã sửa** | `All_Levels_Min_OK = TRUE`, `Global_Balance = 1.0000`, `Rank_NL = 16/16` |
| **C2** | Giá 124 tr chỉ 3/30 lần, cùng 1 profile | Mỗi mức giá B $\ge \lfloor n_{\text{set}}/L \rfloor$ lần & $\ge 2$ tổ hợp khác nhau | **Đã sửa** | P1 `Min_B_Combs = 11`, P2 `Min_B_Combs = 9`; `Cor(P_B, Cost/Range/Time)` $\le 0.337$ |
| **C3** | Chia block sau khi tối ưu, block thiếu mức 124 | Ràng buộc mỗi mức (khi $L \le 6$) xuất hiện $\ge 1$ lần/block | **Đã sửa** | `Block_Miss_Count = 0` trên cả P1 và P2 |
| **C4** | `Balance_Score` chỉ tính trên mức đã xuất hiện | Tính trên `factor(..., levels = declared)` + tách `Block_Balance` | **Đã sửa** | P1 `Block_Balance = 0.8278`, P2 `Block_Balance = 0.8100` |
| **C5** | `D_Efficiency_Pct` so chéo khác `n_set` | Thay bằng `DB_Norm_Per_Set = DB × n_set` và `D_Eff_Within_Size_Pct` | **Đã sửa** | Có trong `COMPARISON_V2.csv` & `CODEBOOK_V2.csv` |
| **C6** | `select_best` lệch cỡ (P1 30, P2 18) | Chặn trùng ngay trong optimizer (`Duplicates=0`), chọn cùng cỡ `36 (6×6)` | **Đã sửa** | P1 & P2 cùng `36 sets (6×6)`, `Duplicates = 0` |
| **C7** | 30 Halton, 4 starts, mẫu con 30 ứng viên | `150` Halton draws, `10` starts, duyệt **100% ứng viên**, check `250` draws | **Đã sửa** | `DB(150)=0.427041` vs `DB(250)=0.425279` (lệch `0.00176`) |
| **C8** | Chưa kiểm tra đa cộng tuyến cost A/B/C | So sánh `cost` chung vs `cost_A, cost_B` riêng | **Đã sửa** | `Pooled D=0.4017 (SE=1.63)` vs `Alt-Spec D=0.8040 (SE_B=14.38)` |
| **C9** | `run_sim_recovery` chỉ chạy 1 bộ dữ liệu | Chạy `200` lần lặp Monte Carlo tại `N = 300, 500, 800` | **Đã sửa** | Xem Mục 3 & `FTU_DCE_POWER_SIMULATION_V2.csv` |
| **C10** | Chưa ghi chú bắt buộc ASC hấp thụ LEZ | Ghi chú rõ trong `CODEBOOK_V2.csv` và báo cáo | **Đã sửa** | Cột `LEZ_Display` trong `CODEBOOK_V2.csv` |
| **C11** | `Energy_Time_Raw` trộn giờ và phút | Giữ cột cũ + thêm `Energy_Time_Minutes` & `Energy_Time_Hours` | **Đã sửa** | Đủ cả 3 cột trong `LONG_V2.csv` |
| **C12** | `SetID` trùng giữa P1 và P2 | Giữ `SetID` + thêm `DCE_SetKey = "{Scenario}_B{b}_Q{q}"` | **Đã sửa** | `DCE_P1_B1_Q1..DCE_P1_B6_Q6` khớp QSF 100% |
| **C13** | Chưa có bảng đối chiếu `D0` ↔ `V2` | Bổ sung bảng đối chiếu tại Mục 4 (không sửa file `D0`) | **Đã sửa** | `FTU_DCE_D0_EFFICIENT.R` giữ nguyên 100% |
| **D1** | QSF không pipe `C` từ `QID23`; G1 vào DCE thiếu C | Pipe `QID23 -> C_TEXT/C_MID`; nhánh `C2=1,2` mới vào DCE (theo B6) | **Đã sửa** | `C_TEXT` có mặt trong `QID45` + toàn bộ `36` câu DCE |
| **D2** | Rủi ro đánh số lại `QID76–79` | Giữ nguyên `QID1–45` & `76–79`; câu DCE mới dùng `QID80–85`, `QC=85` | **Đã sửa** | `QID76=POST_LEZ_BELIEF`, `QID79=POST_MODE_SHIFT` |
| **D3** | DCE QSF dùng thiết kế cũ 30 câu | Sinh lại tự động `36` câu (`6 blocks × 6 câu`) từ `DISPLAY_V2.csv` | **Đã sửa** | `BlockRandomizer SubSet=1, EvenPresentation=True` |
| **D4** | Chưa test import Qualtrics web | Kiểm tra JSON, QID, Block, Flow, Parity cục bộ `PASS` | **Chưa test import** | Đã kiểm định cục bộ; chưa import lên Qualtrics cloud |
| **E1–E4** | `WORD_TO_QID_MAP` lỗi thời; `CODEBOOK` thiếu biến | Tạo mới `WORD_TO_QID_MAP_V2.csv` (`85` câu), `CODEBOOK_V2.csv` (`30/30` cột), `FINAL_CODEBOOK_V2.csv`, `README.md` | **Đã sửa** | Khớp 100% `QSF_FINAL_V2` & `LONG_V2` |

---

## 2. SO SÁNH & ĐÁNH GIÁ RỦI RO: `6` VS `8` TÌNH HUỐNG / NGƯỜI (B5)

- **Số liệu từ `FTU_DCE_DESIGN_COMPARISON_V2.csv`:**
  - Tại `24 sets`: `4×6` đạt `Block_Balance = 0.8000` (P1) / `0.7796` (P2) cao hơn `3×8` (`0.7778` / `0.7688`).
  - Tại `48 sets`: `8×6` đạt `Block_Balance = 0.8667` (P1) / `0.8293` (P2) cao hơn `6×8` (`0.7806` / `0.7661`).
- **Đánh giá rủi ro:** Chọn `6` tình huống/người (`36 sets = 6 blocks × 6 câu`) giảm ~25% thời gian trả lời phần DCE so với `8` câu, hạn chế mệt mỏi nhận thức (fatigue) và bỏ dở khảo sát trên điện thoại, đồng thời vẫn đảm bảo **cân bằng khối tốt hơn** và **đủ 100% các mức thuộc tính trong từng block** (`Block_Miss_Count = 0`).

---

## 3. TÓM TẮT MONTE CARLO POWER SIMULATION (`200` LẦN LẶP — C9)

| Parameter | True $\beta$ | Power `N=300` | Power `N=500` | Power `N=800` | Min `N` (Power 80%) | Ghi chú |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `price` | `-0.35` | `100.0%` | `100.0%` | `100.0%` | `18` | Đạt chuẩn ngay từ N nhỏ |
| `ev_trad_time_c` | `-0.15` | `100.0%` | `100.0%` | `100.0%` | `95` | Đạt chuẩn ngay từ N nhỏ |
| `ev_mode_trad` | `-0.40` | `81.0%` | `94.0%` | `99.0%` | `283` | Đạt chuẩn ở `N=300` |
| `cost` | `-0.50` | `59.5%` | `81.5%` | `95.5%` | `501` | Cần tối thiểu **`N ≈ 500`** |
| `gas_time` | `-0.20` | `53.5%` | `77.0%` | `90.5%` | `592` | Cần **`N ≈ 600`** |
| `ev_range` | `+0.25` | `48.0%` | `64.5%` | `83.0%` | `667` | Cần **`N ≈ 670`** |
| `ev_swap_10m` | `-0.15` | `13.0%` | `22.0%` | `22.5%` | `~3,247` | **Thiếu power** (chênh 5 vs 10 phút nhỏ) |
| `gas_range` | `+0.15` | `18.0%` | `18.5%` | `20.0%` | `~3,803` | **Thiếu power** (dải 235–321 km hẹp) |
| `alt_B` / `alt_C` | `0.00` | `3.5% / 3.0%` | `5.0% / 3.5%` | `5.0% / 5.0%` | `N/A` | True $\beta = 0$ (tỷ lệ Type-I error ~5%) |

---

## 4. ĐỐI CHIẾU `D0` (`FTU_DCE_D0_EFFICIENT.R`) ↔ `V2` (C13)

| Hạng mục | `D0` (Cũ, không sửa) | `V2` (Chính thức) | Ghi chú |
| :--- | :--- | :--- | :--- |
| Số choice sets / blocks | `24 sets (3 × 8)` | `36 sets (6 × 6)` | Giảm gánh nặng còn 6 câu/người |
| Chi phí vận hành (% C) | `A: 80/90/100%`, `B: 10/35/50/65%` | `A: 10/35/65%`, `B: 70/75/80%` | Theo `B1` (giữ bản gốc) |
| Sạc truyền thống (A) | `6` mức (`3.5..9.0` giờ) | `4` mức (`3.5, 5.5, 7.5, 9.0` giờ) | Theo `B2` (giữ bản gốc) |
| Mã hóa nạp năng lượng A | Gộp chung `ev_time_A` liên tục | Tách `ev_swap_10m`, `ev_mode_trad`, `ev_trad_time_c` | Sửa lỗi kinh tế lượng |
| `gas_time` đơn vị | Giờ | Đơn vị `10 phút` trong `X`, có đủ Phút & Giờ trong `LONG_V2` | Đồng nhất & dễ diễn giải |

---

## 5. KẾT QUẢ KIỂM CHỨNG ĐỘC LẬP (`F1–F5`)

- **F1 (Chạy bằng R thật):** `PASS` (`R 4.6.2`, `task-339`, `6173.4s`, exit code `0`).
- **F2 (Tính lại độc lập từ `LONG_V2.csv` so với `RDS_V2` tại $\beta = 0$):** `PASS` (sai lệch `0.000000 < 1e-6` trên cả P1 `d0=0.295880, min_eig=0.080409, cond=5848.13, rank=10/10` và P2 `d0=0.304577, min_eig=0.069860, cond=4212.99, rank=10/10`).
- **F3 (Mức xuất hiện, block balance, duplicates, thứ tự A/B/C):** `PASS` (`Duplicates = 0`, `Block_Miss_Count = 0`, `All_Levels_Min_OK = TRUE`, `A/B/C` đúng 100%).
- **F4 (Đối chiếu `QSF_FINAL_V2` ↔ `DISPLAY_V2`):** `PASS` (`85` SQs, `QID76–79` bảo toàn, `36` câu DCE P1 khớp 100%, `C_TEXT` đã pipe vào `QID45` và toàn bộ `36` câu DCE, `0` lỗi tham chiếu). *(Chưa test import trực tiếp lên Qualtrics Cloud).*
- **F5 (Bảng Trước/Sau):** Đã lập đầy đủ tại Mục 1.
