# QSF IMPORT FIX CHANGELOG

- **Fix Script:** [fix_qsf_import.py](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/fix_qsf_import.py)
- **Validator:** [validate_qsf_fixed.py](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/validate_qsf_fixed.py)
- **Output:** [FTU_QUALTRICS_QSF_FINAL_FIXED.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/output/FTU_QUALTRICS_QSF_FINAL_FIXED.qsf)

## Summary of Technical Fixes Applied (Zero Research/Content Changes)

1. Chuẩn hóa `SurveyID`, `SurveyOwnerID`, `CreatorID`, `SurveyActiveResponseSet`, và toàn bộ 17 Block IDs theo định dạng 15 ký tự chuẩn Qualtrics; cập nhật đồng bộ `SurveyID` trên toàn bộ `87` `SurveyElements`.
2. Thêm element `RS` (`PrimaryAttribute = "RS_2FtuActiveSet0"`), `SCO`, `STAT`, `PROJ` vào `SurveyElements`.
3. Chuyển block đầu tiên (`BL_FTU_001` → `BL_1FtuBlk00000001`) sang `"Type": "Default"` trong `BL` và `"Type": "Block"` trong `FL`.
4. Sửa Root `FlowID` từ `"FL_ROOT"` thành `"FL_1"`, đánh số lại các node con `FL_2..FL_30`, giữ nguyên 100% logic nhánh và `BlockRandomizer`.
5. Khôi phục các trường `SurveyEntry` (`LastAccessed`, `LastActivated`, `Deleted`) và `SO` (`ValidationMessage`, `SkinLibrary`, `SkinType`, `Skin`, `NewScoring`, `SurveyMetaDescription`), giữ `SurveyLanguage = "VI"`.
6. Khôi phục `DataVisibility`, `GradingData`, `NextChoiceId` (MC & Matrix), `NextAnswerId` & `ChoiceDataExportTags` (Matrix) cho toàn bộ `79` `SQ`s.
