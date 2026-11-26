# FTU D-EFFICIENT DCE & QUALTRICS QSF — VERSION 3 (`_V3`)

- **Quy tắc bắt buộc:** Đọc toàn bộ [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/AGENT_CONTRACT.md) trước khi thực hiện bất kỳ task hoặc session nào.
- **Phạm vi nghiên cứu DCE:** **Chủ xe máy xăng tại Hà Nội (`C2 = 1` chỉ xe xăng, hoặc `C2 = 2` dùng song song xăng & điện)**. Nhóm `G1 (C2 = 3, chỉ xe máy điện)` thực hiện module riêng và **không** tham gia DCE hay khối `Post-DCE` (`BL_1FtuBlk00000016`).
- **Root Seed:** `20261115` (`R 4.6.2` / `Python 3.14.7` stdlib).

---

## 1. CẤU TRÚC THƯ MỤC & FILE CHUẨN

- **Root:**
  - [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/AGENT_CONTRACT.md) — Nguồn quy tắc duy nhất cho mọi agent session.
  - [DRAFT_FULL.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/DRAFT_FULL.qsf) — Genuine Qualtrics reference export (`SV_1KZcNDHIH1KyFn0`, protected).
  - [FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf) — **Canonical FINAL QSF target** (`85` Questions, `18` Blocks [17 non-trash + 1 Trash], `1` BlockRandomizer với `6` child blocks, `36` DCE situations, `0` unassigned QIDs; static-verified, live Qualtrics import chưa verify).
  - [FTU_DCE_DESIGN_V3.R](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/FTU_DCE_DESIGN_V3.R) — Script R tái lập thiết kế & chẩn đoán DCE (`C1–C6`, What-If power).
  - [FTU_QSF_BUILD_V3.py](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/FTU_QSF_BUILD_V3.py) — Script Python dựng QSF V3 ban đầu từ `data/v2_base/FTU_QUALTRICS_QSF_FINAL_V2.qsf` + `data/FTU_DCE_DESIGN_DISPLAY_V3.csv`.
- **`data/`:** Toàn bộ output R (`.csv`, `.rds`, `.log`), codebooks (`FTU_QUALTRICS_FINAL_CODEBOOK_V3.csv`, `FTU_WORD_TO_QID_MAP_V3.csv`), các bản QSF trung gian (`_V3.qsf`, `_V3_FIXED.qsf`, `_V3_AUDITED.qsf`), và `v2_base/` (dữ liệu nền V2 làm input cho V3).
- **`scripts/`:** Các script sửa lỗi và kiểm định độc lập (`audit_and_fix_v3_qsf.py`, `repair_v3_audited_v2.py`, `independent_audit_v2.py`) và `diagnostics/` (`deep_value_audit.py`, `forensic_inspect.py`).
- **`reports/`:** Các báo cáo chuẩn (`AUDIT_FIX_REPORT_V3.md`, `QSF_FINAL_VALIDATION_REPORT.md`, `QSF_ROOT_CAUSE_ANALYSIS.md`, `QSF_REPAIR_CHANGELOG.md`, `QSF_EXHAUSTIVE_DIFFERENTIAL_REPORT.md`, `QSF_PL_ELEMENT_DECISION.md`, `QUALTRICS_BROWSER_SESSION_REPORT.md`, `qsf_differential_audit_v2.json`).

---

## 2. THỨ TỰ CHẠY TÁI LẬP & KIỂM ĐỊNH

> **Lưu ý working directory:** Chạy toàn bộ các lệnh dưới đây từ bên trong thư mục `FTU_DCE_D_EFFICIENT_OUTPUT_V3/`. (`FTU_DCE_DESIGN_V3.R` cũng hỗ trợ chạy từ thư mục gốc repo).

1. `Rscript.exe FTU_DCE_DESIGN_V3.R` — xuất dữ liệu & chẩn đoán vào `data/`.
2. `python FTU_QSF_BUILD_V3.py` — dựng `data/FTU_QUALTRICS_QSF_FINAL_V3.qsf` và codebooks vào `data/`.
3. `python scripts/audit_and_fix_v3_qsf.py` — sửa `BL.Payload` & `Survey Flow` từ `data/FTU_QUALTRICS_QSF_FINAL_V3_FIXED.qsf` → `data/FTU_QUALTRICS_QSF_FINAL_V3_AUDITED.qsf`.
4. `python scripts/repair_v3_audited_v2.py` — sửa ID 18 ký tự, Brand/SkinLibrary, Matrix fields, Trash block → `FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf`.
5. `python scripts/independent_audit_v2.py` — chạy kiểm định cấu trúc & đối chiếu đệ quy với `DRAFT_FULL.qsf`, cập nhật `reports/qsf_differential_audit_v2.json`.

---

## 3. TRẠNG THÁI VERIFICATION HIỆN TẠI

- **DCE Design & Metrics (`R`):** **VERIFIED** (`FTU_DCE_DESIGN_V3.R` / `reports/AUDIT_FIX_REPORT_V3.md`).
- **QSF Static & Schema Audit (`V2`):** **PASS** (`0` errors, `0` structural defects, `0` compatibility risks).
- **Qualtrics Cloud Live Import:** **UNVERIFIED / BLOCKED** (Chrome DevTools remote debugging chưa kết nối được; xem `reports/QUALTRICS_BROWSER_SESSION_REPORT.md`). Không coi static validation là bằng chứng import thành công.
