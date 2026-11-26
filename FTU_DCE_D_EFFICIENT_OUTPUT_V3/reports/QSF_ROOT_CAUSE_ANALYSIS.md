# QSF Root Cause Analysis (`V3_AUDITED_REPAIRED.qsf` Import Failure)

Independent forensic comparison of `FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED.qsf` against the genuine Qualtrics export `DRAFT_FULL.qsf` identified 4 concrete defects that were not resolved (or were introduced) in the V1 repair:

1. **Invalid 17-character Qualtrics IDs (`STRUCTURAL_DEFECT`)**:
   - `SurveyEntry.SurveyOwnerID`, `SurveyEntry.CreatorID` (`UR_1FtuResearch00`), and `SurveyEntry.SurveyActiveResponseSet` / `RS.PrimaryAttribute` (`RS_2FtuActiveSet0`) were 17 characters total (prefix + 14 chars).
   - Genuine Qualtrics IDs in `DRAFT_FULL.qsf` strictly use 18 characters total (3-char prefix + 15-char alphanumeric suffix, e.g. `^[A-Z]{2,3}_[A-Za-z0-9]{15}$`).

2. **Brand / SkinLibrary Mismatch (`STRUCTURAL_DEFECT`)**:
   - `SurveyEntry.SurveyBrandID` was `"qualtrics"`, while `SO.Payload.SkinLibrary` was `"qualtricsxm6k3fnnvcn"`.

3. **Stripped `Matrix` Question Fields (`STRUCTURAL_DEFECT`)**:
   - The V1 repair (`repair_v3_audited.py`) stripped `GradingData: []` from all 4 `Matrix` questions (`QID31`, `QID32`, `QID33`, `QID34`) and omitted `Configuration.TextPosition: "inline"` and `Configuration.RepeatHeaders: "none"` present in `DRAFT_FULL.qsf`.

4. **Trash Block `BlockElements: []` (`LIKELY_COMPATIBILITY_RISK`)**:
   - `BL_9FtuTrash000000` (`Type: "Trash"`) included `"BlockElements": []`, whereas `DRAFT_FULL.qsf` omits `BlockElements` on `Trash` blocks.
