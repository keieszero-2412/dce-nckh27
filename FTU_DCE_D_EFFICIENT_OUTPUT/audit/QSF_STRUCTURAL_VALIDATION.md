# QSF STRUCTURAL & REFERENCE VALIDATION REPORT

- **Script:** [validate_qsf_fixed.py](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/validate_qsf_fixed.py)
- **Result:** `ALL VALIDATIONS PASSED | Elements=87 | SQ=79 | ContentSHA256=43dbe3294991d252... | DCE_Parity=30/30`

| Check | Status | Details |
| :--- | :---: | :--- |
| JSON Parse & UTF-8 | **PASS** | Valid JSON, clean Vietnamese UTF-8 |
| `SurveyElements` Completeness | **PASS** | `BL(1), FL(1), SO(1), QC(1), RS(1), SCO(1), STAT(1), PROJ(1), SQ(79)` = `87` |
| `SurveyActiveResponseSet` Integrity | **PASS** | Matches `RS.PrimaryAttribute` (`RS_2FtuActiveSet0`) |
| `Default` Block & 15-char `BL_` IDs | **PASS** | `1 Default`, `15 Standard`, `1 Trash`, all `^BL_[A-Za-z0-9]{15}$` |
| Root `FL_1` & `FlowID` Uniqueness | **PASS** | Root = `FL_1`, `30/30` unique `FlowID`s, `0` dangling block refs |
| `QID` & `DataExportTag` Uniqueness | **PASS** | `79/79` unique `QID`s, `79/79` unique tags, `0` orphaned questions |
| `SQ` Schema (`DB, TE, MC, Matrix`) | **PASS** | `DataVisibility`, `GradingData`, `NextChoiceId`, `NextAnswerId`, `ChoiceDataExportTags` verified |
| **External Qualtrics Cloud Import** | **NOT TESTED** | Không có quyền truy cập trực tiếp tài khoản Qualtrics web; file sẵn sàng để import thử. |
