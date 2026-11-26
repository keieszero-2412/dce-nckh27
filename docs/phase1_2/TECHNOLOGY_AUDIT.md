# TECHNOLOGY AUDIT — FTU D-EFFICIENT DCE RESEARCH PROJECT

- **Audit Date:** `2026-11-15`
- **Workspace:** `D:\PROJECT\NKCH2ND\CHOICESET`
- **Governing Contract:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v1.0.0`, Section 3 — Mandatory Gate)
- **Gate Status:** **PASSED / UNBLOCKED** (Môi trường R 4.6.2, các packages và smoke tests đã chạy thực tế thành công)

---

## 1. ENVIRONMENT & RUNTIME VERIFICATION

| Component | Observed Value |
| :--- | :--- |
| **OS** | Microsoft Windows 10 Pro `10.0.19045` (`64-bit`) |
| **R Version** | `R version 4.6.2 (2026-10-29 ucrt) -- "Diversified Portfolio"` |
| **Platform** | `x86_64-w64-mingw32/x64` |
| **R Executable** | `C:\Users\zero\AppData\Local\Programs\R\R-4.6.2\bin\x64\R.exe` |
| **Rscript Executable** | `C:\Users\zero\AppData\Local\Programs\R\R-4.6.2\bin\x64\Rscript.exe` |
| **Library Path** | `C:/Users/zero/AppData/Local/Programs/R/R-4.6.2/library` |
| **Install Mode** | `/CURRENTUSER` (không cần quyền Admin, không sửa System `PATH`) |
| **Installer Source** | `https://cloud.r-project.org/bin/windows/base/old/4.6.2/R-4.6.2-win.exe` |
| **Installer SHA256** | `b0b0053baa1963b6d8a28c9642d50107ef9ce2f41c8b9a90e952846c8918b38a` (Verified) |

Chi tiết `sessionInfo()` được lưu tại [R_ENVIRONMENT_INFO.txt](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/R_ENVIRONMENT_INFO.txt).

---

## 2. PACKAGE AUDIT & VERSION INVENTORY

Tổng cộng `109` packages đã cài đặt (CRAN binary repo `https://cloud.r-project.org`), chi tiết tại [R_PACKAGE_VERSIONS.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/R_PACKAGE_VERSIONS.csv).

| Package | Installed Version | Role | Key Exported Functions Verified |
| :--- | :--- | :--- | :--- |
| `idefix` | `1.1.0` | Low-level DCE D-efficient engine | `Profiles`, `Modfed`, `CEA`, `Blocks`, `EvaluateDesign`, `DBerr`, `ABerr`, `Decode` |
| `cbcTools` | `0.7.1` | High-level labeled/restricted CBC design & inspection | `cbc_profiles`, `cbc_restrict`, `cbc_priors`, `cbc_design`, `cbc_inspect`, `cbc_compare`, `cbc_choices`, `cbc_power`, `rand_spec` |
| `MASS` | `7.3-66` | Multivariate normal draws (`mvrnorm`) | `mvrnorm` |

---

## 3. COMPARATIVE EVALUATION: `idefix` vs. `cbcTools`

| Criterion (Contract §3) | `idefix` (`1.1.0`) | `cbcTools` (`0.7.1`) |
| :--- | :--- | :--- |
| **Labeled alternatives A/B/C** | Phải tự mã hóa `Att1` + `constraints` hoặc tự viết `start.des`. Smoke test cho thấy `constraints` trên `Att1` trong `FTU_DCE_D0_EFFICIENT.R` (`list(1A)`) gây **syntax error**, còn `list('1A')` gây **subscript out of bounds**. | Hỗ trợ gốc qua `label = "alt"`; tự động khóa thứ tự A/B/C (`randomize_alts = FALSE`). **Passed smoke test.** |
| **ASC handling** | Dùng `alt.cte` (yêu cầu `par.draws` dạng `list` khi có `alt.cte != NULL`). | Hỗ trợ qua `alt = c(asc_B, asc_C)` trong `cbc_priors()`. **Passed smoke test.** |
| **Alternative-specific attributes** | Ràng buộc chuỗi `AltX.AttY = list(...)` dễ lỗi cú pháp/chỉ số. | `cbc_restrict()` dùng biểu thức R tự nhiên trên data frame profiles. **Passed smoke test.** |
| **Priors & Bayesian D-efficiency** | `par.draws` matrix (hoặc list nếu có `alt.cte`). | `cbc_priors()` hỗ trợ `rand_spec(dist = "n", mean, sd)` với Halton draws (`draw_type = "halton"`). |
| **Algorithms** | `Modfed`, `CEA`. | `method = "modfed"`, `"stochastic"`, `"cea"`, `"random"`, `"shortcut"`, `"minoverlap"`, `"balanced"` (tự fallback về implementation nội bộ nếu `idefix` cảnh báo). |
| **Blocking** | `Blocks()` hoặc `n.blocks` trong `Modfed()`. | `n_blocks` trực tiếp trong `cbc_design()`. Lưu ý: `n_q` là số câu hỏi **mỗi block/respondent** (tổng choice sets = `n_q * n_blocks`). |

---

## 4. TECHNOLOGY SELECTION DECISION

- **Công nghệ được chọn:** **`cbcTools` (`0.7.1`)** làm framework chính để sinh thiết kế D-efficient có nhãn (`label = "alt"`), ràng buộc thuộc tính (`cbc_restrict`), Bayesian priors (`cbc_priors` + `rand_spec`), đa starting designs (`n_start`), và phân block (`n_blocks`); kết hợp kiểm định ma trận thông tin độc lập (rank, eigenvalues, condition number, correlation, balance) trong R (`base`/`MASS`) và đối chiếu chéo với `idefix` (`1.1.0`) nếu cần.
- **Lý do chọn:**
  1. Vượt qua toàn bộ functional smoke tests cho đúng bài toán labeled A/B/C + alternative-specific attributes + blocking.
  2. Tránh được lỗi `check_constraints` / `subscript out of bounds` đã phát hiện ở script cũ `FTU_DCE_D0_EFFICIENT.R` khi chạy với `idefix 1.1.0`.
  3. Cung cấp sẵn `cbc_inspect()`, `cbc_compare()`, `cbc_choices()`, `cbc_power()` phục vụ đối chiếu đa quy mô choice sets và simulation diagnostics.
