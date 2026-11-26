# QSF Repair Changelog (`V3_AUDITED_REPAIRED.qsf` -> `V3_AUDITED_REPAIRED_V2.qsf`)

Script: `D:\PROJECT\NKCH2ND\CHOICESET\FTU_DCE_D_EFFICIENT_OUTPUT_V3\audit_v3_v2\repair_v3_audited_v2.py`
Output: `D:\PROJECT\NKCH2ND\CHOICESET\FTU_DCE_D_EFFICIENT_OUTPUT_V3\FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf`

## Changes Applied
1. **18-Character Qualtrics IDs**:
   - `SurveyOwnerID` & `CreatorID`: `UR_1FtuResearch00` (17 chars) -> `UR_1FtuResearch000` (18 chars).
   - `SurveyActiveResponseSet` & `RS.PrimaryAttribute`: `RS_2FtuActiveSet0` (17 chars) -> `RS_2FtuActiveSet00` (18 chars).
   - `SurveyID`: retained valid 18-char `SV_3FtuDce26V3Fix0`.
2. **Brand Alignment**:
   - `SurveyEntry.SurveyBrandID`: `"qualtrics"` -> `"qualtricsxm6k3fnnvcn"` (matching `SO.Payload.SkinLibrary`).
3. **`SQ(Matrix)` Schema Restoration (`QID31`–`QID34`)**:
   - Restored `GradingData: []` and `ChoiceDataExportTags: false`.
   - Set `Configuration.TextPosition = "inline"` and `Configuration.RepeatHeaders = "none"`.
4. **Trash Block Normalization**:
   - Removed `"BlockElements": []` from `BL_9FtuTrash000000` (`Type: "Trash"`).

All 85 question texts, Vietnamese labels, DCE choice sets (36 situations across 6 blocks), recodes, DisplayLogic, and Survey Flow logic remain untouched (`SQ_PARITY_SHA = C10D28378EAF7A4E4678A2ED6ECE2D0E1B626652FABAEF326BB25BA8D3887091`, `MATCH=True`).
