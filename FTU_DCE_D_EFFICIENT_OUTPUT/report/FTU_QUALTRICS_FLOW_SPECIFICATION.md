# FTU QUALTRICS FLOW & VALIDATION SPECIFICATION

- **Phase 4 Baseline QSF:** [FTU_QUALTRICS_QSF.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_QUALTRICS_QSF.qsf) (`49` SQ elements, `0` DCE)
- **Phase 5 Final QSF:** [FTU_QUALTRICS_QSF_FINAL.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_QUALTRICS_QSF_FINAL.qsf) (`79` SQ elements = `49` Word + `30` DCE P1)
- **Status:** `PASS` (Kiểm tra cục bộ JSON, Reference Integrity, Logic Integrity & DCE Parity) / `NOT TESTED` trên hệ thống Qualtrics cloud.

---

## 1. SURVEY FLOW & BRANCH LOGIC

1. **Embedded Data:** `DCE_Scenario` (`P1` ở bản Final, `NONE` ở bản Phase 4), `DCE_Design_Seed = 20261115`.
2. **Block 1 (`BL_FTU_001`):** Giới thiệu, `S0` (Đồng thuận & ≥ 18 tuổi), Chú giải.
   - **Branch End:** Nếu `S0 = Không` -> `EndSurvey`.
3. **Block 2 (`BL_FTU_002`):** Phần 0 (`C1`, `C2`, `C3.1` [Display if `C2=1`], `C3.2` [Display if `C2=3`]).
   - **Branch End 1:** Nếu `C1 = Không` -> `EndSurvey`.
   - **Branch End 2:** Nếu `C2 = 3` AND `C3.2 = Không` -> `EndSurvey`.
4. **Block 3 (`BL_FTU_003`):** Phần I (Nhân khẩu học & Địa lý).
5. **Branch (`C2 = 1 OR C2 = 2`) -> Block 4 (`BL_FTU_004`):** Phần II.1 (Đặc điểm xe xăng hiện tại).
6. **Block 5 (`BL_FTU_005`):** Phần II.2 (Thói quen di chuyển; `II_2_VD1_PEAK` chỉ hiện khi `II_2_VD1_FREQ != 1`).
7. **Branch (`C2 = 1 OR C2 = 2`) -> Block 6 (`BL_FTU_006`):** Phần III (4 ma trận Rào cản A–D).
8. **Branch (`C2 = 2 OR C2 = 3`) -> Block 7 (`BL_FTU_007`):** Phần III (Câu hỏi chung G1 & G2).
9. **Branch (`C2 = 3`) -> Block 8 (`BL_FTU_008`):** Phần III (Chỉ G1).
10. **Branch (`C2 = 2`) -> Block 9 (`BL_FTU_009`):** Phần III (Chỉ G2).
11. **Block 10 (`BL_FTU_010`):** Phần IV (Nhận thức LEZ & Thông tin chuẩn hóa LEZ).
12. **BlockRandomizer (`SubSet = 1`, `EvenPresentation = True`):** Phân bổ đều ngẫu nhiên **1 trong 5 DCE Blocks** (`BL_FTU_011`..`BL_FTU_015`, mỗi block `6` câu hỏi lựa chọn A/B/C từ kịch bản **P1**).
13. **Block 16 (`BL_FTU_016`):** Phần V — Sau DCE (`POST_LEZ_BELIEF`, `POST_CERTAINTY`, `POST_STATUSQUO_REASON`, `POST_MODE_SHIFT`). *(Ở bản Phase 4 `FTU_QUALTRICS_QSF.qsf`, block này nằm sau nhánh `STAGED_INACTIVE_POST_DCE` chờ tích hợp DCE).*

---

## 2. KẾT QUẢ KIỂM ĐỊNH ĐỘC LẬP (PHASE 6)

- **JSON Parse:** `PASS` (UTF-8 hợp lệ, không lỗi cú pháp).
- **QID & DataExportTag Uniqueness:** `PASS` (`79/79` QIDs và Tags duy nhất).
- **Reference Integrity (`BL` ↔ `SQ`, `FL` ↔ `BL`):** `PASS` (`0` broken references).
- **DCE Parity (`30` câu DCE P1 ↔ `FTU_DCE_DESIGN_DISPLAY.csv`):** `PASS` (`100%` khớp giá mua, `% × C`, quãng đường / `N/A`, đổi pin / sạc truyền thống / đổ xăng, LEZ).
- **External Qualtrics Import:** `NOT TESTED` (chưa import lên tài khoản Qualtrics web).
