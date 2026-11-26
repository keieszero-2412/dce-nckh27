# QSF `PL` (PREVIEW LINK) ELEMENT DECISION

- **Trạng thái:** **Intentionally Omitted (Không thêm `PL` giả)**.
- **Bằng chứng:**
  1. Hai file QSF xuất thực tế từ Qualtrics (`Better_Sample_Survey.qsf` và `Long_Exhaustive_Sample_Survey.qsf`) đều **không có** element `"Element": "PL"`.
  2. Không có bất kỳ element nào trong `FTU_QUALTRICS_QSF_FINAL_V3_FIXED.qsf` tham chiếu tới `PL`.
  3. `PL.Payload` (`PreviewType`, `PreviewID` UUID) là metadata gắn với brand/tài khoản khi tạo Preview Link trên Qualtrics; tự tạo `PreviewID` giả vi phạm quy tắc chống bịa metadata.
