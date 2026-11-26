# FTU FINAL PROJECT AUDIT (PHASE 6)

- **Audit Date:** `2026-11-16`
- **Governing Contract:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`)
- **Workspace:** `D:\PROJECT\NKCH2ND\CHOICESET`

---

## 1. BẢNG NGHIỆM THU TỪNG HẠNG MỤC

| # | Hạng mục kiểm định | Trạng thái | Bằng chứng & Ghi chú |
| :-: | :--- | :---: | :--- |
| 1 | Kiểm toán nguồn (`SOURCE_AUDIT.md`, `FTU_WORD_QUESTIONNAIRE_AUDIT.md`) | **PASS** | Đã đọc toàn bộ [FORM.docx](file:///D:/PROJECT/NKCH2ND/QSF/FORM.docx) (`139` dòng, `27,121` ký tự) và đối chiếu Contract v2.0.0. |
| 2 | Môi trường R & Packages (`R_ENVIRONMENT_AUDIT.md`, `R_PACKAGE_AUDIT.md`) | **PASS** | R `4.6.2`, `cbcTools 0.7.1`, `logitr 1.2.0`, `idefix 1.1.0`, `MASS 7.3-66`, `randtoolbox 2.0.5`. |
| 3 | Đặc tả mô hình & Priors (`FTU_DCE_MODEL_SPECIFICATION.md`, `FTU_DCE_PRIORS.md`) | **PASS** | Labeled MNL `K=10`, tách riêng đổi pin & sạc truyền thống, `N/A` không mã hóa 0, LEZ hấp thụ vào ASC. |
| 4 | Tối ưu D-efficient & Blocking (`FTU_DCE_DESIGN.R`, `COMPARISON.csv`) | **PASS** | Chạy đủ `18..48` sets × 15 cấu hình cho P1 (`30 sets: 5×6`) và P2 (`18 sets: 3×6`), `Rank=10/10`, `Duplicates=0`. |
| 5 | Kiểm định thống kê & Mô phỏng (`FTU_DCE_VALIDATION_REPORT.md`) | **PASS** | `100%` sets có đủ `A/B/C`, UTF-8 sạch, hồi phục đúng dấu và sát $\beta$ thật trong `logitr` simulation. |
| 6 | Tạo mới QSF tiếng Việt từ Word (`FTU_QUALTRICS_QSF.qsf`) | **PASS** | `49` phần tử tiếng Việt khớp `FORM.docx`, `Post-DCE` staged/inactive, kiểm tra JSON & logic hợp lệ. |
| 7 | Tích hợp DCE vào QSF (`FTU_QUALTRICS_QSF_FINAL.qsf`) | **PASS** | `79` phần tử (`49` Word + `30` DCE P1 qua `BlockRandomizer` 5 blocks × 6 tasks), `100%` DCE parity verified độc lập. |
| 8 | Xác nhận kịch bản giá B (**P1** vs **P2**) | **REQUIRES RESEARCHER INPUT** | Bản QSF Final hiện tích hợp **P1** (`29/55/124` tr, `5×6`, `DB=0.362`); nếu nhà nghiên cứu chọn **P2** (`25/40/55/98` tr, `3×6`), có thể xuất bản P2 ngay từ `FTU_DCE_DESIGN_DISPLAY.csv`. |
| 9 | Import thử trực tiếp lên Qualtrics Cloud | **NOT TESTED** | Đã kiểm định đầy đủ cấu trúc JSON, QID, DataExportTag, Flow, Logic và Parity cục bộ; chưa import lên tài khoản Qualtrics web. |

---

## 2. ĐƯỜNG DẪN CÁC SẢN PHẨM CUỐI CÙNG

- **R Script & Kết quả DCE:** [FTU_DCE_DESIGN.R](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN.R), [FTU_DCE_DESIGN_DISPLAY.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN_DISPLAY.csv), [FTU_DCE_DESIGN_LONG.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN_LONG.csv), [FTU_DCE_FINAL_RESULT.rds](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_FINAL_RESULT.rds)
- **Qualtrics QSF & Codebook:** [FTU_QUALTRICS_QSF.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_QUALTRICS_QSF.qsf), [FTU_QUALTRICS_QSF_FINAL.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_QUALTRICS_QSF_FINAL.qsf), [FTU_WORD_TO_QID_MAP.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_WORD_TO_QID_MAP.csv), [FTU_QUALTRICS_FINAL_CODEBOOK.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_QUALTRICS_FINAL_CODEBOOK.csv)
- **Báo cáo Kiểm toán & Tiến độ:** [FTU_FINAL_PROJECT_AUDIT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_FINAL_PROJECT_AUDIT.md), [FTU_QUALTRICS_FLOW_SPECIFICATION.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_QUALTRICS_FLOW_SPECIFICATION.md), [PROGRESS_AND_AUDIT_STATUS.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/PROGRESS_AND_AUDIT_STATUS.md)
