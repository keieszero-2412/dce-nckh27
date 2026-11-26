# QSF IMPORT FAILURE — FORENSIC ROOT CAUSE ANALYSIS

- **Input Audited:** [FTU_QUALTRICS_QSF_FINAL.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/output/FTU_QUALTRICS_QSF_FINAL.qsf)
- **Fixed Output:** [FTU_QUALTRICS_QSF_FINAL_FIXED.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/output/FTU_QUALTRICS_QSF_FINAL_FIXED.qsf)
- **Reference Baseline Used:** Real Qualtrics-exported `.qsf` fixtures (`Better_Sample_Survey.qsf` & `Long_Exhaustive_Sample_Survey.qsf` from `ctesta01/QualtricsTools`).

---

## 1. CLASSIFIED FINDINGS

| # | Finding | Classification | Evidence & Direct Impact on Qualtrics Importer |
| :-: | :--- | :--- | :--- |
| 1 | **`SurveyActiveResponseSet` dangling reference (`RS` element missing)** | **CONFIRMED DEFECT** | `SurveyEntry.SurveyActiveResponseSet = "RS_FTU_ACTIVE"`, nhưng `SurveyElements` **không có** element `"Element": "RS"` nào. Importer tra cứu response set mặc định sẽ lỗi ngay khi parse. |
| 2 | **Missing `Default` block in `BL`** | **CONFIRMED DEFECT** | `BL` chỉ có 16 block `Standard` + 1 `Trash`, **không có block `Type: "Default"`**. Mọi khảo sát Qualtrics bắt buộc có đúng 1 `Default` block (và trong `FL`, block `Default` tham chiếu bằng `"Type": "Block"`). |
| 3 | **Invalid Root `FlowID` (`FL_ROOT`) & Duplicate/Shifted `FL_1` on child** | **CONFIRMED DEFECT** | Root `FL.Payload.FlowID` đặt là `"FL_ROOT"` trong khi node con đầu tiên (`EmbeddedData`) lại chiếm `"FL_1"`. Chuẩn Qualtrics yêu cầu Root Flow phải là `"FL_1"`, các node con bắt đầu từ `"FL_2"`. |
| 4 | **Missing `SCO`, `STAT`, `PROJ` in `SurveyElements`** | **HIGH-CONFIDENCE IMPORT RISK** | QSF xuất thực tế của Qualtrics luôn đi kèm `RS`, `SCO` (Scoring), `STAT` (Survey Statistics), và `PROJ` (CORE schema `1.1.0`). |
| 5 | **Missing `SurveyEntry` & `Survey Options` (`SO`) fields** | **HIGH-CONFIDENCE IMPORT RISK** | Thiếu `LastAccessed`, `LastActivated`, `Deleted` trong `SurveyEntry`; thiếu `ValidationMessage`, `SkinLibrary`, `SkinType`, `Skin`, `NewScoring`, `SurveyMetaDescription` trong `SO`. |
| 6 | **Missing `SQ` payload fields (`DataVisibility`, `NextChoiceId`, `NextAnswerId`, `GradingData`, `ChoiceDataExportTags`)** | **HIGH-CONFIDENCE IMPORT RISK** | Toàn bộ 79 `SQ` thiếu `DataVisibility`, `GradingData`; 70 câu `MC` thiếu `NextChoiceId`; 4 câu `Matrix` thiếu `NextChoiceId`, `NextAnswerId`, `ChoiceDataExportTags`. |
| 7 | **Custom non-15-char IDs (`SV_FTU_DCE_2026_FINAL`, `BL_FTU_001`)** | **POSSIBLE COMPATIBILITY ISSUE** | Qualtrics chuẩn hóa ID theo định dạng `<PREFIX>_[15 alphanumeric]`. Đã chuẩn hóa đồng bộ thành ID 15 ký tự hợp lệ (`SV_3FtuDce26Final0`, `BL_1FtuBlk00000001..16`, `BL_9FtuTrash000000`). |
| 8 | **UTF-8 Vietnamese text, `Conjuction` key in `DisplayLogic`/`BranchLogic`** | **NOT A DEFECT** | Qualtrics QSF hỗ trợ đầy đủ UTF-8 tiếng Việt và chính Qualtrics dùng key `"Conjuction"` (không có chữ `n`). |
