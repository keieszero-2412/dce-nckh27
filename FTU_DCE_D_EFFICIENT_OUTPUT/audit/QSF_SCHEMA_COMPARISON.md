# QSF SCHEMA COMPARISON (ORIGINAL vs. QUALTRICS STANDARD vs. FIXED)

| Component | `FTU_QUALTRICS_QSF_FINAL.qsf` (Before) | Real Qualtrics Export (`Long_Exhaustive_Sample_Survey.qsf`) | `FTU_QUALTRICS_QSF_FINAL_FIXED.qsf` (After) |
| :--- | :--- | :--- | :--- |
| **`SurveyEntry` IDs** | Custom (`SV_FTU_DCE_2026_FINAL`, `UR_FTU_RESEARCH`, `RS_FTU_ACTIVE`) | 15-char base62 (`SV_...`, `UR_...`, `RS_...`) | 15-char (`SV_3FtuDce26Final0`, `UR_1FtuResearch00`, `RS_2FtuActiveSet0`) |
| **`SurveyEntry` Timestamps** | Thiếu `LastAccessed`, `LastActivated`, `Deleted` | Có đủ 3 trường | Đã khôi phục đầy đủ |
| **`SurveyElements` Types** | `BL, FL, SO, QC, SQ (79)` | `BL, FL, SO, QC, RS, SCO, STAT, SQ` (+ `PROJ` ở bản mới) | `BL, FL, SO, QC, RS, SCO, STAT, PROJ, SQ (79)` = `87` elements |
| **`BL` Block Types** | `16 Standard` + `1 Trash` (`0 Default`) | `1 Default` + `N Standard` + `1 Trash` | `1 Default` (`BL_1FtuBlk00000001`) + `15 Standard` + `1 Trash` |
| **`FL` Root `FlowID`** | `"FL_ROOT"` (con đầu tiên dùng `"FL_1"`) | `"FL_1"` (con bắt đầu từ `"FL_2"`) | `"FL_1"` (con `FL_2`..`FL_30`, `Count = 30`) |
| **`SO` Options** | Thiếu `Skin*`, `NewScoring`, `ValidationMessage` | Có đủ, giữ ngôn ngữ gốc | Đã khôi phục, giữ `SurveyLanguage: "VI"` |
| **`SQ` (`DB, TE, MC, Matrix`)** | Thiếu `DataVisibility`, `NextChoiceId`, `NextAnswerId`, `GradingData`, `ChoiceDataExportTags` | Có theo từng `QuestionType` | Đã khôi phục chính xác theo từng loại câu hỏi |
