# AGENT CONTRACT — FTU DCE & QUALTRICS SURVEY (`V3`)

**Version:** `1.0.0`  
**Scope:** `D:\PROJECT\NKCH2ND\CHOICESET\FTU_DCE_D_EFFICIENT_OUTPUT_V3`  
**Parent Research Contract:** `../AGENT_CONTRACT.md` (domain & DCE research rules)  
**Status:** **MANDATORY SINGLE SOURCE OF TRUTH** for every session and every task in this project.

---

## 1. NGUYÊN TẮC KHỞI ĐỘNG SESSION (NON-NEGOTIABLE)

1. **Đọc toàn bộ `AGENT_CONTRACT.md` trước khi bắt đầu bất kỳ task/session nào.** Không được dựa vào trí nhớ, giả định, hoặc summary của session trước.
2. **Đọc các instructions và skills liên quan trước khi thao tác:**
   - **Superpowers** (`using-superpowers`, `writing-plans`, `executing-plans`, `verification-before-completion`, `systematic-debugging`) cho quy trình lập kế hoạch, thực thi, debug và kiểm chứng.
   - **Ponytail** (`ponytail`, `ponytail-audit`, `ponytail-review`) cho giải pháp tối giản, không bloat, không over-engineering.
   - **GitNexus** (`list_repos`, `query`, `context`, `impact`, `detect_changes`) để trace dependency graph trước khi sửa, di chuyển hoặc xóa file. *(Lưu ý: nếu repo chưa được index trong GitNexus hoặc chưa có commit, phải ghi nhận rõ và thực hiện trace tĩnh bằng AST/grep thay thế).*
3. **Không sử dụng skill chỉ để hình thức:** Phải nêu rõ skill nào được dùng và mục đích cụ thể.

---

## 2. QUY TRÌNH 9 BƯỚC BẮT BUỘC CHO MỌI TASK

Trước và trong mỗi task, agent **phải** tuân thủ đúng trình tự 9 bước sau:

1. **Understand:** Xác định rõ mục tiêu, phạm vi, yêu cầu, ràng buộc và acceptance criteria của task.
2. **Inspect:** Kiểm tra `git status`, cấu trúc thư mục hiện tại, tài liệu liên quan, dữ liệu đầu vào/đầu ra và trạng thái thực tế của các file.
3. **Trace:** Dùng GitNexus (hoặc static dependency scan nếu GitNexus chưa index repo) để xác định toàn bộ dependencies, callers, script references và blast radius trước khi sửa/di chuyển/xóa.
4. **Research:** Đọc skill, documentation và code liên quan; kiểm chứng mọi giả định bằng công cụ thực tế.
5. **Plan:** Khi task phức tạp hoặc có nhiều phương án, phải nghiên cứu và lập plan chi tiết trước khi sửa: chia thành các bước nhỏ có thứ tự, xác định rủi ro, file bị ảnh hưởng và cách verification cho từng bước.
6. **Execute:** Thực hiện theo plan; ưu tiên thay đổi nhỏ, có thể kiểm chứng, không tạo file trùng lặp, không tạo folder thừa.
7. **Verify:** Chạy lại toàn bộ tests, validators (`scripts/independent_audit_v2.py`, v.v.) và kiểm tra dependency sau thay đổi. **Không coi static validation là bằng chứng Qualtrics Cloud import thành công.**
8. **Review:** Rà soát `git diff`, `git status`, regression, và đối chiếu từng yêu cầu xem có phần nào bị sót hoặc bị hỏng ngoài phạm vi không.
9. **Report:** Báo cáo trung thực kết quả thực tế, kèm evidence (command output, exit code, SHA-256, counts), danh sách file thay đổi, kết quả tests và các hạng mục còn `UNRESOLVED` / `BLOCKED`.

---

## 3. QUY TẮC BẢO TOÀN NGHIÊN CỨU & DỮ LIỆU

### 3.1. Khóa nội dung nghiên cứu & thiết kế khảo sát
- **Tuyệt đối không tự ý thay đổi:** câu hỏi tiếng Việt, `QuestionID` (`QID`), `Choices`, `AnswerOrder`, `RecodeValues`, `DisplayLogic`, `BranchLogic`, `EmbeddedData`, `Survey Flow`, `BlockRandomizer`, hoặc thiết kế DCE (`FTU_DCE_DESIGN_V3.R`).
- **Chuẩn đối chiếu cấu trúc QSF V3 (không ép dữ liệu cho khớp nếu thực tế khác — phải điều tra bằng evidence):**
  - `85` Questions (`SQ`)
  - `18` Blocks (`BL`: `1` Default + `16` Standard + `1` Trash)
  - `1` `BlockRandomizer` (`SubSet = 1`, `EvenPresentation = True`, `6` child DCE Blocks)
  - `36` DCE situations (`6` blocks × `6` situations, `Scenario = P1`)
  - `0` unassigned QIDs
- Mọi thay đổi kỹ thuật (nếu có) không được làm sai lệch canonical SQ content (`Canonical SQ Content SHA-256` hoặc parity với `FTU_DCE_DESIGN_DISPLAY_V3.csv`).

### 3.2. Bảo vệ file chuẩn & evidence
- **Không xóa hoặc ghi đè** các nguồn chuẩn và evidence quan trọng:
  - `DRAFT_FULL.qsf` — genuine Qualtrics reference export (`SV_1KZcNDHIH1KyFn0`).
  - `FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf` — canonical static-verified FINAL QSF target (`SV_3FtuDce26V3Fix0`).
  - `FTU_DCE_DESIGN_V3.R`, `FTU_QSF_BUILD_V3.py`, và toàn bộ dữ liệu/codebook trong `data/`.
  - `reports/QUALTRICS_BROWSER_SESSION_REPORT.md` và `reports/qsf_differential_audit_v2.json`.
- Dùng **Git history/branches/tags** để lưu lịch sử thay vì nhân bản nhiều bản backup (`_OLD`, `_BACKUP`, `_V1`, `_V2`) trong workspace.

### 3.3. Kỷ luật hành động & báo cáo
- **Không tuyên bố hoàn thành nếu chưa có verification evidence mới chạy sau lần sửa cuối cùng.**
- **Không tự ý `git commit`, `git push`, hoặc thực hiện thao tác phá hủy dữ liệu** khi chưa có sự cho phép rõ ràng của người dùng.
- **Chỉ hỏi người dùng** khi thiếu quyết định nghiên cứu quan trọng hoặc bị chặn hệ thống (ví dụ: cần mở Chrome remote debugging để test Qualtrics import) mà không thể tự xác minh từ project hoặc nguồn đáng tin cậy.

---

## 4. CẤU TRÚC CHUẨN CỦA PROJECT

```text
FTU_DCE_D_EFFICIENT_OUTPUT_V3/
├── AGENT_CONTRACT.md                                  # Contract bắt buộc (file này)
├── README.md                                          # Tổng quan, tái lập, trạng thái verify
├── DRAFT_FULL.qsf                                     # Genuine Qualtrics reference (protected)
├── FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf # Canonical FINAL QSF (static-verified)
├── FTU_DCE_DESIGN_V3.R                                # Canonical R DCE design & power script
├── FTU_QSF_BUILD_V3.py                                # Canonical QSF builder (từ V2 + DISPLAY_V3)
├── data/                                              # R outputs, codebooks, QID map, staging QSFs
├── scripts/                                           # Repair & independent audit/diagnostic scripts
└── reports/                                           # Canonical audit, root-cause, browser reports
```

---

## 5. PROMPT TEMPLATE TÁI SỬ DỤNG CHO MỌI TASK

Agent tự điền và áp dụng template dưới đây vào đầu mỗi task (hoặc khi lập plan):

```markdown
## TASK BRIEF — [Tên task ngắn gọn]

### 1. Mục tiêu (Goal)
- [1–2 câu mô tả kết quả cuối cùng cần đạt và acceptance criteria cụ thể.]

### 2. Context & Trạng thái hiện tại
- Workspace: `D:\PROJECT\NKCH2ND\CHOICESET\FTU_DCE_D_EFFICIENT_OUTPUT_V3`
- Git status / branch / commit: [kết quả kiểm tra thực tế]
- Canonical artifacts liên quan: [liệt kê file nguồn / file đích]

### 3. Scope
- **In scope:** [những file/module được phép chạm]
- **Out of scope:** [những phần không được đụng, ví dụ: nội dung khảo sát tiếng Việt, thiết kế DCE]

### 4. Constraints (Ràng buộc từ AGENT_CONTRACT.md)
- Bảo toàn 85 Questions, 18 Blocks (17 non-trash + 1 Trash), 1 BlockRandomizer (6 child blocks), 36 DCE situations, 0 unassigned QIDs.
- Không sửa research decisions; không xóa source/reference/evidence.
- Static validation PASS ≠ Qualtrics Cloud import PASS.
- Không tự ý commit/push nếu chưa được phép.

### 5. Investigation (Inspect → Trace → Research)
- **Skills áp dụng:** [tên skill + mục đích]
- **Dependency trace (GitNexus / static scan):** [liệt kê script/data/report phụ thuộc]
- **Giả định đã kiểm chứng:** [bằng chứng từ file/command thực tế]

### 6. Implementation Plan (Các bước nhỏ có thứ tự)
1. [Bước 1 — file tác động — rủi ro — cách kiểm chứng]
2. [Bước 2 — file tác động — rủi ro — cách kiểm chứng]
...

### 7. Verification
- Lệnh chạy kiểm định: [ví dụ: `python scripts/independent_audit_v2.py`]
- Tiêu chí PASS: [exit code 0, 0 errors, counts khớp, không có regression trong `git status`/`git diff`]

### 8. Deliverables
- [Danh sách file tạo mới / cập nhật / di chuyển / xóa + tóm tắt evidence]
```
