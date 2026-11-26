# FTU D-EFFICIENT DCE & QUALTRICS QSF — VERSION 2 (`_V2`)

- **Workspace:** `D:\PROJECT\NKCH2ND\CHOICESET`
- **Output Directory:** `D:\PROJECT\NKCH2ND\CHOICESET\FTU_DCE_D_EFFICIENT_OUTPUT_V2\`
- **Root Seed:** `20261115` (sub-seeds = `20261115 + offset` trong `FTU_DCE_DESIGN_V2.R`)
- **R Version:** `R 4.6.2` (`MASS 7.3-66`, `logitr 1.2.0`, `randtoolbox 2.0.5`)

---

## 1. THỨ TỰ CHẠY & TÁI LẬP

1. Chạy `Rscript.exe FTU_DCE_DESIGN_V2.R` để sinh toàn bộ candidate profiles, bảng so sánh lưới, thiết kế cuối **P1** & **P2** (`36 sets: 6 blocks × 6 tasks`), kiểm tra hội tụ Halton (`150` vs `250`), chẩn đoán `C8`, và `200`-rep Monte Carlo power simulation (`N = 300, 500, 800`).
2. Chạy script tạo QSF từ `FTU_DCE_DESIGN_DISPLAY_V2.csv` để sinh `FTU_QUALTRICS_QSF_FINAL_V2.qsf`, `FTU_QUALTRICS_FINAL_CODEBOOK_V2.csv`, và `FTU_WORD_TO_QID_MAP_V2.csv`.

---

## 2. DANH MỤC FILE TRONG THƯ MỤC `_V2`

| File | Vai trò |
| :--- | :--- |
| [FTU_DCE_DESIGN_V2.R](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_DCE_DESIGN_V2.R) | Script R chính thức tạo và kiểm định toàn bộ thiết kế V2. |
| [FTU_DCE_DESIGN_LONG_V2.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_DCE_DESIGN_LONG_V2.csv) | Thiết kế P1 & P2 dạng long (`216` dòng = `36×3` P1 + `36×3` P2), bổ sung `Energy_Time_Minutes`, `Energy_Time_Hours`, `DCE_SetKey`. |
| [FTU_DCE_DESIGN_DISPLAY_V2.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_DCE_DESIGN_DISPLAY_V2.csv) | Bảng hiển thị tiếng Việt UTF-8 sạch dùng để nạp vào Qualtrics QSF. |
| [FTU_DCE_DESIGN_CODEBOOK_V2.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_DCE_DESIGN_CODEBOOK_V2.csv) | Từ điển đầy đủ `30/30` cột của `LONG_V2`, kèm công thức & lưu ý `ASC` hấp thụ `LEZ`. |
| [FTU_DCE_DESIGN_COMPARISON_V2.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_DCE_DESIGN_COMPARISON_V2.csv) | Bảng so sánh lưới `24, 30, 36, 48` sets (`6` vs `8` tasks/người) cho P1 & P2. |
| [FTU_DCE_POWER_SIMULATION_V2.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_DCE_POWER_SIMULATION_V2.csv) | Kết quả 200 lần lặp Monte Carlo Power Simulation tại `N = 300, 500, 800`. |
| [FTU_DCE_FINAL_RESULT_V2.rds](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_DCE_FINAL_RESULT_V2.rds) | Đối tượng RDS lưu toàn bộ kết quả, `sessionInfo()`, ma trận và simulation. |
| [FTU_QUALTRICS_QSF_FINAL_V2.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_QUALTRICS_QSF_FINAL_V2.qsf) | File Qualtrics QSF hoàn chỉnh (`85` SQs, P1 `6×6`, pipe `QID23 -> C_TEXT`, chỉ nhóm `C2=1,2` làm DCE). |
| [FTU_QUALTRICS_FINAL_CODEBOOK_V2.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_QUALTRICS_FINAL_CODEBOOK_V2.csv) | Codebook `85` câu hỏi khớp 100% với `FTU_QUALTRICS_QSF_FINAL_V2.qsf`. |
| [FTU_WORD_TO_QID_MAP_V2.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_WORD_TO_QID_MAP_V2.csv) | Bảng ánh xạ Word/DCE sang QID cho bản V2. *(Lưu ý: `FTU_WORD_TO_QID_MAP.csv` bản V1 chỉ dành cho baseline 49 câu, **không dùng** cho dữ liệu FINAL).* |
| [AUDIT_FIX_REPORT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2/AUDIT_FIX_REPORT.md) | Báo cáo Trước/Sau cho toàn bộ lỗi `C1–C13`, `D1–D4`, `E1–E4` và kết quả kiểm chứng `F1–F5`. |
