# FTU Motorcycle Choice Experiment & Qualtrics Survey (`CHOICESET`)

- **Hợp đồng nghiên cứu:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`)
- **Sản phẩm cuối cùng (Qualtrics QSF V3):** [FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf)
- **Dữ liệu thiết kế DCE V3:** [FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/) (xem chi tiết tại [FTU_DCE_D_EFFICIENT_OUTPUT_V3/README.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/README.md))

---

## Cấu trúc thư mục

```text
CHOICESET/
├── .gitignore
├── AGENT_CONTRACT.md                 # Hợp đồng nghiên cứu gốc (v2.0.0)
├── README.md                         # Tài liệu tổng quan này
├── docs/
│   ├── legacy/
│   │   └── FTU_DCE_D0_EFFICIENT.R    # Script idefix sơ khai (chỉ tham khảo lịch sử)
│   └── phase1_2/                     # Kiểm toán nguồn Word, môi trường R, mô hình & priors
└── FTU_DCE_D_EFFICIENT_OUTPUT_V3/    # Phiên bản chính thức (V3 — tự chạy độc lập)
    ├── AGENT_CONTRACT.md
    ├── README.md
    ├── DRAFT_FULL.qsf
    ├── FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf
    ├── FTU_DCE_DESIGN_V3.R
    ├── FTU_QSF_BUILD_V3.py
    ├── data/                         # Dữ liệu V3 + v2_base/ (input V2 cho V3)
    ├── scripts/                      # Script sửa lỗi, kiểm định & diagnostics/
    └── reports/                      # Báo cáo audit & đối chiếu V3
```

---

## Cách tái lập & kiểm định nhanh

**Chạy toàn bộ các lệnh từ thư mục `FTU_DCE_D_EFFICIENT_OUTPUT_V3/`:**

```powershell
cd FTU_DCE_D_EFFICIENT_OUTPUT_V3
python FTU_QSF_BUILD_V3.py
python scripts/audit_and_fix_v3_qsf.py
python scripts/repair_v3_audited_v2.py
python scripts/independent_audit_v2.py
```

Để tái lập phần R (`FTU_DCE_DESIGN_V3.R`, chạy từ `FTU_DCE_D_EFFICIENT_OUTPUT_V3/`):

```powershell
Rscript.exe FTU_DCE_DESIGN_V3.R
```
