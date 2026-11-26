# QSF Final Validation Report

## 1. Validation Runs Executed
1. **`repair_v3_audited_v2.py`**:
   - Exit code: `0`
   - `OUT_V2_SHA256 = 6238C8CDE09C76EEED33248B76AC759256416C608C60175265289E92B4FC174C`
   - `SQ_PARITY_SHA = C10D28378EAF7A4E4678A2ED6ECE2D0E1B626652FABAEF326BB25BA8D3887091 (MATCH=True)`
   - `V2 REPAIR & FULL SCHEMA VALIDATION PASSED: 85 SQs | 18 BLs | 1 Randomizer (6 blocks) | 36 DCE | 0 missing SQ keys`

2. **`independent_audit_v2.py`**:
   - Exit code: `0`
   - `validation_v2.errors`: `[]` (0 errors)
   - `sq_count`: 85 | `bl_count`: 18 (`bl_payload_type: "list"`) | `unassigned_qids`: `[]`
   - `fl_node_count`: 42 | `fl_block_ref_count`: 17 | `randomizer_count`: 1 (`child_counts: [6]`, `subsets: [1]`)
   - `display_logic_ref_count`: 58 (all valid)
   - Recursive schema path differences vs `DRAFT_FULL.qsf`: 453 total (`445 INTENTIONAL_SURVEY_DIFFERENCE`, `8 HARMLESS_DIFFERENCE`, `0 STRUCTURAL_DEFECT`, `0 LIKELY_COMPATIBILITY_RISK`, `0 UNRESOLVED`).

## 2. Import Verification Status
**Structural validation passed; actual Qualtrics import remains unverified.**
The repaired file `FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf` has not been uploaded to Qualtrics Cloud in this offline audit.
