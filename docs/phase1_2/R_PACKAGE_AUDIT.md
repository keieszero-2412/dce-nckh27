# R PACKAGE AUDIT — FTU CHOICE EXPERIMENT

- **Audit Date:** `2026-11-16`
- **Workspace:** `D:\PROJECT\NKCH2ND\CHOICESET`
- **Contract:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`, Phase 2)
- **Status:** `PASS`

---

## 1. INSTALLED CORE PACKAGES (`109` packages total)

Chi tiết toàn bộ 109 package lưu tại [R_PACKAGE_VERSIONS.csv](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/R_PACKAGE_VERSIONS.csv).

| Package | Version | Role in Project | Verification Status |
| :--- | :--- | :--- | :--- |
| `cbcTools` | `0.7.1` | Primary Bayesian D-efficient design, blocking, inspection (`cbc_profiles`, `cbc_priors`, `cbc_design`, `cbc_inspect`) | **PASS** (Smoke test & full grid) |
| `logitr` | `1.2.0` | MNL estimation for synthetic parameter recovery diagnostics (`logitr()`) | **PASS** |
| `idefix` | `1.1.0` | Evaluated in smoke test (`Modfed`, `Blocks`, `EvaluateDesign`) | **Audited** (Legacy `constraints` failed in `idefix 1.1.0`) |
| `MASS` | `7.3-66` | Multivariate normal draws (`mvrnorm`) | **PASS** |

---

## 2. API & SMOKE TEST FINDINGS

1. **`idefix 1.1.0`:**
   - Cú pháp `constraints = list("Alt1.Att1 = list(1A)")` trong script cũ [FTU_DCE_D0_EFFICIENT.R](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D0_EFFICIENT.R) gây lỗi parse (`unexpected symbol`).
   - Đổi sang `'1A'` vẫn lỗi `subscript out of bounds` trong `idefix::Modfed()`.
2. **`cbcTools 0.7.1`:**
   - Hỗ trợ gốc `label = "alt"` cho labeled alternatives `A/B/C`, tự động đặt `randomize_alts = FALSE`, hỗ trợ Bayesian Halton draws (`cbc_priors` + `rand_spec`), và tối ưu đồng thời `n_blocks`.
   - Lưu ý hiệu năng quan trọng: không dùng `cbc_profiles()` sinh tích Descartes 188,160 dòng rồi mới `cbc_restrict()`. Thay vào đó, xây dựng trực tiếp đúng tập profile hợp lệ (`246` profiles cho **P1** và `273` profiles cho **P2**) và gắn `attribute_info` chuẩn `cbc_profiles`.
   - Lưu ý tham số `cbc_design()`: `n_q` là số câu hỏi **mỗi block/respondent**, nên tổng số choice sets = `n_q * n_blocks`.
