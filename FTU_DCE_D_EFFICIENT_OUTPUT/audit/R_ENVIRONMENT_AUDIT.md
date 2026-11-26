# R ENVIRONMENT AUDIT — FTU CHOICE EXPERIMENT

- **Audit Date:** `2026-11-16`
- **Workspace:** `D:\PROJECT\NKCH2ND\CHOICESET`
- **Contract:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`, Phase 2)
- **Status:** `PASS`

---

## 1. SYSTEM & RUNTIME DETAILS

| Item | Observed Value |
| :--- | :--- |
| **Operating System** | Microsoft Windows 10 Pro `10.0.19045` (`64-bit`) |
| **R Version** | `R version 4.6.2 (2026-10-29 ucrt) -- "Diversified Portfolio"` |
| **Platform** | `x86_64-w64-mingw32/x64` |
| **R.exe** | `C:\Users\zero\AppData\Local\Programs\R\R-4.6.2\bin\x64\R.exe` |
| **Rscript.exe** | `C:\Users\zero\AppData\Local\Programs\R\R-4.6.2\bin\x64\Rscript.exe` |
| **Library Path** | `C:/Users/zero/AppData/Local/Programs/R/R-4.6.2/library` |
| **Installation Source** | `https://cloud.r-project.org/bin/windows/base/old/4.6.2/R-4.6.2-win.exe` |
| **SHA256 Verified** | `b0b0053baa1963b6d8a28c9642d50107ef9ce2f41c8b9a90e952846c8918b38a` |
| **Install Scope** | `/CURRENTUSER` (không yêu cầu Administrator, không sửa System `PATH`) |

Chi tiết `sessionInfo()` đầy đủ lưu tại [R_ENVIRONMENT_INFO.txt](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/R_ENVIRONMENT_INFO.txt).

---

## 2. VERIFICATION & REPRODUCIBILITY

- `R.exe --version` và `Rscript.exe --version`: **PASS**.
- `Rscript.exe` thực thi được các script độc lập có đa luồng (`n_cores = 3`) và xuất CSV/RDS UTF-8 không BOM.
- Mọi lần chạy tối ưu thiết kế cố định seed gốc `20261115`.
