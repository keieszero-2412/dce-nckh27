# FTU QSF CHANGELOG (PHASE 4 & PHASE 5)

- **Date:** `2026-11-16`
- **Baseline Word:** [FORM.docx](file:///D:/PROJECT/NKCH2ND/QSF/FORM.docx)
- **Phase 4 Output:** [FTU_QUALTRICS_QSF.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_QUALTRICS_QSF.qsf)
- **Phase 5 Output:** [FTU_QUALTRICS_QSF_FINAL.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_QUALTRICS_QSF_FINAL.qsf)

| Version | File | Summary of Changes |
| :--- | :--- | :--- |
| `Phase 4` | `FTU_QUALTRICS_QSF.qsf` | Tạo mới hoàn toàn từ `FORM.docx` (`49` SQs, 100% tiếng Việt), thiết lập đầy đủ Survey Flow, Screening (`S0`, `C1`, `C2`, `C3.1`, `C3.2`), Branching `G1/G2`, `4` Matrix Likert, và giữ `Post-DCE` ở trạng thái staged/inactive. |
| `Phase 5` | `FTU_QUALTRICS_QSF_FINAL.qsf` | Tích hợp thiết kế **P1 (`30` choice sets: `5` blocks × `6` tasks)** từ [FTU_DCE_DESIGN_DISPLAY.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN_DISPLAY.csv) qua `BlockRandomizer` (`SubSet=1, EvenPresentation=True`), kích hoạt `Post-DCE` sau khối DCE (`79` SQs tổng cộng). |
