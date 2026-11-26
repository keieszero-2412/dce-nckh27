# FTU Motorcycle Choice Experiment (`CHOICESET`)

- **Hợp đồng nghiên cứu:** [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) (`v2.0.0`)
- **Output cuối cùng của thiết kế DCE (V3):**
  - Kết quả tổng hợp R (`.rds`): [FTU_DCE_FINAL_RESULT_V3.rds](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_DCE_FINAL_RESULT_V3.rds)
  - Bảng hiển thị & ma trận thiết kế (`FTU_DCE_*_V3.csv`): [FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/) (`FTU_DCE_DESIGN_DISPLAY_V3.csv`, `FTU_DCE_DESIGN_LONG_V3.csv`, `FTU_DCE_DESIGN_CODEBOOK_V3.csv`, `FTU_DCE_DESIGN_COMPARISON_V3.csv`, `FTU_DCE_FINAL_EXACT_METRICS_V3.csv`, `FTU_DCE_C4_COLLINEARITY_V3.csv`, `FTU_DCE_POWER_SIMULATION_V3.csv`)
- *(Nhánh QSF/Qualtrics đã được loại bỏ khỏi repository; chỉ giữ phần thiết kế & chẩn đoán DCE bằng R).*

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
    ├── FTU_DCE_DESIGN_V3.R           # Script R chính tái lập thiết kế & chẩn đoán V3
    ├── data/                         # Output DCE V3 (.rds, .csv, .log) + v2_base/ (input V2 cho V3)
    └── reports/                      # AUDIT_FIX_REPORT_V3.md
```

---

## Cách chạy tái lập thiết kế DCE (`FTU_DCE_DESIGN_V3.R`)

Chạy từ thư mục `FTU_DCE_D_EFFICIENT_OUTPUT_V3/` (script đọc dữ liệu nền V2 tại `data/v2_base/` và xuất toàn bộ kết quả V3 vào `data/`):

```powershell
cd FTU_DCE_D_EFFICIENT_OUTPUT_V3
Rscript.exe FTU_DCE_DESIGN_V3.R
```
