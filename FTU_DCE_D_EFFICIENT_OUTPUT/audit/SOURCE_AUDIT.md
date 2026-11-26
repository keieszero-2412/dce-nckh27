# SOURCE AUDIT — FTU CHOICE EXPERIMENT & QUALTRICS SURVEY

- **Audit Date:** `2026-11-16`
- **Workspace:** `D:\PROJECT\NKCH2ND\CHOICESET` (và `D:\PROJECT\NKCH2ND\QSF`)
- **Governing Contract:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`)
- **Overall Status:** `PASS` (Nguồn Word gốc & thông số DCE đều đã có và được kiểm chứng)

---

## 1. INVENTORY OF SOURCES

| # | Source | Location | Status | Role in Project |
| :- | :--- | :--- | :--- | :--- |
| 1 | `FORM.docx` | `D:\PROJECT\NKCH2ND\QSF\FORM.docx` (`1,042,587` bytes) | **Present (`PASS`)** | Nguồn bảng hỏi Word chính thức, toàn bộ 49 câu hỏi/chỉ dẫn tiếng Việt được trích xuất trực tiếp. |
| 2 | `AGENT_CONTRACT.md` (`v2.0.0`) | `D:\PROJECT\NKCH2ND\CHOICESET\AGENT_CONTRACT.md` | **Present (`PASS`)** | Xác nhận đầy đủ thông số DCE (A/B/C, P1/P2, chi phí C, quãng đường, đổi pin/sạc, LEZ). |
| 3 | `FTU_DCE_D0_EFFICIENT.R` | `D:\PROJECT\NKCH2ND\CHOICESET\FTU_DCE_D0_EFFICIENT.R` | **Present (Audited)** | Script cũ chỉ tham khảo; đã thay thế bằng [FTU_DCE_DESIGN.R](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN.R). |
| 4 | Reference QSF/Notes (`FTU_SURVEY_NON_DCE.qsf`, v.v.) | Không có trong workspace | **Not Present** | Theo Contract v2.0.0 §II.2 & §VIII, QSF mới được tạo trực tiếp từ `FORM.docx`, không dùng QSF cũ làm nền. |
